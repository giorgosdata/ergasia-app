#!/usr/bin/env node
/**
 * One-shot migration: backfill `otherNickname`, `otherAvatar`,
 * `otherStatus` on every users/{ownerUid}/inbox/{chatId} document that
 * is missing them.
 *
 * Why: the chats list (`chats_screen.dart`) reads these denormalized
 * fields directly to avoid opening one Firestore listener per row.
 * Inbox docs created before the `onInboxCreated` Cloud Function was
 * deployed never had the meta written, so their rows show
 * "χρήστης / User" with a blank avatar.
 *
 * Source of truth: the OTHER user's profile (users/{otherUid}.nickname /
 * .avatar / .status). If that profile is missing too, the row stays
 * blank — that's a different problem (user never finished registration).
 *
 * Usage:
 *   cd function
 *   GOOGLE_APPLICATION_CREDENTIALS=~/Downloads/<service-account>.json \
 *     node scripts/backfill_inbox_meta.js --dry-run
 *   GOOGLE_APPLICATION_CREDENTIALS=~/Downloads/<service-account>.json \
 *     node scripts/backfill_inbox_meta.js
 *
 * Safe to re-run.
 */

const admin = require("firebase-admin");

const PROJECT_ID = "mixalisapp-bcd70";
const BATCH_SIZE = 400;
const dryRun = process.argv.includes("--dry-run");

admin.initializeApp({ projectId: PROJECT_ID });
const db = admin.firestore();

function pickMeta(userData) {
  const u = userData || {};
  return {
    otherNickname: (u.nickname || "").toString(),
    otherAvatar: (u.avatar || "").toString(),
    otherStatus: u.status || null,
  };
}

async function run() {
  console.log(
    `\n${dryRun ? "🟡 DRY RUN — no writes" : "🟢 LIVE — writing to Firestore"}`,
  );
  console.log(`Project: ${PROJECT_ID}\n`);

  // Pull every inbox doc across users via collectionGroup. The index on
  // 'otherUid' already exists for the onUserMetaChanged Cloud Function.
  const inboxes = await db.collectionGroup("inbox").get();
  console.log(`Total inbox docs: ${inboxes.size}`);

  // Identify rows that need backfill — at least one of the meta fields
  // missing or empty AND otherUid resolvable.
  const needFix = [];
  const missingProfile = [];
  for (const doc of inboxes.docs) {
    const data = doc.data();
    const otherUid = (data.otherUid || "").toString();
    if (!otherUid) continue;

    // Already-marked-deleted rows are settled; nothing more to do.
    if (data.otherDeleted === true) continue;

    const hasNick = typeof data.otherNickname === "string" && data.otherNickname.length > 0;
    const hasAvatar = typeof data.otherAvatar === "string" && data.otherAvatar.length > 0;
    const hasStatus = data.otherStatus != null;

    if (hasNick && hasAvatar && hasStatus) continue;
    needFix.push({ doc, otherUid });
  }

  console.log(`Inbox rows needing backfill: ${needFix.length}`);
  if (needFix.length === 0) {
    console.log("✅ Nothing to do.");
    return;
  }

  // Cache user lookups so 50 inbox docs that all reference the same
  // otherUid don't trigger 50 separate users.get() calls.
  const userCache = new Map();
  async function getUser(uid) {
    if (userCache.has(uid)) return userCache.get(uid);
    const snap = await db.collection("users").doc(uid).get();
    const data = snap.exists ? snap.data() : null;
    userCache.set(uid, data);
    return data;
  }

  let written = 0;
  for (let i = 0; i < needFix.length; i += BATCH_SIZE) {
    const chunk = needFix.slice(i, i + BATCH_SIZE);
    const batch = db.batch();
    let inThisBatch = 0;

    for (const { doc, otherUid } of chunk) {
      const otherData = await getUser(otherUid);
      if (!otherData) {
        // Orphan chat: the other user deleted their account. Mark the
        // row explicitly so the UI can render "Deleted user" instead of
        // the generic fallback. Don't touch nickname/avatar — the UI
        // ignores them when otherDeleted is true.
        missingProfile.push({ ownerPath: doc.ref.parent.parent?.id, otherUid });
        console.log(`  ${doc.ref.path}\n     ←  [deleted user]`);
        if (!dryRun) {
          batch.set(doc.ref, { otherDeleted: true }, { merge: true });
        }
        inThisBatch++;
        continue;
      }
      const meta = pickMeta(otherData);
      console.log(
        `  ${doc.ref.path}\n     ←  nick="${meta.otherNickname}", ` +
          `avatar="${meta.otherAvatar.substring(0, 40)}${meta.otherAvatar.length > 40 ? "…" : ""}"`,
      );
      if (!dryRun) {
        // Also clear any stale otherDeleted flag — defensive against
        // a user previously flagged that turned out to exist.
        batch.set(doc.ref, { ...meta, otherDeleted: false }, { merge: true });
      }
      inThisBatch++;
    }

    if (!dryRun && inThisBatch > 0) {
      await batch.commit();
      written += inThisBatch;
      console.log(`  -- batch committed (${inThisBatch}) --`);
    }
  }

  console.log(`\nDone.`);
  console.log(`  rows fixed:                  ${written}`);
  console.log(`  rows skipped (no user doc):  ${missingProfile.length}`);
  if (missingProfile.length > 0) {
    console.log(`\n  Note: rows below reference users with no profile doc;`);
    console.log(`  they'll keep showing "User" until that user registers/`);
    console.log(`  completes their profile. (Likely deleted accounts.)`);
    for (const m of missingProfile.slice(0, 10)) {
      console.log(`    owner=${m.ownerPath}  otherUid=${m.otherUid}`);
    }
    if (missingProfile.length > 10) {
      console.log(`    … and ${missingProfile.length - 10} more`);
    }
  }
}

run().then(
  () => process.exit(0),
  (err) => {
    console.error("\n❌ Migration failed:", err);
    process.exit(1);
  },
);
