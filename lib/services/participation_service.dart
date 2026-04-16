import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

class ParticipationService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // -------------------- date helpers --------------------
  static String _todayKey() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d'; // yyyy-mm-dd
  }

  static DateTime? _parseDayKey(String key) {
    // expects yyyy-mm-dd
    if (key.length != 10) return null;
    final y = int.tryParse(key.substring(0, 4));
    final m = int.tryParse(key.substring(5, 7));
    final d = int.tryParse(key.substring(8, 10));
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  static List<String> _lastNDaysKeys(int n) {
    final now = DateTime.now();
    final base = DateTime(now.year, now.month, now.day);
    final keys = <String>[];
    for (var i = 0; i < n; i++) {
      final dt = base.subtract(Duration(days: i));
      final y = dt.year.toString().padLeft(4, '0');
      final m = dt.month.toString().padLeft(2, '0');
      final d = dt.day.toString().padLeft(2, '0');
      keys.add('$y-$m-$d');
    }
    return keys;
  }

  // -------------------- misc helpers --------------------
  static int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return 0;
  }

  static double _clamp01(double x) => x < 0 ? 0 : (x > 1 ? 1 : x);

  // Αυστηρό normalize για job posts (δεν δίνει 1 εύκολα)
  static double _postsNorm(int posts7d) {
    if (posts7d <= 0) return 0;
    if (posts7d == 1) return 0.25;
    if (posts7d == 2) return 0.45;
    if (posts7d == 3) return 0.60;
    if (posts7d == 4) return 0.75;
    if (posts7d == 5) return 0.85;
    return 0.95; // 6+ (cap)
  }

  static double _logNorm(int value, int cap) {
    final v = min(value, cap);
    // log(1+v)/log(1+cap)
    return log(1 + v) / log(1 + cap);
  }

  // -------------------- score + badge --------------------
  static int _scoreFromParticipation(Map<String, dynamic> p) {
    final jobPosts7d = _toInt(p['jobPosts7d']);
    final messages7d = _toInt(p['messages7d']);
    final activeMinutes7d = _toInt(p['activeMinutes7d']);
    final activeDays7d = _toInt(p['activeDays7d']);
    final activeChatDays7d = _toInt(p['activeChatDays7d']);

    final cons = _clamp01(min(activeDays7d, 7) / 7.0); // 0..1
    final chatDays = _clamp01(min(activeChatDays7d, 5) / 5.0); // 0..1
    final msgs = _clamp01(_logNorm(messages7d, 80)); // 0..1 (cap 80/7d)
    final posts = _postsNorm(min(jobPosts7d, 7)); // 0..1 (cap 7/7d)
    final time = _clamp01(min(activeMinutes7d, 300) / 300.0); // cap 300m/7d

    // weights: consistency 35%, chats 25%, posts 20%, time 20%
    final chatComposite = 0.70 * chatDays + 0.30 * msgs;
    final total = 0.35 * cons + 0.25 * chatComposite + 0.20 * posts + 0.20 * time;

    final curved = pow(total, 1.35).toDouble(); // αυστηρό curve
    final score = (100 * curved).round();
    return score.clamp(0, 100);
  }

  static String _badgeFromScore(int s) {
    if (s >= 75) return 'Elite';
    if (s >= 55) return 'Active';
    if (s >= 35) return 'Regular';
    if (s >= 15) return 'Rookie';
    return 'Inactive';
  }

  // -------------------- daily map logic (rolling 7d) --------------------
  static Map<String, dynamic> _asMap(dynamic v) {
    if (v is Map) return Map<String, dynamic>.from(v);
    return <String, dynamic>{};
  }

  /// daily format:
  /// participation.daily = {
  ///   "2026-02-23": { "m": 3, "p": 1, "min": 0 }
  /// }
  ///
  /// keys:
  /// m = messages
  /// p = posts
  /// min = active minutes
  static Map<String, Map<String, int>> _loadDaily(Map<String, dynamic> p) {
    final raw = _asMap(p['daily']);
    final out = <String, Map<String, int>>{};

    raw.forEach((k, v) {
      final dayKey = k.toString();
      final mv = _asMap(v);
      out[dayKey] = {
        'm': _toInt(mv['m']),
        'p': _toInt(mv['p']),
        'min': _toInt(mv['min']),
      };
    });

    return out;
  }

  static Map<String, dynamic> _saveDaily(Map<String, Map<String, int>> daily) {
    final out = <String, dynamic>{};
    daily.forEach((k, v) {
      out[k] = {
        'm': v['m'] ?? 0,
        'p': v['p'] ?? 0,
        'min': v['min'] ?? 0,
      };
    });
    return out;
  }

  static void _cleanupDaily(Map<String, Map<String, int>> daily) {
    final keep = _lastNDaysKeys(7).toSet();
    final toRemove = <String>[];

    for (final k in daily.keys) {
      if (!keep.contains(k)) {
        toRemove.add(k);
      }
    }
    for (final k in toRemove) {
      daily.remove(k);
    }
  }

  static void _recomputeAggregates(Map<String, dynamic> p) {
    final daily = _loadDaily(p);

    // cleanup old >7 days
    _cleanupDaily(daily);

    int sumM = 0;
    int sumP = 0;
    int sumMin = 0;

    int activeDays = 0;
    int activeChatDays = 0;

    final keys = _lastNDaysKeys(7);

    for (final day in keys) {
      final row = daily[day];
      final m = row?['m'] ?? 0;
      final posts = row?['p'] ?? 0;
      final mins = row?['min'] ?? 0;

      sumM += m;
      sumP += posts;
      sumMin += mins;

      final isActive = (m > 0) || (posts > 0) || (mins > 0);
      if (isActive) activeDays += 1;

      final isChatActive = (m > 0);
      if (isChatActive) activeChatDays += 1;
    }

    p['daily'] = _saveDaily(daily);

    // ✅ true rolling 7d
    p['messages7d'] = sumM;
    p['jobPosts7d'] = sumP;
    p['activeMinutes7d'] = sumMin;
    p['activeDays7d'] = activeDays;
    p['activeChatDays7d'] = activeChatDays;

    // just for UI/analytics
    p['lastActiveDay'] = _todayKey();
    if (sumM > 0) {
      // if any messages in 7d, lastChatDay = today if today had messages, else keep best effort
      // (θα το βάζουμε σωστά όταν γράφουμε μήνυμα)
      p['lastChatDay'] = p['lastChatDay'] ?? '';
    }

    final score = _scoreFromParticipation(p);
    p['score100'] = score;
    p['badge'] = _badgeFromScore(score);
    p['updatedAt'] = FieldValue.serverTimestamp();
  }

  static void _bumpDaily({
    required Map<String, dynamic> p,
    required String day,
    int addMessages = 0,
    int addPosts = 0,
    int addMinutes = 0,
  }) {
    final daily = _loadDaily(p);

    // cleanup old first
    _cleanupDaily(daily);

    final row = daily[day] ?? {'m': 0, 'p': 0, 'min': 0};
    row['m'] = (row['m'] ?? 0) + addMessages;
    row['p'] = (row['p'] ?? 0) + addPosts;
    row['min'] = (row['min'] ?? 0) + addMinutes;

    daily[day] = row;
    p['daily'] = _saveDaily(daily);
  }

  // ============================================================
  // ✅ Public APIs
  // ============================================================

  /// Call when a user creates a job post
  static Future<void> onJobPostCreated(String uid) async {
    final userRef = _db.collection('users').doc(uid);
    final today = _todayKey();

    await _db.runTransaction((tx) async {
      final snap = await tx.get(userRef);
      final data = snap.data() ?? <String, dynamic>{};

      final rawP = data['participation'];
      final p = (rawP is Map)
          ? Map<String, dynamic>.from(rawP)
          : <String, dynamic>{};

      // ✅ bump today's posts
      _bumpDaily(p: p, day: today, addPosts: 1);

      // recompute real rolling 7d + score/badge
      _recomputeAggregates(p);

      tx.set(userRef, {'participation': p}, SetOptions(merge: true));
    });
  }

  /// Call when a user sends a message
  static Future<void> onMessageSent(String uid) async {
    final userRef = _db.collection('users').doc(uid);
    final today = _todayKey();

    await _db.runTransaction((tx) async {
      final snap = await tx.get(userRef);
      final data = snap.data() ?? <String, dynamic>{};

      final rawP = data['participation'];
      final p = (rawP is Map)
          ? Map<String, dynamic>.from(rawP)
          : <String, dynamic>{};

      // ✅ bump today's messages
      _bumpDaily(p: p, day: today, addMessages: 1);

      // useful flags
      p['lastActiveDay'] = today;
      p['lastChatDay'] = today;

      // recompute real rolling 7d + score/badge
      _recomputeAggregates(p);

      tx.set(userRef, {'participation': p}, SetOptions(merge: true));
    });
  }

  /// Optional: if later you want to track time in app (minutes)
  /// You can call this from anywhere (e.g., heartbeat every X minutes).
  static Future<void> onActiveMinutes(String uid, int minutes) async {
    if (minutes <= 0) return;

    final userRef = _db.collection('users').doc(uid);
    final today = _todayKey();

    await _db.runTransaction((tx) async {
      final snap = await tx.get(userRef);
      final data = snap.data() ?? <String, dynamic>{};

      final rawP = data['participation'];
      final p = (rawP is Map)
          ? Map<String, dynamic>.from(rawP)
          : <String, dynamic>{};

      _bumpDaily(p: p, day: today, addMinutes: minutes);

      p['lastActiveDay'] = today;

      _recomputeAggregates(p);

      tx.set(userRef, {'participation': p}, SetOptions(merge: true));
    });
  }
}
