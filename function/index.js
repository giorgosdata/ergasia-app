// functions/index.js

const admin = require("firebase-admin");
admin.initializeApp();

const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const { onCall, HttpsError } = require("firebase-functions/v2/https");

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

exports.onNewReport = onDocumentCreated("reports/{reportId}", async (event) => {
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
  "chats/{chatId}/messages/{messageId}",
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

    // 2) Push notification (αν υπάρχει token)
    const userSnap = await db.collection("users").doc(recipientId).get();
    const token = userSnap.data()?.fcmToken;
    if (!token) return;

    let senderName = chatData.memberMeta?.[senderId]?.nickname || "";
    if (!senderName) {
      const senderSnap = await db.collection("users").doc(senderId).get();
      senderName = senderSnap.data()?.nickname || "New message";
    }

    await admin.messaging().send({
      token,
      android: { priority: "high" },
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

    const db = admin.firestore();

    // Fetch all users (filter in code — notifyJobPosts defaults to true)
    const allUsersSnap = await db.collection("users").get();

    const tokens = [];
    for (const doc of allUsersSnap.docs) {
      const uid = doc.id;
      const data = doc.data() || {};

      if (uid === createdBy) continue;
      if (data.notifyJobPosts === false) continue;

      const token = data.fcmToken;
      if (token && typeof token === "string" && token.length > 10) {
        tokens.push(token);
      }
    }

    if (tokens.length === 0) return;

    const notifTitle =
      type === "hiring"
        ? `🔔 Νέα αγγελία: ${title}`
        : `🔍 Αναζήτηση εργασίας: ${title}`;
    const notifBody = city
      ? `Τοποθεσία: ${city} — Δες τη στο RePose`
      : "Νέα αγγελία δημοσιεύτηκε στο RePose";

    const CHUNK = 500;
    for (let i = 0; i < tokens.length; i += CHUNK) {
      const batch = tokens.slice(i, i + CHUNK);
      try {
        await admin.messaging().sendEachForMulticast({
          tokens: batch,
          notification: { title: notifTitle, body: notifBody },
          data: {
            type: "new_job_post",
            postId: String(postId),
            jobType: type,
          },
          android: {
            priority: "normal",
            notification: { channelId: "job_posts_channel" },
          },
        });
      } catch (e) {
        console.error("onNewJobPost sendEachForMulticast error:", e);
      }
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
          "👋 Καλώς ήρθες στο RePose!\n\n" +
          "Είμαι ο βοηθός της κοινότητας. Εδώ μπορείς να βρεις:\n" +
          "• Άτομα που μιλούν τη γλώσσα σου\n" +
          "• Πληροφορίες για δουλειές και εταιρείες\n" +
          "• Αγγελίες εργασίας (Jobs)\n\n" +
          "Πήγαινε στην Αρχική για να δεις χρήστες, ή στις Αγγελίες για ευκαιρίες εργασίας. Καλή επιτυχία! 🚀",
        en:
          "👋 Welcome to RePose!\n\n" +
          "I'm the community assistant. Here you can find:\n" +
          "• People who speak your language\n" +
          "• Information about jobs and companies\n" +
          "• Job listings\n\n" +
          "Go to Home to browse users, or to Jobs for work opportunities. Good luck! 🚀",
        sq:
          "👋 Mirë se erdhe në RePose!\n\n" +
          "Jam asistenti i komunitetit. Këtu mund të gjesh:\n" +
          "• Njerëz që flasin gjuhën tënde\n" +
          "• Informacion rreth punëve dhe kompanive\n" +
          "• Njoftimet e punës\n\n" +
          "Shko te Kryefaqja për të parë përdoruesit, ose te Punët për mundësi pune. Suksese! 🚀",
        ar:
          "👋 مرحباً بك في RePose!\n\n" +
          "أنا مساعد المجتمع. يمكنك هنا العثور على:\n" +
          "• أشخاص يتحدثون لغتك\n" +
          "• معلومات عن الوظائف والشركات\n" +
          "• إعلانات التوظيف\n\n" +
          "اذهب إلى الصفحة الرئيسية لتصفح المستخدمين، أو إلى الوظائف للحصول على فرص عمل. حظاً موفقاً! 🚀",
        bg:
          "👋 Добре дошъл в RePose!\n\n" +
          "Аз съм асистентът на общността. Тук можеш да намериш:\n" +
          "• Хора, говорещи твоя език\n" +
          "• Информация за работни места и компании\n" +
          "• Обяви за работа\n\n" +
          "Отиди в Начало, за да видиш потребители, или в Обяви за работни възможности. Успех! 🚀",
        de:
          "👋 Willkommen bei RePose!\n\n" +
          "Ich bin der Community-Assistent. Hier kannst du finden:\n" +
          "• Menschen, die deine Sprache sprechen\n" +
          "• Informationen über Jobs und Unternehmen\n" +
          "• Stellenanzeigen\n\n" +
          "Gehe zur Startseite, um Nutzer zu sehen, oder zu Jobs für Arbeitsmöglichkeiten. Viel Erfolg! 🚀",
        fr:
          "👋 Bienvenue sur RePose!\n\n" +
          "Je suis l'assistant de la communauté. Ici tu peux trouver:\n" +
          "• Des personnes qui parlent ta langue\n" +
          "• Des informations sur les emplois et les entreprises\n" +
          "• Des offres d'emploi\n\n" +
          "Va sur Accueil pour voir les utilisateurs, ou sur Emplois pour des opportunités de travail. Bonne chance! 🚀",
        it:
          "👋 Benvenuto su RePose!\n\n" +
          "Sono l'assistente della comunità. Qui puoi trovare:\n" +
          "• Persone che parlano la tua lingua\n" +
          "• Informazioni su lavori e aziende\n" +
          "• Annunci di lavoro\n\n" +
          "Vai a Home per vedere gli utenti, o a Lavori per opportunità di lavoro. Buona fortuna! 🚀",
        ro:
          "👋 Bine ai venit pe RePose!\n\n" +
          "Sunt asistentul comunității. Aici poți găsi:\n" +
          "• Persoane care vorbesc limba ta\n" +
          "• Informații despre locuri de muncă și companii\n" +
          "• Anunțuri de angajare\n\n" +
          "Mergi la Acasă pentru a vedea utilizatorii, sau la Locuri de muncă pentru oportunități. Succes! 🚀",
        ru:
          "👋 Добро пожаловать в RePose!\n\n" +
          "Я помощник сообщества. Здесь ты можешь найти:\n" +
          "• Людей, говорящих на твоём языке\n" +
          "• Информацию о работе и компаниях\n" +
          "• Объявления о вакансиях\n\n" +
          "Перейди на Главную, чтобы увидеть пользователей, или в Вакансии для поиска работы. Удачи! 🚀",
        es:
          "👋 ¡Bienvenido a RePose!\n\n" +
          "Soy el asistente de la comunidad. Aquí puedes encontrar:\n" +
          "• Personas que hablan tu idioma\n" +
          "• Información sobre trabajos y empresas\n" +
          "• Ofertas de empleo\n\n" +
          "Ve a Inicio para ver usuarios, o a Empleos para oportunidades de trabajo. ¡Buena suerte! 🚀",
        tr:
          "👋 RePose'a Hoş Geldin!\n\n" +
          "Ben topluluk asistanıyım. Burada şunları bulabilirsin:\n" +
          "• Senin dilini konuşan insanlar\n" +
          "• İş ve şirketler hakkında bilgiler\n" +
          "• İş ilanları\n\n" +
          "Kullanıcıları görmek için Ana Sayfaya, iş fırsatları için İşler'e git. İyi şanslar! 🚀",
        pt:
          "👋 Bem-vindo ao RePose!\n\n" +
          "Sou o assistente da comunidade. Aqui podes encontrar:\n" +
          "• Pessoas que falam a tua língua\n" +
          "• Informações sobre empregos e empresas\n" +
          "• Anúncios de emprego\n\n" +
          "Vai para Início para ver utilizadores, ou para Empregos para oportunidades de trabalho. Boa sorte! 🚀",
        uk:
          "👋 Ласкаво просимо до RePose!\n\n" +
          "Я помічник спільноти. Тут ти можеш знайти:\n" +
          "• Людей, які розмовляють твоєю мовою\n" +
          "• Інформацію про роботу та компанії\n" +
          "• Оголошення про вакансії\n\n" +
          "Перейди на Головну, щоб побачити користувачів, або до Вакансій для можливостей роботи. Удачі! 🚀",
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
    } catch (e) {
      console.error("onNewUser welcome chat message error:", e);
    }
  }
);