#!/usr/bin/env node
/**
 * One-shot migration: backfill `createdAt` on every users/{uid} document
 * that doesn't already have it.
 *
 * Why: `home_screen.dart` orders the users list by `createdAt` so the
 * count is stable. Users without that field would silently fall out of
 * the query. This script populates the field using, in order:
 *   1. The Firebase Auth user's metadata.creationTime (most accurate)
 *   2. The Firestore document's lastChangeAt or updatedAt if present
 *   3. A fallback timestamp ("seed time", configurable below)
 *
 * Usage:
 *   # 1. Authenticate with gcloud (one-time setup):
 *   gcloud auth application-default login
 *   gcloud config set project mixalisapp-bcd70
 *
 *   # 2. From repo root:
 *   cd function
 *   node scripts/backfill_created_at.js --dry-run     # preview
 *   node scripts/backfill_created_at.js               # actually write
 *
 * Safe to re-run — it skips any user that already has a Timestamp createdAt.
 */

const admin = require("firebase-admin");

// ---- config ----
const PROJECT_ID = "mixalisapp-bcd70";
// Fallback used if neither Auth nor Firestore has a usable date. Pick
// something earlier than your earliest user signup so the migrated rows
// sort below newer ones. Adjust if you have an older DB.
const SEED_FALLBACK_ISO = "2025-01-01T00:00:00Z";
const BATCH_SIZE = 400; // Firestore batch limit is 500; leave headroom
// ----------------

const dryRun = process.argv.includes("--dry-run");

admin.initializeApp({ projectId: PROJECT_ID });
const db = admin.firestore();
const auth = admin.auth();

const Timestamp = admin.firestore.Timestamp;

async function getAuthCreationTime(uid) {
  try {
    const u = await auth.getUser(uid);
    const ms = Date.parse(u.metadata.creationTime);
    if (!Number.isNaN(ms)) return Timestamp.fromMillis(ms);
  } catch (_) {
    // Auth user may have been deleted while Firestore doc lingers; ignore.
  }
  return null;
}

function pickFallbackFromDoc(data) {
  for (const key of ["lastChangeAt", "updatedAt", "lastActiveAt"]) {
    const v = data[key];
    if (v instanceof Timestamp) return v;
    if (
      v &&
      typeof v === "object" &&
      typeof v._seconds === "number"
    ) {
      return Timestamp.fromMillis(v._seconds * 1000);
    }
  }
  return null;
}

async function run() {
  const seedFallback = Timestamp.fromMillis(Date.parse(SEED_FALLBACK_ISO));

  console.log(
    `\n${dryRun ? "🟡 DRY RUN — no writes" : "🟢 LIVE — writing to Firestore"}`,
  );
  console.log(`Project: ${PROJECT_ID}`);
  console.log(`Seed fallback: ${SEED_FALLBACK_ISO}\n`);

  const snap = await db.collection("users").get();
  console.log(`Total users in collection: ${snap.size}`);

  const needFix = [];
  for (const doc of snap.docs) {
    const data = doc.data();
    const c = data.createdAt;
    const isTimestamp =
      c instanceof Timestamp ||
      (c && typeof c === "object" && typeof c._seconds === "number");
    if (!isTimestamp) needFix.push(doc);
  }

  console.log(`Users missing valid createdAt: ${needFix.length}`);
  if (needFix.length === 0) {
    console.log("✅ Nothing to do.");
    return;
  }

  let written = 0;
  let usedAuth = 0;
  let usedDoc = 0;
  let usedSeed = 0;

  for (let i = 0; i < needFix.length; i += BATCH_SIZE) {
    const chunk = needFix.slice(i, i + BATCH_SIZE);
    const batch = db.batch();

    for (const doc of chunk) {
      let ts = await getAuthCreationTime(doc.id);
      if (ts) usedAuth++;
      if (!ts) {
        ts = pickFallbackFromDoc(doc.data());
        if (ts) usedDoc++;
      }
      if (!ts) {
        ts = seedFallback;
        usedSeed++;
      }

      console.log(
        `  ${doc.id.padEnd(28)}  ←  ${ts.toDate().toISOString()}`,
      );
      if (!dryRun) batch.set(doc.ref, { createdAt: ts }, { merge: true });
    }

    if (!dryRun) {
      await batch.commit();
      written += chunk.length;
      console.log(`  -- batch committed (${chunk.length}) --`);
    }
  }

  console.log(`\nDone.`);
  console.log(`  source: auth.creationTime  → ${usedAuth}`);
  console.log(`  source: doc fallback field → ${usedDoc}`);
  console.log(`  source: seed fallback      → ${usedSeed}`);
  if (!dryRun) console.log(`  written: ${written}`);
}

run().then(
  () => process.exit(0),
  (err) => {
    console.error("\n❌ Migration failed:", err);
    process.exit(1);
  },
);
