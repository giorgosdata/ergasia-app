// functions/index.js

const admin = require("firebase-admin");
admin.initializeApp();

const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { onSchedule } = require("firebase-functions/v2/scheduler");

// ============================================================
// ✅ HELPERS
// ============================================================

function requireAuth(request) {
  if (!request.auth || !request.auth.uid) {
    throw new HttpsError("unauthenticated", "Not signed in.");
  }
  return request.auth.uid;
}

function isValidString(x, min = 1, max = 2000) {
  return typeof x === "string" && x.trim().length >= min && x.trim().length <= max;
}

function clampString(x, max = 2000) {
  const s = (x ?? "").toString().trim();
  return s.length > max ? s.substring(0, max) : s;
}

function nowMs() {
  return Date.now();
}

function dayKeyUTC(ms) {
  const d = new Date(ms);
  const yy = String(d.getUTCFullYear()).padStart(4, "0");
  const mm = String(d.getUTCMonth() + 1).padStart(2, "0");
  const dd = String(d.getUTCDate()).padStart(2, "0");
  return `${yy}${mm}${dd}`; // yyyymmdd
}

// ------------------------------------------------------------
// ✅ Rate limit counters (atomic) in Firestore
// We store docs in: rate_limits/{uid}_{key}
// Each doc has: count, resetAtMs
// ------------------------------------------------------------
async function hitLimitTx(tx, db, uid, key, windowMs, maxHits) {
  const ref = db.collection("rate_limits").doc(`${uid}_${key}`);
  const snap = await tx.get(ref);

  const now = nowMs();
  const resetAtMs = snap.exists ? (snap.data().resetAtMs || 0) : 0;

  // window expired -> reset
  if (!snap.exists || resetAtMs <= now) {
    tx.set(
      ref,
      {
        uid,
        key,
        count: 1,
        resetAtMs: now + windowMs,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true }
    );
    return { ok: true, remaining: maxHits - 1, resetAtMs: now + windowMs };
  }

  const count = (snap.data().count || 0) + 1;
  if (count > maxHits) {
    return { ok: false, remaining: 0, resetAtMs };
  }

  tx.set(
    ref,
    {
      count,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    },
    { merge: true }
  );

  return { ok: true, remaining: maxHits - count, resetAtMs };
}

async function enforceRateLimits(db, uid, rules) {
  // rules: [{key, windowMs, maxHits}]
  return await db.runTransaction(async (tx) => {
    for (const r of rules) {
      const res = await hitLimitTx(tx, db, uid, r.key, r.windowMs, r.maxHits);
      if (!res.ok) {
        return { ok: false, blockedBy: r, resetAtMs: res.resetAtMs };
      }
    }
    return { ok: true };
  });
}

// ------------------------------------------------------------
// ✅ Moderation: block banned users (optional server-side)
// ------------------------------------------------------------
async function assertNotBanned(db, uid) {
  const u = await db.collection("users").doc(uid).get();
  const m = u.data()?.moderation;
  if (!m) return;

  const status = m.status;
  const bannedUntil = m.bannedUntil;

  if (status === "banned" && bannedUntil && bannedUntil.toMillis) {
    if (bannedUntil.toMillis() > Date.now()) {
      throw new HttpsError("permission-denied", "You are temporarily banned.");
    }
  }
}

// ============================================================
// ✅ 1) CALLABLE: sendMessage (rate limited)
// Writes:
// - chats/{chatId}/messages/{auto}
// - updates chats/{chatId} header
// - updates sender inbox (unread=0)
// Recipient inbox + push γίνεται από onNewMessage trigger (κάτω)
// ============================================================

exports.sendMessage = onCall({ region: "europe-west1" }, async (request) => {
  const uid = requireAuth(request);
  const db = admin.firestore();

  await assertNotBanned(db, uid);

  const chatId = clampString(request.data?.chatId, 200);
  const text = clampString(request.data?.text, 2000);

  if (!isValidString(chatId, 3, 200)) {
    throw new HttpsError("invalid-argument", "Invalid chatId.");
  }
  if (!isValidString(text, 1, 2000)) {
    throw new HttpsError("invalid-argument", "Empty message.");
  }

  // ✅ Rate limits for messaging
  // - 12 messages / minute
  // - 60 messages / 10 minutes
  const rl = await enforceRateLimits(db, uid, [
    { key: "msg_1m", windowMs: 60 * 1000, maxHits: 12 },
    { key: "msg_10m", windowMs: 10 * 60 * 1000, maxHits: 60 },
  ]);
  if (!rl.ok) {
    const secs = Math.ceil((rl.resetAtMs - Date.now()) / 1000);
    throw new HttpsError("resource-exhausted", `Rate limit: try again in ${secs}s.`);
  }

  // ✅ Validate membership
  const chatRef = db.collection("chats").doc(chatId);
  const chatSnap = await chatRef.get();
  if (!chatSnap.exists) {
    throw new HttpsError("not-found", "Chat not found.");
  }

  const chatData = chatSnap.data() || {};
  const members = Array.isArray(chatData.members) ? chatData.members : [];
  if (!members.includes(uid)) {
    throw new HttpsError("permission-denied", "Not a chat member.");
  }

  const otherUid = members.find((x) => x !== uid);
  if (!otherUid) {
    throw new HttpsError("failed-precondition", "Invalid chat members.");
  }

  // Server-side timestamp (consistent)
  const createdAt = admin.firestore.Timestamp.now();

  // 1) write message
  const msgRef = await chatRef.collection("messages").add({
    type: "text",
    from: uid,
    text: text,
    createdAt: createdAt,
    createdAtServer: admin.firestore.FieldValue.serverTimestamp(),
    deletedFor: { [uid]: false, [otherUid]: false },
  });

  // 2) update chat header
  await chatRef.set(
    {
      hasMessages: true,
      hiddenFor: { [uid]: false, [otherUid]: false },
      lastMessage: text,
      lastMessageAt: createdAt,
      lastMessageAtServer: admin.firestore.FieldValue.serverTimestamp(),
      seen: { [uid]: true, [otherUid]: false },
    },
    { merge: true }
  );

  // 3) update sender inbox (unread=0)
  await db
    .collection("users")
    .doc(uid)
    .collection("inbox")
    .doc(chatId)
    .set(
      {
        chatId,
        otherUid: otherUid,
        lastMessage: text,
        lastMessageAt: createdAt,
        hidden: false,
        hasMessages: true,
        unreadCount: 0,
      },
      { merge: true }
    );

  return { ok: true, messageId: msgRef.id, createdAt: createdAt.toMillis() };
});

// ============================================================
// ✅ 2) CALLABLE: createJobPost (rate limited)
// Writes:
// - job_posts/{auto}
// Uses user.loc if exists (lat/lng/geohash)
// ============================================================

exports.createJobPost = onCall({ region: "europe-west1" }, async (request) => {
  const uid = requireAuth(request);
  const db = admin.firestore();

  await assertNotBanned(db, uid);

  const title = clampString(request.data?.title, 140);
  const description = clampString(request.data?.description, 2000);
  const city = clampString(request.data?.city, 80);
  const category = clampString(request.data?.category, 30); // job|collaboration|task
  const type = clampString(request.data?.type, 30); // hiring|job_seek
  const company = clampString(request.data?.company, 80);

  if (!isValidString(title, 2, 140)) {
    throw new HttpsError("invalid-argument", "Invalid title.");
  }
  if (!isValidString(description, 10, 2000)) {
    throw new HttpsError("invalid-argument", "Invalid description.");
  }
  if (!isValidString(city, 2, 80)) {
    throw new HttpsError("invalid-argument", "Invalid city.");
  }
  if (!["job", "collaboration", "task"].includes(category)) {
    throw new HttpsError("invalid-argument", "Invalid category.");
  }
  if (!["hiring", "job_seek"].includes(type)) {
    throw new HttpsError("invalid-argument", "Invalid type.");
  }
  if (type === "hiring" && !isValidString(company, 1, 80)) {
    throw new HttpsError("invalid-argument", "Company required for hiring.");
  }

  // ✅ Rate limits for job posts
  // - 2 / hour
  // - 5 / day
  const ms = Date.now();
  const day = dayKeyUTC(ms);

  const rl = await enforceRateLimits(db, uid, [
    { key: "job_1h", windowMs: 60 * 60 * 1000, maxHits: 2 },
    { key: `job_day_${day}`, windowMs: 24 * 60 * 60 * 1000, maxHits: 5 },
  ]);
  if (!rl.ok) {
    const secs = Math.ceil((rl.resetAtMs - Date.now()) / 1000);
    throw new HttpsError("resource-exhausted", `Job post limit: try again in ${secs}s.`);
  }

  // author name from user
  const userSnap = await db.collection("users").doc(uid).get();
  const ud = userSnap.data() || {};
  const nickname = (ud.nickname || ud.name || "User").toString();

  // loc from user.loc
  let loc = null;
  if (ud.loc && typeof ud.loc === "object") {
    const lat = ud.loc.lat;
    const lng = ud.loc.lng;
    const geohash = ud.loc.geohash;
    if (typeof lat === "number" && typeof lng === "number" && typeof geohash === "string") {
      loc = { lat, lng, geohash };
    }
  }

  const payload = {
    createdBy: uid,
    authorName: nickname,
    type,
    title,
    description,
    city,
    category,
    company: type === "hiring" ? company : null,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    isActive: true,
    ...(loc ? { loc } : {}),
  };

  const ref = await db.collection("job_posts").add(payload);
  return { ok: true, postId: ref.id };
});

// ============================================================
// ✅ AUTO MODERATION (REPORTS -> strikes -> throttled/shadow/banned)
// ============================================================

const THROTTLE_24H = 3; // 3 reports today -> throttled
const SHADOWBAN_7D = 6; // 6 reports in 7 days -> shadowbanned
const BAN_7D = 10;      // 10 reports in 7 days -> temp ban

const now = () => admin.firestore.Timestamp.now();

exports.onNewReport = onDocumentCreated(
  { document: "reports/{reportId}", region: "europe-west1" },
  async (event) => {
  const reportId = event.params.reportId;
  const report = event.data?.data();
  if (!report) return;

  const reportedUid = report.reportedUid;
  const reporterUid = report.reporterUid;
  const chatId = report.chatId;
  const day = report.day;   // yyyymmdd
  const type = report.type; // 'user' | 'message'

  if (!reportedUid || !reporterUid || !chatId) return;
  if (reportedUid === reporterUid) return;

  if (typeof day !== "string" || day.length !== 8) return;
  if (type !== "user" && type !== "message") return;

  const db = admin.firestore();
  const reportedRef = db.collection("users").doc(reportedUid);

  // 1) Validate chat binding (anti-abuse)
  const chatSnap = await db.collection("chats").doc(chatId).get();
  if (!chatSnap.exists) return;

  const chatData = chatSnap.data() || {};
  const members = Array.isArray(chatData.members) ? chatData.members : [];
  if (!members.includes(reporterUid)) return;
  if (!members.includes(reportedUid)) return;

  // 2) Dedupe: 1 report per reporter->reported per day
  const dupSnap = await db
    .collection("reports")
    .where("reporterUid", "==", reporterUid)
    .where("reportedUid", "==", reportedUid)
    .where("day", "==", day)
    .limit(2)
    .get();

  if (dupSnap.size > 1) {
    const other = dupSnap.docs.find((d) => d.id !== reportId);
    if (other) return;
  }

  // 3) Count strikes by day keys (no createdAt dependency)
  const today = day;

  const dayKeys = [];
  {
    const y = parseInt(today.substring(0, 4), 10);
    const m = parseInt(today.substring(4, 6), 10);
    const d = parseInt(today.substring(6, 8), 10);
    const base = new Date(Date.UTC(y, m - 1, d));

    for (let i = 0; i < 7; i++) {
      const dt = new Date(base);
      dt.setUTCDate(base.getUTCDate() - i);

      const yy = String(dt.getUTCFullYear()).padStart(4, "0");
      const mm = String(dt.getUTCMonth() + 1).padStart(2, "0");
      const dd = String(dt.getUTCDate()).padStart(2, "0");
      dayKeys.push(`${yy}${mm}${dd}`);
    }
  }

  const [r24, r7] = await Promise.all([
    db.collection("reports")
      .where("reportedUid", "==", reportedUid)
      .where("day", "==", today)
      .get(),

    db.collection("reports")
      .where("reportedUid", "==", reportedUid)
      .where("day", "in", dayKeys)
      .get(),
  ]);

  const strikes24h = r24.size;
  const strikes7d = r7.size;

  // 4) Decide action
  let status = "ok";
  let bannedUntil = null;

  if (strikes7d >= BAN_7D) {
    status = "banned";
    bannedUntil = admin.firestore.Timestamp.fromMillis(
      Date.now() + 7 * 24 * 60 * 60 * 1000
    );
  } else if (strikes7d >= SHADOWBAN_7D) {
    status = "shadowbanned";
  } else if (strikes24h >= THROTTLE_24H) {
    status = "throttled";
  } else if (strikes24h >= 1) {
    status = "warned";
  }

  // 5) Write moderation state
  await reportedRef.set(
    {
      moderation: {
        strikes24h,
        strikes7d,
        status,
        bannedUntil,
        banReason: status === "banned" ? "auto_reports" : null,
        lastStrikeAt: now(),
        lastUpdatedAt: now(),
      },
    },
    { merge: true }
  );
});

// ============================================================
// ✅ CHAT: NEW MESSAGE -> update recipient inbox + push notification
// (sender inbox ΔΕΝ γράφεται εδώ — γράφεται ήδη στο callable)
// ============================================================

exports.onNewMessage = onDocumentCreated(
  { document: "chats/{chatId}/messages/{messageId}", region: "europe-west1" },
  async (event) => {
    const { chatId } = event.params;
    const message = event.data?.data();
    if (!message) return;

    const senderId = message.senderId || message.from;
    const text = (message.text || "New message").toString();
    if (!senderId) return;

    const db = admin.firestore();

    // chat doc
    const chatRef = db.collection("chats").doc(chatId);
    const chatSnap = await chatRef.get();
    if (!chatSnap.exists) return;

    const chatData = chatSnap.data() || {};
    const members = Array.isArray(chatData.members) ? chatData.members : [];
    if (members.length < 2) return;

    // 1-1 chat: recipient is the other member
    const recipientId = members.find((u) => u !== senderId);
    if (!recipientId) return;

    // ✅ Use message.createdAt if available (keeps ordering consistent)
    const msgTs =
      message.createdAt && message.createdAt.toMillis
        ? message.createdAt
        : admin.firestore.FieldValue.serverTimestamp();

    // 1) Update recipient inbox (unread++)
    const recipientInbox = {
      chatId,
      otherUid: senderId,
      lastMessage: text,
      lastMessageAt: msgTs,
      hidden: false,
      hasMessages: true,
      unreadCount: admin.firestore.FieldValue.increment(1),
    };

    await db
      .collection("users")
      .doc(recipientId)
      .collection("inbox")
      .doc(chatId)
      .set(recipientInbox, { merge: true });

    // 2) Push notification — read recipient token from chat.memberMeta
    // first (denormalized by onChatCreated / onUserMetaChanged). Fall back
    // to the user doc only for legacy chats that don't have memberMeta yet.
    let token = chatData.memberMeta?.[recipientId]?.fcmToken || "";
    if (!token) {
      const userSnap = await db.collection("users").doc(recipientId).get();
      token = userSnap.data()?.fcmToken || "";
    }
    if (!token) return;

    let senderName = chatData.memberMeta?.[senderId]?.nickname || "";
    if (!senderName) {
      const senderSnap = await db.collection("users").doc(senderId).get();
      senderName = senderSnap.data()?.nickname || "New message";
    }

    await admin.messaging().send({
      token,
      notification: {
        title: senderName,
        body: text.length > 80 ? text.substring(0, 80) + "…" : text,
      },
      android: {
        priority: "high",
        notification: {
          channelId: "chat_channel",
          icon: "ic_notification",
          sound: "default",
        },
      },
      apns: {
        payload: {
          aps: {
            sound: "default",
            badge: 1,
          },
        },
      },
      data: {
        type: "chat_message",
        chatId: String(chatId),
        senderId: String(senderId),
      },
    });
  }
);

// ============================================================
// ✅ NEW JOB POST -> push notification to all opted-in users
// ============================================================
exports.onNewJobPost = onDocumentCreated(
  { document: "job_posts/{postId}", region: "europe-west1" },
  async (event) => {
    const postId = event.params.postId;
    const post = event.data?.data();
    if (!post) return;

    const createdBy = (post.createdBy || "").toString();
    const type = (post.type || "").toString().toLowerCase();
    const title = (post.title || "Νέα αγγελία").toString().trim();
    const city = (post.city || "").toString().trim();

    // Topic-based fan-out. The client subscribes/unsubscribes to the
    // "job_posts" topic based on the user's notifyJobPosts pref (see
    // PushService.syncJobPostsTopic). Single FCM call instead of an O(N)
    // scan over the users collection — this is what makes the app survive
    // at 100k+ MAU.
    //
    // Side-effect: the post creator also receives the push because they're
    // subscribed too. Foreground handler suppresses that case via the
    // createdBy field below; backgrounded creators may briefly see their
    // own post — acceptable tradeoff for the cost savings.

    const notifTitle =
      type === "hiring"
        ? `🔔 Νέα αγγελία: ${title}`
        : `🔍 Αναζήτηση εργασίας: ${title}`;
    const notifBody = city
      ? `Τοποθεσία: ${city} — Δες τη στο RePose`
      : "Νέα αγγελία δημοσιεύτηκε στο RePose";

    try {
      await admin.messaging().send({
        topic: "job_posts",
        notification: { title: notifTitle, body: notifBody },
        data: {
          type: "new_job_post",
          postId: String(postId),
          jobType: type,
          createdBy: createdBy,
        },
        android: {
          priority: "normal",
          notification: { channelId: "job_posts_channel" },
        },
      });
    } catch (e) {
      console.error("onNewJobPost topic send error:", e);
    }

    // Denormalize this post onto the user doc so the home screen doesn't
    // have to stream the entire job_posts collection just to find each
    // user's latest post. Cuts the home query from O(allPosts) to O(0).
    if (createdBy) {
      try {
        const db = admin.firestore();
        await db.collection("users").doc(createdBy).set(
          {
            latestJobPost: {
              postId: String(postId),
              type: type,
              timerEnabled: post.timerEnabled !== false,
              createdAt: post.createdAt || admin.firestore.FieldValue.serverTimestamp(),
            },
          },
          { merge: true }
        );
      } catch (e) {
        console.error("onNewJobPost: failed to denormalize latestJobPost:", e);
      }
    }
  }
);

// ============================================================
// ✅ JOB POST DELETED -> recompute latestJobPost on the user doc
// ============================================================
//
// Without this, deleting your most recent post leaves the denormalized
// pointer on users/{uid}.latestJobPost stale, so the home screen would
// keep showing a NEW badge / timer for a post that no longer exists.

const { onDocumentDeleted } = require("firebase-functions/v2/firestore");

exports.onJobPostDeleted = onDocumentDeleted(
  { document: "job_posts/{postId}", region: "europe-west1" },
  async (event) => {
    const postId = event.params.postId;
    const post = event.data?.data();
    if (!post) return;

    const createdBy = (post.createdBy || "").toString();
    if (!createdBy) return;

    const db = admin.firestore();
    try {
      const userRef = db.collection("users").doc(createdBy);
      const userSnap = await userRef.get();
      const current = userSnap.data()?.latestJobPost;

      // Only act if the deleted post is the one we have denormalized.
      // (If they deleted an older post, the latestJobPost is still valid.)
      if (!current || current.postId !== postId) return;

      const next = await db
        .collection("job_posts")
        .where("createdBy", "==", createdBy)
        .orderBy("createdAt", "desc")
        .limit(1)
        .get();

      if (next.empty) {
        await userRef.update({
          latestJobPost: admin.firestore.FieldValue.delete(),
        });
      } else {
        const np = next.docs[0];
        const npData = np.data();
        await userRef.update({
          latestJobPost: {
            postId: np.id,
            type: (npData.type || "").toString().toLowerCase(),
            timerEnabled: npData.timerEnabled !== false,
            createdAt: npData.createdAt || null,
          },
        });
      }
    } catch (e) {
      console.error(`onJobPostDeleted recompute failed for uid=${createdBy}:`, e);
    }
  }
);

// ============================================================
// ✅ NEW USER REGISTRATION -> welcome push notification + welcome chat message
// ============================================================

// System bot UID — this user must exist in Firestore as a special account
const SYSTEM_BOT_UID = "repose_system_bot";

exports.onNewUser = onDocumentCreated(
  { document: "users/{userId}", region: "europe-west1" },
  async (event) => {
    const userId = event.params.userId;
    const userData = event.data?.data();
    if (!userData) return;

    const db = admin.firestore();
    const nickname = (userData.nickname || "").toString().trim() || "User";

    // ── 1) Push notification ──────────────────────────────────
    const pushLocale = (userData.prefs?.locale || "en").toString().trim().toLowerCase();

    const welcomePushTitles = {
      el: `👋 Καλώς ήρθες στο RePose, ${nickname}!`,
      en: `👋 Welcome to RePose, ${nickname}!`,
      sq: `👋 Mirë se erdhe në RePose, ${nickname}!`,
      ar: `👋 مرحباً بك في RePose, ${nickname}!`,
      bg: `👋 Добре дошъл в RePose, ${nickname}!`,
      de: `👋 Willkommen bei RePose, ${nickname}!`,
      fr: `👋 Bienvenue sur RePose, ${nickname}!`,
      it: `👋 Benvenuto su RePose, ${nickname}!`,
      ro: `👋 Bine ai venit pe RePose, ${nickname}!`,
      ru: `👋 Добро пожаловать в RePose, ${nickname}!`,
      es: `👋 ¡Bienvenido a RePose, ${nickname}!`,
      tr: `👋 RePose'a Hoş Geldin, ${nickname}!`,
      pt: `👋 Bem-vindo ao RePose, ${nickname}!`,
      uk: `👋 Ласкаво просимо до RePose, ${nickname}!`,
    };

    const welcomePushBodies = {
      el: "Η εγγραφή σου ολοκληρώθηκε! Τώρα μπορείς αμέσως να συνδεθείς με άλλους χρήστες — να ρωτήσεις για δουλειά, να βρεις άτομα ή να ξεκινήσεις μια συνομιλία χωρίς κανένα αίτημα φιλίας.",
      en: "Registration complete! You can now connect with other users — ask about jobs, find people, or start a conversation without any friend request.",
      sq: "Regjistrimi u krye! Tani mund të lidhesh me përdorues të tjerë — pyet për punë, gjej njerëz ose fillo një bisedë pa asnjë kërkesë miqësie.",
      ar: "اكتمل التسجيل! يمكنك الآن التواصل مع مستخدمين آخرين — اسأل عن العمل، ابحث عن أشخاص أو ابدأ محادثة بدون أي طلب صداقة.",
      bg: "Регистрацията е завършена! Вече можеш да се свържеш с други потребители — питай за работа, намирай хора или започни разговор без покана за приятелство.",
      de: "Registrierung abgeschlossen! Du kannst dich jetzt mit anderen Nutzern verbinden — frag nach Jobs, finde Menschen oder starte ein Gespräch ohne Freundschaftsanfrage.",
      fr: "Inscription terminée! Tu peux maintenant te connecter avec d'autres utilisateurs — pose des questions sur les emplois, trouve des personnes ou commence une conversation sans demande d'ami.",
      it: "Registrazione completata! Ora puoi connetterti con altri utenti — chiedi di lavoro, trova persone o inizia una conversazione senza richieste di amicizia.",
      ro: "Înregistrare completă! Acum poți să te conectezi cu alți utilizatori — întreabă despre locuri de muncă, găsește oameni sau începe o conversație fără cerere de prietenie.",
      ru: "Регистрация завершена! Теперь ты можешь общаться с другими пользователями — спрашивай о работе, находи людей или начинай разговор без запроса в друзья.",
      es: "¡Registro completado! Ahora puedes conectarte con otros usuarios — pregunta sobre empleos, encuentra personas o inicia una conversación sin solicitud de amistad.",
      tr: "Kayıt tamamlandı! Artık diğer kullanıcılarla bağlantı kurabilirsin — iş hakkında sor, insan bul veya arkadaşlık isteği olmadan sohbet başlat.",
      pt: "Registo concluído! Agora podes conectar-te com outros utilizadores — pergunta sobre empregos, encontra pessoas ou inicia uma conversa sem pedido de amizade.",
      uk: "Реєстрація завершена! Тепер ти можеш спілкуватися з іншими користувачами — запитуй про роботу, знаходь людей або починай розмову без запиту в друзі.",
    };

    const token = userData.fcmToken;
    if (token && typeof token === "string" && token.length >= 10) {
      try {
        await admin.messaging().send({
          token,
          notification: {
            title: welcomePushTitles[pushLocale] || welcomePushTitles["en"],
            body: welcomePushBodies[pushLocale] || welcomePushBodies["en"],
          },
          data: {
            type: "welcome",
            userId: String(userId),
          },
          android: {
            priority: "high",
            notification: { channelId: "chat_channel" },
          },
          apns: {
            payload: {
              aps: { sound: "default" },
            },
          },
        });
      } catch (e) {
        console.error("onNewUser welcome notification error:", e);
      }
    }

    // ── 2) Welcome chat message from system bot ───────────────
    try {
      // chatId: sorted UIDs joined with underscore (same logic as the app)
      const ids = [SYSTEM_BOT_UID, userId].sort();
      const chatId = `${ids[0]}_${ids[1]}`;

      const locale = (userData.prefs?.locale || "en").toString().trim().toLowerCase();

      const welcomeTexts = {
        el:
          "Καλωσήρθες στο RePose! 🎉\n" +
          "Η εγγραφή σου ολοκληρώθηκε.\n\n" +
          "Τώρα μπορείς άμεσα να συνδεθείς με άλλους χρήστες:\n" +
          "• να ρωτήσεις για δουλειά\n" +
          "• να βρεις άτομα\n" +
          "• να μάθεις για μισθούς & συνθήκες\n\n" +
          "👉 Δεν χρειάζεται αίτημα φιλίας — μπες σε προφίλ και στείλε μήνυμα.\n" +
          "💬 Ξεκίνα τώρα!\n\n" +
          "Το REPOSE σε βοηθά είτε ψάχνεις δουλειά είτε ήδη εργάζεσαι, γιατί μπορεί ανά πάσα στιγμή να προκύψει νέα ευκαιρία από ανθρώπους γύρω σου στην πραγματική αγορά εργασίας.\n\n" +
          "Αν δεν ξέρεις τη γλώσσα της χώρας, δεν είναι πρόβλημα — βρίσκεις άτομα που μιλούν τη δική σου γλώσσα.\n\n" +
          "Επωφελήσου από το RePose 🎉\n" +
          "Πολλοί κερδίζουν μπόνους σύστασης (referral bonus) όταν προτείνουν άλλους σε εταιρείες.\n" +
          "Αν αλλάξεις ή σταματήσεις δουλειά, μπορείς άμεσα να βρεις νέα ευκαιρία μέσω των χρηστών γύρω σου.\n" +
          "Το RePose σε κρατάει συνδεδεμένο με την πραγματική αγορά εργασίας.",
        en:
          "Welcome to RePose! 🎉\n" +
          "Your registration is complete.\n\n" +
          "You can now connect directly with other users:\n" +
          "• ask about jobs\n" +
          "• find people\n" +
          "• learn about salaries & working conditions\n\n" +
          "👉 No friend request needed — open a profile and send a message.\n" +
          "💬 Get started now!\n\n" +
          "RePose helps you whether you're looking for a job or already working, because a new opportunity can arise at any moment from people around you in the real job market.\n\n" +
          "If you don't speak the local language, no problem — you'll find people who speak yours.\n\n" +
          "Make the most of RePose 🎉\n" +
          "Many earn referral bonuses when they recommend others to companies.\n" +
          "If you change or stop your job, you can immediately find a new opportunity through the users around you.\n" +
          "RePose keeps you connected to the real job market.",
        sq:
          "Mirë se erdhe në RePose! 🎉\n" +
          "Regjistrimi yt u krye.\n\n" +
          "Tani mund të lidhesh drejtpërdrejt me përdorues të tjerë:\n" +
          "• pyet për punë\n" +
          "• gjej njerëz\n" +
          "• mëso për pagat & kushtet e punës\n\n" +
          "👉 Nuk nevojitet kërkesë miqësie — hap një profil dhe dërgo mesazh.\n" +
          "💬 Fillo tani!\n\n" +
          "RePose të ndihmon qoftë të kërkosh punë qoftë të punosh, sepse çdo moment mund të lindë një mundësi e re.\n\n" +
          "Nëse nuk e di gjuhën e vendit, nuk ka problem — do gjesh njerëz që flasin gjuhën tënde.\n\n" +
          "Përfito nga RePose 🎉\n" +
          "Shumë fitojnë bonus referimi kur rekomandojnë të tjerët në kompani.\n" +
          "RePose të mban të lidhur me tregun real të punës.",
        ar:
          "مرحباً بك في RePose! 🎉\n" +
          "اكتمل تسجيلك.\n\n" +
          "يمكنك الآن التواصل مباشرة مع مستخدمين آخرين:\n" +
          "• اسأل عن الوظائف\n" +
          "• ابحث عن أشخاص\n" +
          "• تعلم عن الرواتب وظروف العمل\n\n" +
          "👉 لا حاجة لطلب صداقة — افتح ملفاً وأرسل رسالة.\n" +
          "💬 ابدأ الآن!\n\n" +
          "RePose يساعدك سواء كنت تبحث عن عمل أو تعمل بالفعل، لأن فرصة جديدة قد تظهر في أي وقت.\n\n" +
          "إذا لم تكن تتحدث اللغة المحلية، لا مشكلة — ستجد أشخاصاً يتحدثون لغتك.\n\n" +
          "استفد من RePose 🎉\n" +
          "كثيرون يكسبون مكافآت الإحالة عند توصية الآخرين للشركات.\n" +
          "RePose يبقيك متصلاً بسوق العمل الحقيقي.",
        bg:
          "Добре дошъл в RePose! 🎉\n" +
          "Регистрацията ти е завършена.\n\n" +
          "Вече можеш директно да се свържеш с други потребители:\n" +
          "• питай за работа\n" +
          "• намирай хора\n" +
          "• научавай за заплати & условия на работа\n\n" +
          "👉 Не е нужна покана за приятелство — влез в профил и изпрати съобщение.\n" +
          "💬 Започни сега!\n\n" +
          "RePose ти помага независимо дали търсиш работа или вече работиш, защото нова възможност може да се появи по всяко време.\n\n" +
          "Ако не знаеш местния език, няма проблем — ще намериш хора, говорещи твоя език.\n\n" +
          "Възползвай се от RePose 🎉\n" +
          "Много хора печелят бонуси за препоръки, когато предлагат други в компании.\n" +
          "RePose те свързва с реалния пазар на труда.",
        de:
          "Willkommen bei RePose! 🎉\n" +
          "Deine Registrierung ist abgeschlossen.\n\n" +
          "Du kannst dich jetzt direkt mit anderen Nutzern verbinden:\n" +
          "• frag nach Jobs\n" +
          "• finde Menschen\n" +
          "• erfahre mehr über Gehälter & Arbeitsbedingungen\n\n" +
          "👉 Keine Freundschaftsanfrage nötig — öffne ein Profil und schreib eine Nachricht.\n" +
          "💬 Fang jetzt an!\n\n" +
          "RePose hilft dir, ob du einen Job suchst oder bereits arbeitest, denn eine neue Möglichkeit kann jederzeit entstehen.\n\n" +
          "Wenn du die Landessprache nicht sprichst, kein Problem — du findest Menschen, die deine Sprache sprechen.\n\n" +
          "Nutze RePose 🎉\n" +
          "Viele verdienen Empfehlungsboni, wenn sie andere bei Unternehmen empfehlen.\n" +
          "RePose hält dich mit dem echten Arbeitsmarkt verbunden.",
        fr:
          "Bienvenue sur RePose! 🎉\n" +
          "Ton inscription est terminée.\n\n" +
          "Tu peux maintenant te connecter directement avec d'autres utilisateurs:\n" +
          "• pose des questions sur les emplois\n" +
          "• trouve des personnes\n" +
          "• apprends les salaires & conditions de travail\n\n" +
          "👉 Pas de demande d'ami nécessaire — ouvre un profil et envoie un message.\n" +
          "💬 Commence maintenant!\n\n" +
          "RePose t'aide que tu cherches un emploi ou que tu travailles déjà, car une nouvelle opportunité peut surgir à tout moment.\n\n" +
          "Si tu ne parles pas la langue locale, pas de problème — tu trouveras des gens qui parlent la tienne.\n\n" +
          "Profite de RePose 🎉\n" +
          "Beaucoup gagnent des bonus de parrainage en recommandant d'autres à des entreprises.\n" +
          "RePose te garde connecté au marché du travail réel.",
        it:
          "Benvenuto su RePose! 🎉\n" +
          "La tua registrazione è completata.\n\n" +
          "Puoi ora connetterti direttamente con altri utenti:\n" +
          "• chiedi di lavoro\n" +
          "• trova persone\n" +
          "• scopri stipendi & condizioni lavorative\n\n" +
          "👉 Nessuna richiesta di amicizia necessaria — apri un profilo e invia un messaggio.\n" +
          "💬 Inizia subito!\n\n" +
          "RePose ti aiuta sia che tu stia cercando lavoro sia che tu stia già lavorando, perché una nuova opportunità può emergere in qualsiasi momento.\n\n" +
          "Se non parli la lingua locale, nessun problema — trovi persone che parlano la tua lingua.\n\n" +
          "Approfitta di RePose 🎉\n" +
          "Molti guadagnano bonus referral quando raccomandano altri alle aziende.\n" +
          "RePose ti mantiene connesso al mercato del lavoro reale.",
        ro:
          "Bine ai venit pe RePose! 🎉\n" +
          "Înregistrarea ta este completă.\n\n" +
          "Acum te poți conecta direct cu alți utilizatori:\n" +
          "• întreabă despre locuri de muncă\n" +
          "• găsește oameni\n" +
          "• află despre salarii & condiții de muncă\n\n" +
          "👉 Nu este nevoie de cerere de prietenie — deschide un profil și trimite un mesaj.\n" +
          "💬 Începe acum!\n\n" +
          "RePose te ajută fie că ești în căutarea unui loc de muncă, fie că deja lucrezi, deoarece o nouă oportunitate poate apărea oricând.\n\n" +
          "Dacă nu cunoști limba locală, nicio problemă — vei găsi oameni care vorbesc limba ta.\n\n" +
          "Profită de RePose 🎉\n" +
          "Mulți câștigă bonusuri de recomandare când sugerează alții companiilor.\n" +
          "RePose te menține conectat la piața reală a muncii.",
        ru:
          "Добро пожаловать в RePose! 🎉\n" +
          "Регистрация завершена.\n\n" +
          "Теперь ты можешь напрямую связаться с другими пользователями:\n" +
          "• спрашивай о работе\n" +
          "• находи людей\n" +
          "• узнавай о зарплатах & условиях труда\n\n" +
          "👉 Запрос дружбы не нужен — открывай профиль и пиши сообщение.\n" +
          "💬 Начинай прямо сейчас!\n\n" +
          "RePose помогает тебе — ищешь ли ты работу или уже работаешь, ведь новая возможность может появиться в любой момент.\n\n" +
          "Если ты не знаешь местного языка, не проблема — ты найдёшь людей, говорящих на твоём языке.\n\n" +
          "Воспользуйся RePose 🎉\n" +
          "Многие зарабатывают реферальные бонусы, рекомендуя других в компании.\n" +
          "RePose держит тебя связанным с реальным рынком труда.",
        es:
          "¡Bienvenido a RePose! 🎉\n" +
          "Tu registro está completo.\n\n" +
          "Ahora puedes conectarte directamente con otros usuarios:\n" +
          "• pregunta sobre empleos\n" +
          "• encuentra personas\n" +
          "• aprende sobre salarios & condiciones laborales\n\n" +
          "👉 No se necesita solicitud de amistad — abre un perfil y envía un mensaje.\n" +
          "💬 ¡Empieza ahora!\n\n" +
          "RePose te ayuda tanto si buscas trabajo como si ya trabajas, porque una nueva oportunidad puede surgir en cualquier momento.\n\n" +
          "Si no hablas el idioma local, no hay problema — encontrarás personas que hablan el tuyo.\n\n" +
          "Aprovecha RePose 🎉\n" +
          "Muchos ganan bonos de referidos cuando recomiendan a otros en empresas.\n" +
          "RePose te mantiene conectado al mercado laboral real.",
        tr:
          "RePose'a Hoş Geldin! 🎉\n" +
          "Kaydın tamamlandı.\n\n" +
          "Artık diğer kullanıcılarla doğrudan bağlantı kurabilirsin:\n" +
          "• iş hakkında sor\n" +
          "• insanlar bul\n" +
          "• maaşlar & çalışma koşulları hakkında öğren\n\n" +
          "👉 Arkadaşlık isteği gerekmez — bir profil aç ve mesaj gönder.\n" +
          "💬 Şimdi başla!\n\n" +
          "RePose, iş arıyor olsan da çalışıyor olsan da sana yardımcı olur, çünkü her an yeni bir fırsat doğabilir.\n\n" +
          "Yerel dili bilmesen sorun değil — kendi dilini konuşan insanlar bulursun.\n\n" +
          "RePose'tan yararlan 🎉\n" +
          "Birçok kişi şirketlere başkalarını önerdiğinde referans bonusu kazanır.\n" +
          "RePose seni gerçek iş piyasasıyla bağlantılı tutar.",
        pt:
          "Bem-vindo ao RePose! 🎉\n" +
          "O teu registo está completo.\n\n" +
          "Podes agora ligar-te diretamente a outros utilizadores:\n" +
          "• pergunta sobre empregos\n" +
          "• encontra pessoas\n" +
          "• aprende sobre salários & condições de trabalho\n\n" +
          "👉 Não é necessário pedido de amizade — abre um perfil e envia mensagem.\n" +
          "💬 Começa agora!\n\n" +
          "O RePose ajuda-te quer estejas à procura de emprego quer já trabalhes, pois uma nova oportunidade pode surgir a qualquer momento.\n\n" +
          "Se não falas a língua local, sem problema — encontras pessoas que falam a tua língua.\n\n" +
          "Aproveita o RePose 🎉\n" +
          "Muitos ganham bónus de referência ao recomendar outros a empresas.\n" +
          "O RePose mantém-te ligado ao mercado de trabalho real.",
        uk:
          "Ласкаво просимо до RePose! 🎉\n" +
          "Твоя реєстрація завершена.\n\n" +
          "Тепер ти можеш безпосередньо спілкуватися з іншими користувачами:\n" +
          "• запитуй про роботу\n" +
          "• знаходь людей\n" +
          "• дізнавайся про зарплати & умови праці\n\n" +
          "👉 Запит у друзі не потрібен — відкрий профіль і надіслати повідомлення.\n" +
          "💬 Починай зараз!\n\n" +
          "RePose допомагає тобі як при пошуку роботи, так і якщо ти вже працюєш, адже нова можливість може з'явитися будь-якої миті.\n\n" +
          "Якщо ти не знаєш місцевої мови, це не проблема — ти знайдеш людей, які розмовляють твоєю мовою.\n\n" +
          "Скористайся RePose 🎉\n" +
          "Багато людей отримують реферальні бонуси, рекомендуючи інших компаніям.\n" +
          "RePose тримає тебе на зв'язку з реальним ринком праці.",
      };

      const welcomeText = welcomeTexts[locale] || welcomeTexts["en"];

      const now = admin.firestore.Timestamp.now();

      const chatRef = db.collection("chats").doc(chatId);
      const chatSnap = await chatRef.get();

      if (!chatSnap.exists) {
        await chatRef.set({
          members: [SYSTEM_BOT_UID, userId],
          hasMessages: true,
          lastMessage: welcomeText.substring(0, 80),
          lastMessageAt: now,
          lastMessageAtServer: admin.firestore.FieldValue.serverTimestamp(),
          hiddenFor: { [SYSTEM_BOT_UID]: false, [userId]: false },
          seen: { [SYSTEM_BOT_UID]: true, [userId]: false },
          typing: { [SYSTEM_BOT_UID]: false, [userId]: false },
        });
      }

      await chatRef.collection("messages").add({
        type: "text",
        from: SYSTEM_BOT_UID,
        text: welcomeText,
        createdAt: now,
        createdAtServer: admin.firestore.FieldValue.serverTimestamp(),
        deletedFor: { [SYSTEM_BOT_UID]: false, [userId]: false },
      });

      // Update new user's inbox so the message shows up
      await db
        .collection("users")
        .doc(userId)
        .collection("inbox")
        .doc(chatId)
        .set(
          {
            chatId,
            otherUid: SYSTEM_BOT_UID,
            lastMessage: welcomeText.substring(0, 80),
            lastMessageAt: now,
            hidden: false,
            hasMessages: true,
            unreadCount: 1,
          },
          { merge: true }
        );

      // Schedule follow-up message 24 hours after registration
      await db.collection("users").doc(userId).set(
        {
          followUpAt: admin.firestore.Timestamp.fromMillis(Date.now() + 24 * 60 * 60 * 1000),
          followUpSent: false,
        },
        { merge: true }
      );
    } catch (e) {
      console.error("onNewUser welcome chat message error:", e);
    }
  }
);

// ── Scheduled: send day-2 follow-up message ──────────────────────────────────
exports.sendFollowUpMessages = onSchedule(
  // Cadence sized for the 100k MAU target. Old config (1h × limit 100)
  // capped at ~2.4k follow-ups/day, which would back up during onboarding
  // spikes. 15min × limit 500 lifts the ceiling to ~48k/day with the same
  // per-run cost profile.
  { schedule: "every 15 minutes", region: "europe-west1" },
  async () => {
    const db = admin.firestore();
    const now = admin.firestore.Timestamp.now();

    // Find users whose followUpAt has passed and haven't received the follow-up yet
    const snap = await db
      .collection("users")
      .where("followUpSent", "==", false)
      .where("followUpAt", "<=", now)
      .limit(500)
      .get();

    if (snap.empty) return;

    const followUpTexts = {
      el:
        "💡 Μην ξεχάσεις: μπορείς και εσύ να ανεβάσεις μια αγγελία αν ψάχνεις συνεργασία / mini job / εξ αποστάσεως εργασία. Έτσι ενημερώνεις άμεσα άλλους χρήστες που ενδιαφέρονται και βοηθάς την κοινότητα να βρίσκει πιο γρήγορα ευκαιρίες.\n\n" +
        "👉 Είναι καλό γιατί:\n" +
        "• αυξάνεις τις πιθανότητες να βρεις άμεσα άτομα ή δουλειά\n" +
        "• βοηθάς άλλους που ψάχνουν ακριβώς αυτό που προσφέρεις\n" +
        "• κρατάς την αγορά εργασίας ενεργή και ενημερωμένη\n" +
        "• μπορείς να πάρεις άμεση απάντηση από ενδιαφερόμενους\n\n" +
        "👉 Με μία αγγελία μπορείς να συνδεθείς πιο γρήγορα με τις σωστές ευκαιρίες.\n\n" +
        "🚀 Σήμερα βάζεις εσύ μια αγγελία, αύριο μπορεί να βοηθήσει κάποιος άλλος — ίσως και ο ΜΕΛΛΟΝΤΙΚΟΣ σου συνεργάτης! 🔥",
      en:
        "💡 Don't forget: you can also post a listing if you're looking for collaboration / mini job / remote work. This way you instantly reach other interested users and help the community find opportunities faster.\n\n" +
        "👉 It's beneficial because:\n" +
        "• you increase your chances of finding people or a job right away\n" +
        "• you help others who are looking for exactly what you offer\n" +
        "• you keep the job market active and up to date\n" +
        "• you can get an immediate response from interested parties\n\n" +
        "👉 With one listing you can connect faster with the right opportunities.\n\n" +
        "🚀 Today you post a listing, tomorrow someone else might help you — maybe even your FUTURE collaborator! 🔥",
      sq:
        "💡 Mos harroni: mund të postoni gjithashtu një njoftim nëse kërkoni bashkëpunim / mini punë / punë nga distanca. Kështu arrini menjëherë përdoruesit e tjerë të interesuar.\n\n" +
        "👉 Është e dobishme sepse:\n" +
        "• rritni shanset tuaja për të gjetur njerëz ose punë menjëherë\n" +
        "• ndihmoni të tjerët që kërkojnë pikërisht atë që ofroni\n" +
        "• mbani tregun e punës aktiv\n" +
        "• mund të merrni një përgjigje të menjëhershme\n\n" +
        "🚀 Sot vendos njoftimin ti, nesër mund të ndihmojë dikush tjetër! 🔥",
      ar:
        "💡 لا تنسَ: يمكنك أيضاً نشر إعلان إذا كنت تبحث عن تعاون / عمل بسيط / عمل عن بُعد. بهذه الطريقة تصل فوراً إلى مستخدمين مهتمين.\n\n" +
        "👉 هذا مفيد لأنه:\n" +
        "• يزيد فرصك في إيجاد أشخاص أو عمل فوراً\n" +
        "• تساعد الآخرين الذين يبحثون عن ما تقدمه\n" +
        "• تحافظ على سوق العمل نشطاً\n" +
        "• يمكنك الحصول على رد فوري\n\n" +
        "🚀 اليوم تضع إعلاناً، وغداً قد يساعدك شخص آخر! 🔥",
      bg:
        "💡 Не забравяй: можеш и ти да публикуваш обява, ако търсиш сътрудничество / мини работа / дистанционна работа. Така моментално достигаш до заинтересовани потребители.\n\n" +
        "👉 Ползите са:\n" +
        "• увеличаваш шансовете си да намериш хора или работа веднага\n" +
        "• помагаш на другите, които търсят точно това, което предлагаш\n" +
        "• поддържаш пазара на труда активен\n" +
        "• можеш да получиш незабавен отговор\n\n" +
        "🚀 Днес пускаш обява, утре може друг да ти помогне! 🔥",
      de:
        "💡 Vergiss nicht: Du kannst auch eine Anzeige aufgeben, wenn du Zusammenarbeit / Mini-Job / Remote-Arbeit suchst. So erreichst du sofort andere interessierte Nutzer.\n\n" +
        "👉 Das ist vorteilhaft, weil:\n" +
        "• du deine Chancen erhöhst, sofort Menschen oder Arbeit zu finden\n" +
        "• du anderen hilfst, die genau das suchen, was du anbietest\n" +
        "• du den Arbeitsmarkt aktiv und aktuell hältst\n" +
        "• du eine sofortige Antwort von Interessierten bekommen kannst\n\n" +
        "🚀 Heute stellst du eine Anzeige ein, morgen könnte dir jemand anderes helfen! 🔥",
      fr:
        "💡 N'oublie pas: tu peux aussi publier une annonce si tu cherches de la collaboration / mini job / travail à distance. Ainsi tu touches immédiatement d'autres utilisateurs intéressés.\n\n" +
        "👉 C'est bénéfique parce que:\n" +
        "• tu augmentes tes chances de trouver des gens ou un emploi tout de suite\n" +
        "• tu aides les autres qui cherchent exactement ce que tu offres\n" +
        "• tu gardes le marché du travail actif\n" +
        "• tu peux obtenir une réponse immédiate\n\n" +
        "🚀 Aujourd'hui tu postes une annonce, demain quelqu'un d'autre pourrait t'aider! 🔥",
      it:
        "💡 Non dimenticare: puoi anche pubblicare un annuncio se cerchi collaborazione / mini lavoro / lavoro da remoto. Così raggiungi immediatamente altri utenti interessati.\n\n" +
        "👉 È vantaggioso perché:\n" +
        "• aumenti le tue possibilità di trovare persone o lavoro subito\n" +
        "• aiuti altri che cercano esattamente quello che offri\n" +
        "• mantieni il mercato del lavoro attivo\n" +
        "• puoi ricevere una risposta immediata\n\n" +
        "🚀 Oggi pubblichi un annuncio, domani qualcun altro potrebbe aiutarti! 🔥",
      ro:
        "💡 Nu uita: poți și tu să publici un anunț dacă cauți colaborare / mini job / muncă la distanță. Astfel ajungi imediat la alți utilizatori interesați.\n\n" +
        "👉 Este benefic deoarece:\n" +
        "• îți crești șansele de a găsi oameni sau un loc de muncă imediat\n" +
        "• îi ajuți pe alții care caută exact ce oferi tu\n" +
        "• menții piața muncii activă\n" +
        "• poți primi un răspuns imediat\n\n" +
        "🚀 Azi pui un anunț, mâine poate te va ajuta altcineva! 🔥",
      ru:
        "💡 Не забывай: ты тоже можешь разместить объявление, если ищешь сотрудничество / мини-работу / удалённую работу. Так ты мгновенно достигаешь заинтересованных пользователей.\n\n" +
        "👉 Это выгодно, потому что:\n" +
        "• ты увеличиваешь шансы найти людей или работу прямо сейчас\n" +
        "• помогаешь другим, которые ищут именно то, что ты предлагаешь\n" +
        "• поддерживаешь рынок труда активным\n" +
        "• можешь получить немедленный ответ\n\n" +
        "🚀 Сегодня ты размещаешь объявление, завтра кто-то другой может помочь тебе! 🔥",
      es:
        "💡 No olvides: también puedes publicar un anuncio si buscas colaboración / mini trabajo / trabajo remoto. Así llegas inmediatamente a otros usuarios interesados.\n\n" +
        "👉 Es beneficioso porque:\n" +
        "• aumentas tus posibilidades de encontrar personas o trabajo de inmediato\n" +
        "• ayudas a otros que buscan exactamente lo que ofreces\n" +
        "• mantienes el mercado laboral activo\n" +
        "• puedes obtener una respuesta inmediata\n\n" +
        "🚀 ¡Hoy publicas un anuncio, mañana alguien más podría ayudarte! 🔥",
      tr:
        "💡 Unutma: işbirliği / mini iş / uzaktan çalışma arıyorsan bir ilan da sen verebilirsin. Bu şekilde ilgilenen diğer kullanıcılara anında ulaşırsın.\n\n" +
        "👉 Faydalıdır çünkü:\n" +
        "• hemen insan veya iş bulma şansını artırırsın\n" +
        "• tam olarak sunduğun şeyi arayan başkalarına yardım edersin\n" +
        "• iş piyasasını aktif tutarsın\n" +
        "• ilgilenenlerden anında yanıt alabilirsin\n\n" +
        "🚀 Bugün ilan veriyorsun, yarın başkası sana yardım edebilir! 🔥",
      pt:
        "💡 Não te esqueças: também podes publicar um anúncio se procuras colaboração / mini trabalho / trabalho remoto. Assim chegas imediatamente a outros utilizadores interessados.\n\n" +
        "👉 É vantajoso porque:\n" +
        "• aumentas as tuas hipóteses de encontrar pessoas ou emprego de imediato\n" +
        "• ajudas outros que procuram exatamente o que ofereces\n" +
        "• mantens o mercado de trabalho ativo\n" +
        "• podes receber uma resposta imediata\n\n" +
        "🚀 Hoje publicas um anúncio, amanhã alguém pode ajudar-te! 🔥",
      uk:
        "💡 Не забувай: ти теж можеш розмістити оголошення, якщо шукаєш співпрацю / міні-роботу / дистанційну роботу. Так ти миттєво досягаєш зацікавлених користувачів.\n\n" +
        "👉 Це вигідно, тому що:\n" +
        "• ти збільшуєш шанси знайти людей або роботу прямо зараз\n" +
        "• допомагаєш іншим, які шукають саме те, що ти пропонуєш\n" +
        "• підтримуєш ринок праці активним\n" +
        "• можеш отримати негайну відповідь\n\n" +
        "🚀 Сьогодні розміщуєш оголошення, завтра хтось інший може допомогти тобі! 🔥",
    };

    const batch = db.batch();
    const promises = [];

    for (const userDoc of snap.docs) {
      const userId = userDoc.id;
      const userData = userDoc.data();
      const locale = (userData.prefs?.locale || "en").toString().trim().toLowerCase();
      const followUpText = followUpTexts[locale] || followUpTexts["en"];

      const ids = [SYSTEM_BOT_UID, userId].sort();
      const chatId = `${ids[0]}_${ids[1]}`;
      const nowTs = admin.firestore.Timestamp.now();

      const chatRef = db.collection("chats").doc(chatId);
      const msgRef = chatRef.collection("messages").doc();

      promises.push(
        (async () => {
          try {
            const chatSnap = await chatRef.get();
            if (!chatSnap.exists) {
              await chatRef.set({
                members: [SYSTEM_BOT_UID, userId],
                hasMessages: true,
                lastMessage: followUpText.substring(0, 80),
                lastMessageAt: nowTs,
                lastMessageAtServer: admin.firestore.FieldValue.serverTimestamp(),
                hiddenFor: { [SYSTEM_BOT_UID]: false, [userId]: false },
                seen: { [SYSTEM_BOT_UID]: true, [userId]: false },
                typing: { [SYSTEM_BOT_UID]: false, [userId]: false },
              });
            } else {
              await chatRef.update({
                lastMessage: followUpText.substring(0, 80),
                lastMessageAt: nowTs,
                seen: { [SYSTEM_BOT_UID]: true, [userId]: false },
              });
            }

            await msgRef.set({
              type: "text",
              from: SYSTEM_BOT_UID,
              text: followUpText,
              createdAt: nowTs,
              createdAtServer: admin.firestore.FieldValue.serverTimestamp(),
              deletedFor: { [SYSTEM_BOT_UID]: false, [userId]: false },
            });

            await db
              .collection("users")
              .doc(userId)
              .collection("inbox")
              .doc(chatId)
              .set(
                {
                  chatId,
                  otherUid: SYSTEM_BOT_UID,
                  lastMessage: followUpText.substring(0, 80),
                  lastMessageAt: nowTs,
                  hidden: false,
                  hasMessages: true,
                  unreadCount: admin.firestore.FieldValue.increment(1),
                },
                { merge: true }
              );

            // Send push notification
            const token = userData.fcmToken;
            if (token && typeof token === "string" && token.length >= 10) {
              const pushTitles = {
                el: "💡 Μια υπενθύμιση από το RePose",
                en: "💡 A reminder from RePose",
                sq: "💡 Një kujtesë nga RePose",
                ar: "💡 تذكير من RePose",
                bg: "💡 Напомняне от RePose",
                de: "💡 Eine Erinnerung von RePose",
                fr: "💡 Un rappel de RePose",
                it: "💡 Un promemoria da RePose",
                ro: "💡 Un memento de la RePose",
                ru: "💡 Напоминание от RePose",
                es: "💡 Un recordatorio de RePose",
                tr: "💡 RePose'dan bir hatırlatma",
                pt: "💡 Um lembrete do RePose",
                uk: "💡 Нагадування від RePose",
              };
              try {
                await admin.messaging().send({
                  token,
                  notification: {
                    title: pushTitles[locale] || pushTitles["en"],
                    body: followUpText.substring(0, 120),
                  },
                  data: { type: "follow_up", userId: String(userId) },
                  android: { priority: "high", notification: { channelId: "chat_channel" } },
                  apns: { payload: { aps: { sound: "default" } } },
                });
              } catch (_) {}
            }

            await db.collection("users").doc(userId).update({ followUpSent: true });
          } catch (e) {
            console.error(`sendFollowUpMessages error for user ${userId}:`, e);
          }
        })()
      );
    }

    await Promise.all(promises);
  }
);
// =====================================================================
// onUserDeleted — Firestore cleanup when a Firebase Auth user is deleted
// =====================================================================
//
// Why a function (instead of doing the cleanup on the client):
//   If the client deletes Firestore data first and then user.delete()
//   throws (e.g. requires-recent-login, network drop), we end up with a
//   "zombie" Auth account that blocks re-registration with the same
//   email. Doing it the other way — Auth-delete first, Firestore via
//   this trigger — guarantees the Auth side is always cleared first.
//   `failurePolicy: true` enables built-in retries (up to 7 days) so
//   transient Firestore errors don't leak orphan data.

const functionsV1 = require("firebase-functions/v1");

exports.onUserDeleted = functionsV1
  .runWith({ failurePolicy: true })
  .region("europe-west1")
  .auth.user()
  .onDelete(async (user) => {
    const uid = user.uid;
    const db = admin.firestore();

    async function deleteQuery(query) {
      while (true) {
        const snap = await query.limit(400).get();
        if (snap.empty) break;
        const batch = db.batch();
        snap.docs.forEach((d) => batch.delete(d.ref));
        await batch.commit();
        if (snap.size < 400) break;
      }
    }

    async function deleteSubcollection(parentRef, subName) {
      while (true) {
        const snap = await parentRef.collection(subName).limit(400).get();
        if (snap.empty) break;
        const batch = db.batch();
        snap.docs.forEach((d) => batch.delete(d.ref));
        await batch.commit();
        if (snap.size < 400) break;
      }
    }

    try {
      // 1) job posts created by this user
      await deleteQuery(
        db.collection("job_posts").where("createdBy", "==", uid)
      );

      // 2) chats where the user was a member, plus messages subcollections
      const chats = await db
        .collection("chats")
        .where("members", "array-contains", uid)
        .get();
      for (const chatDoc of chats.docs) {
        await deleteSubcollection(chatDoc.ref, "messages");
        await chatDoc.ref.delete();
      }

      // 3) per-user subcollections on the user doc
      const userRef = db.collection("users").doc(uid);
      await deleteSubcollection(userRef, "inbox");
      await deleteSubcollection(userRef, "blocked");

      // 4) ratings authored by the user
      await deleteQuery(
        db.collection("ratings").where("fromUid", "==", uid)
      );

      // 5) the user document itself
      await userRef.delete();

      console.log(`onUserDeleted: cleaned up uid=${uid}`);
    } catch (e) {
      console.error(`onUserDeleted failed for uid=${uid}:`, e);
      throw e; // re-throw so failurePolicy retries
    }
  });

// =====================================================================
// CHAT META DENORMALIZATION — inbox docs cache the other user's
// nickname/avatar/status so the chats screen doesn't have to open one
// users/{otherUid}.snapshots() listener per row (an N+1 that explodes
// with both chat count and concurrent users at scale).
// =====================================================================

const { onDocumentUpdated } = require("firebase-functions/v2/firestore");

const _CHAT_META_FIELDS = ["nickname", "avatar", "status"];

function _pickChatMeta(userData) {
  const u = userData || {};
  return {
    otherNickname: (u.nickname || "").toString(),
    otherAvatar: (u.avatar || "").toString(),
    otherStatus: u.status || null,
  };
}

// 1) When an inbox doc is created (first chat with someone), backfill the
// cached meta from that user's profile.
exports.onInboxCreated = onDocumentCreated(
  { document: "users/{ownerUid}/inbox/{chatId}", region: "europe-west1" },
  async (event) => {
    const data = event.data?.data();
    if (!data) return;

    const otherUid = (data.otherUid || "").toString();
    if (!otherUid) return;

    const db = admin.firestore();
    try {
      const otherSnap = await db.collection("users").doc(otherUid).get();
      if (!otherSnap.exists) return;
      await event.data.ref.set(_pickChatMeta(otherSnap.data()), { merge: true });
    } catch (e) {
      console.error(`onInboxCreated meta backfill failed (uid=${otherUid}):`, e);
    }
  }
);

// Fields that, when changed on the user doc, must be propagated to the
// chat doc's memberMeta map (read by onNewMessage to avoid a per-message
// users.get() round-trip).
const _CHAT_MEMBER_META_FIELDS = ["nickname", "avatar", "fcmToken"];

// 2) When a user's nickname/avatar/status/fcmToken changes, propagate to
//    (a) every inbox doc that points at them (chats list display)
//    (b) every chat doc memberMeta map they're a member of (push routing)
//
// Uses a collection group query on `otherUid` for (a) — requires the
// matching index in firestore.indexes.json.
//
// Skips presence-only writes (which fire every 10s) so we don't fan out a
// background write storm.
exports.onUserMetaChanged = onDocumentUpdated(
  { document: "users/{userId}", region: "europe-west1" },
  async (event) => {
    const before = event.data?.before?.data() || {};
    const after = event.data?.after?.data() || {};

    const inboxChanged = _CHAT_META_FIELDS.some(
      (f) => JSON.stringify(before[f]) !== JSON.stringify(after[f])
    );
    const memberMetaChanged = _CHAT_MEMBER_META_FIELDS.some(
      (f) => JSON.stringify(before[f]) !== JSON.stringify(after[f])
    );
    if (!inboxChanged && !memberMetaChanged) return;

    const userId = event.params.userId;
    const db = admin.firestore();

    if (inboxChanged) {
      try {
        const targets = await db
          .collectionGroup("inbox")
          .where("otherUid", "==", userId)
          .get();
        if (!targets.empty) {
          const meta = _pickChatMeta(after);
          const docs = targets.docs;
          for (let i = 0; i < docs.length; i += 400) {
            const slice = docs.slice(i, i + 400);
            const batch = db.batch();
            for (const d of slice) batch.set(d.ref, meta, { merge: true });
            await batch.commit();
          }
        }
      } catch (e) {
        console.error(`onUserMetaChanged inbox propagate failed (uid=${userId}):`, e);
      }
    }

    if (memberMetaChanged) {
      try {
        const chats = await db
          .collection("chats")
          .where("members", "array-contains", userId)
          .get();
        if (!chats.empty) {
          const memberPatch = {
            [`memberMeta.${userId}.nickname`]: (after.nickname || "").toString(),
            [`memberMeta.${userId}.avatar`]: (after.avatar || "").toString(),
            [`memberMeta.${userId}.fcmToken`]: (after.fcmToken || "").toString(),
          };
          const docs = chats.docs;
          for (let i = 0; i < docs.length; i += 400) {
            const slice = docs.slice(i, i + 400);
            const batch = db.batch();
            for (const d of slice) batch.update(d.ref, memberPatch);
            await batch.commit();
          }
        }
      } catch (e) {
        console.error(`onUserMetaChanged memberMeta propagate failed (uid=${userId}):`, e);
      }
    }
  }
);

// 3) When a chat is created, seed memberMeta from both members' user docs
//    so onNewMessage doesn't have to fetch them on the very first message.
exports.onChatCreated = onDocumentCreated(
  { document: "chats/{chatId}", region: "europe-west1" },
  async (event) => {
    const data = event.data?.data();
    if (!data) return;

    const members = Array.isArray(data.members) ? data.members : [];
    if (members.length === 0) return;

    const db = admin.firestore();
    try {
      const snaps = await Promise.all(
        members.map((uid) => db.collection("users").doc(uid).get())
      );

      const memberMeta = {};
      for (const snap of snaps) {
        if (!snap.exists) continue;
        const u = snap.data() || {};
        memberMeta[snap.id] = {
          nickname: (u.nickname || "").toString(),
          avatar: (u.avatar || "").toString(),
          fcmToken: (u.fcmToken || "").toString(),
        };
      }
      if (Object.keys(memberMeta).length === 0) return;

      await event.data.ref.set({ memberMeta }, { merge: true });
    } catch (e) {
      console.error(`onChatCreated memberMeta seed failed (chatId=${event.params.chatId}):`, e);
    }
  }
);

// ============================================================
// ✅ EMAIL OTP VERIFICATION (custom flow, replaces Firebase
//    email link verification for email/password sign-ups)
// ============================================================

const nodemailer = require("nodemailer");
const crypto = require("crypto");
const { defineSecret } = require("firebase-functions/params");

// Stored as Secret Manager secrets — set via:
//   firebase functions:secrets:set GMAIL_USER
//   firebase functions:secrets:set GMAIL_APP_PASSWORD
const GMAIL_USER = defineSecret("GMAIL_USER");
const GMAIL_APP_PASSWORD = defineSecret("GMAIL_APP_PASSWORD");

const OTP_TTL_MS = 5 * 60 * 1000;     // 5 minutes
const OTP_MAX_ATTEMPTS = 5;
const OTP_RESEND_COOLDOWN_MS = 60 * 1000; // 60s between resends

function generateOtp() {
  // 6-digit zero-padded — readable, easy to type.
  return crypto.randomInt(0, 1000000).toString().padStart(6, "0");
}

function otpRef(uid) {
  return admin.firestore().collection("email_otp").doc(uid);
}

async function sendOtpEmail(toEmail, code, locale) {
  const isEl = (locale || "el").toLowerCase().startsWith("el");
  const subject = isEl
    ? "Ο κωδικός επιβεβαίωσης για το RePose"
    : "Your RePose verification code";
  const text = isEl
    ? `Ο κωδικός επιβεβαίωσης σου είναι:\n\n  ${code}\n\nΛήγει σε 5 λεπτά. Μην τον μοιραστείς με κανέναν.\n\n— RePose`
    : `Your RePose verification code is:\n\n  ${code}\n\nIt expires in 5 minutes. Don\u2019t share it with anyone.\n\n— RePose`;
  const html = `<!doctype html><html><body style="font-family:-apple-system,Segoe UI,Helvetica,Arial,sans-serif;line-height:1.45;color:#111;padding:24px;max-width:520px;margin:0 auto"><h2 style="color:#0c4a6e;margin:0 0 12px">RePose</h2><p>${
    isEl
      ? "Ο κωδικός επιβεβαίωσης σου είναι:"
      : "Your verification code is:"
  }</p><div style="font-size:32px;font-weight:900;letter-spacing:6px;background:#f3f4f6;padding:16px 24px;border-radius:8px;text-align:center;margin:16px 0">${code}</div><p style="color:#444;font-size:13px">${
    isEl
      ? "Λήγει σε 5 λεπτά. Μην τον μοιραστείς με κανέναν."
      : "Expires in 5 minutes. Do not share it."
  }</p></body></html>`;

  const transporter = nodemailer.createTransport({
    service: "gmail",
    auth: {
      user: GMAIL_USER.value(),
      pass: GMAIL_APP_PASSWORD.value(),
    },
  });

  await transporter.sendMail({
    from: `"RePose" <${GMAIL_USER.value()}>`,
    to: toEmail,
    subject,
    text,
    html,
  });
}

exports.sendVerificationOTP = onCall(
  {
    region: "europe-west1",
    secrets: [GMAIL_USER, GMAIL_APP_PASSWORD],
  },
  async (request) => {
    const uid = requireAuth(request);
    const user = await admin.auth().getUser(uid);
    if (!user.email) {
      throw new HttpsError("failed-precondition", "Account has no email.");
    }
    if (user.emailVerified) {
      // Already verified — nothing to send.
      return { ok: true, alreadyVerified: true };
    }

    const ref = otpRef(uid);
    const snap = await ref.get();
    const now = Date.now();
    if (snap.exists) {
      const last = snap.data().createdAt || 0;
      if (now - last < OTP_RESEND_COOLDOWN_MS) {
        const wait = Math.ceil((OTP_RESEND_COOLDOWN_MS - (now - last)) / 1000);
        throw new HttpsError(
          "resource-exhausted",
          `Please wait ${wait}s before requesting another code.`
        );
      }
    }

    const code = generateOtp();
    await ref.set({
      code,
      createdAt: now,
      expiresAt: now + OTP_TTL_MS,
      attempts: 0,
      email: user.email,
    });

    const locale = request.data?.locale || "el";
    try {
      await sendOtpEmail(user.email, code, locale);
    } catch (e) {
      console.error("sendOtpEmail failed", e);
      throw new HttpsError("internal", "Failed to send email.");
    }
    return { ok: true };
  }
);

exports.verifyEmailOTP = onCall(
  { region: "europe-west1" },
  async (request) => {
    const uid = requireAuth(request);
    const code = (request.data?.code || "").toString().trim();
    if (!/^\d{6}$/.test(code)) {
      throw new HttpsError("invalid-argument", "Code must be 6 digits.");
    }

    const ref = otpRef(uid);
    const snap = await ref.get();
    if (!snap.exists) {
      throw new HttpsError("not-found", "No active code. Please request a new one.");
    }
    const data = snap.data();
    const now = Date.now();
    if (now > (data.expiresAt || 0)) {
      await ref.delete().catch(() => {});
      throw new HttpsError("deadline-exceeded", "Code expired. Request a new one.");
    }
    if ((data.attempts || 0) >= OTP_MAX_ATTEMPTS) {
      await ref.delete().catch(() => {});
      throw new HttpsError("resource-exhausted", "Too many attempts. Request a new code.");
    }
    if (data.code !== code) {
      await ref.update({ attempts: (data.attempts || 0) + 1 });
      throw new HttpsError("invalid-argument", "Incorrect code.");
    }

    // ✅ Match — verify the auth user and clean up the OTP doc.
    await admin.auth().updateUser(uid, { emailVerified: true });
    await ref.delete().catch(() => {});
    return { ok: true };
  }
);

// =====================================================================
// exportMyData — GDPR Article 20 (right to data portability).
// Returns all data the user has in the system as a single JSON object
// the client can save to a file. Rate-limited to 1 call per hour per
// user to keep the read cost bounded.
// =====================================================================
exports.exportMyData = onCall(
  { region: "europe-west1" },
  async (request) => {
    const uid = requireAuth(request);
    const db = admin.firestore();

    const rl = await enforceRateLimits(db, uid, [
      { key: "export_1h", windowMs: 60 * 60 * 1000, maxHits: 1 },
      { key: "export_24h", windowMs: 24 * 60 * 60 * 1000, maxHits: 5 },
    ]);
    if (!rl.ok) {
      const mins = Math.ceil((rl.resetAtMs - Date.now()) / 60000);
      throw new HttpsError(
        "resource-exhausted",
        `You can export your data once per hour. Try again in ${mins}min.`
      );
    }

    function serialize(doc) {
      const data = doc.data() || {};
      return JSON.parse(JSON.stringify(data, (_k, v) => {
        if (v && typeof v === "object" && typeof v.toDate === "function") {
          return v.toDate().toISOString();
        }
        if (v && typeof v === "object" && v._latitude !== undefined) {
          return { lat: v._latitude, lng: v._longitude };
        }
        return v;
      }));
    }

    async function collectSub(parentRef, name) {
      const out = [];
      const snap = await parentRef.collection(name).get();
      snap.docs.forEach((d) => out.push({ id: d.id, ...serialize(d) }));
      return out;
    }

    const userRef = db.collection("users").doc(uid);
    const [userDoc, jobs, ratingsAuthored, ratingsReceived, inbox, blocked]
      = await Promise.all([
        userRef.get(),
        db.collection("job_posts").where("createdBy", "==", uid).get(),
        db.collection("ratings").where("fromUid", "==", uid).get(),
        db.collection("ratings").where("toUid", "==", uid).get(),
        collectSub(userRef, "inbox"),
        collectSub(userRef, "blocked"),
      ]);

    const chatsSnap = await db
      .collection("chats")
      .where("members", "array-contains", uid)
      .get();
    const chats = [];
    for (const chatDoc of chatsSnap.docs) {
      const messages = await collectSub(chatDoc.ref, "messages");
      chats.push({
        id: chatDoc.id,
        ...serialize(chatDoc),
        messages,
      });
    }

    const authUser = await admin.auth().getUser(uid);

    return {
      exportedAt: new Date().toISOString(),
      schemaVersion: 1,
      account: {
        uid,
        email: authUser.email || null,
        emailVerified: authUser.emailVerified,
        createdAt: authUser.metadata.creationTime,
        lastSignInAt: authUser.metadata.lastSignInTime,
        providers: authUser.providerData.map((p) => p.providerId),
      },
      profile: userDoc.exists ? serialize(userDoc) : null,
      jobPosts: jobs.docs.map((d) => ({ id: d.id, ...serialize(d) })),
      ratingsAuthored: ratingsAuthored.docs.map((d) => ({ id: d.id, ...serialize(d) })),
      ratingsReceived: ratingsReceived.docs.map((d) => ({ id: d.id, ...serialize(d) })),
      inbox,
      blocked,
      chats,
    };
  }
);
