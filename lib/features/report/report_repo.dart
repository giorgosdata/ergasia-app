import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReportRepo {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get uid => _auth.currentUser!.uid;

  String _dayKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y$m$d'; // yyyymmdd
  }

  DocumentReference<Map<String, dynamic>> _limitDoc(String day) =>
      _db.collection('report_limits').doc('${uid}_$day');

  // 1 report / user / day
  DocumentReference<Map<String, dynamic>> _reportDocUser({
    required String day,
    required String reportedUid,
  }) =>
      _db.collection('reports').doc('u_${uid}_${reportedUid}_$day');

  // 1 report / message (unique forever)
  DocumentReference<Map<String, dynamic>> _reportDocMessage({
    required String chatId,
    required String messageId,
  }) =>
      _db.collection('reports').doc('m_${uid}_${chatId}_$messageId');

  /// ✅ User report allowed ONLY if chatId exists and you are member (rules enforce it).
  Future<void> reportUser({
    required String reportedUid,
    required String chatId,
    required String reason,
    String? details,
  }) async {
    final day = _dayKey(DateTime.now());
    final limitRef = _limitDoc(day);
    final reportRef = _reportDocUser(day: day, reportedUid: reportedUid);

    final targetKey = 'u:$reportedUid';

    await _db.runTransaction((tx) async {
      // 1) dedup
      final existingReport = await tx.get(reportRef);
      if (existingReport.exists) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'already-exists',
          message: 'Έχεις κάνει ήδη report αυτόν τον χρήστη σήμερα.',
        );
      }

      // 2) limits
      final limitSnap = await tx.get(limitRef);
      final data = limitSnap.data() ?? <String, dynamic>{};

      final count = (data['count'] ?? 0) as int;
      final targets = List<String>.from(data['targets'] ?? []);

      // 3) unique target per day
      if (targets.contains(targetKey)) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'already-exists',
          message: 'Έχεις κάνει ήδη report αυτόν τον στόχο σήμερα.',
        );
      }

      // 4) max 3/day
      if (count >= 3) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'resource-exhausted',
          message: 'Έχεις φτάσει το όριο 3 reports για σήμερα.',
        );
      }

      // 5) write report
      tx.set(reportRef, {
        'type': 'user',
        'reporterUid': uid,
        'reportedUid': reportedUid,
        'chatId': chatId,
        'reason': reason,
        'details': (details ?? ''),
        'status': 'open',
        'day': day,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 6) update limits
      tx.set(
        limitRef,
        {
          'uid': uid,
          'day': day,
          'count': count + 1,
          'targets': [...targets, targetKey],
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    });
  }

  /// ✅ Message report bound to chatId.
  Future<void> reportMessage({
    required String reportedUid,
    required String chatId,
    required String messageId,
    required String messageSnippet,
    required String reason,
    String? details,
  }) async {
    final day = _dayKey(DateTime.now());
    final limitRef = _limitDoc(day);
    final reportRef = _reportDocMessage(chatId: chatId, messageId: messageId);

    final targetKey = 'm:$chatId:$messageId';
    final snippet = messageSnippet.length > 120
        ? messageSnippet.substring(0, 120)
        : messageSnippet;

    await _db.runTransaction((tx) async {
      // 1) dedup
      final existingReport = await tx.get(reportRef);
      if (existingReport.exists) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'already-exists',
          message: 'Έχεις κάνει ήδη report αυτό το μήνυμα.',
        );
      }

      // 2) limits
      final limitSnap = await tx.get(limitRef);
      final data = limitSnap.data() ?? <String, dynamic>{};

      final count = (data['count'] ?? 0) as int;
      final targets = List<String>.from(data['targets'] ?? []);

      // 3) unique target per day
      if (targets.contains(targetKey)) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'already-exists',
          message: 'Έχεις κάνει ήδη report αυτό το μήνυμα σήμερα.',
        );
      }

      // 4) max 3/day
      if (count >= 3) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'resource-exhausted',
          message: 'Έχεις φτάσει το όριο 3 reports για σήμερα.',
        );
      }

      // 5) write report
      tx.set(reportRef, {
        'type': 'message',
        'reporterUid': uid,
        'reportedUid': reportedUid,
        'chatId': chatId,
        'messageId': messageId,
        'messageSnippet': snippet,
        'reason': reason,
        'details': (details ?? ''),
        'status': 'open',
        'day': day,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 6) update limits
      tx.set(
        limitRef,
        {
          'uid': uid,
          'day': day,
          'count': count + 1,
          'targets': [...targets, targetKey],
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    });
  }

  Future<void> blockUser(String blockedUid) async {
    final batch = _db.batch();

    // Add to my blocked list
    batch.set(
      _db.collection('users').doc(uid).collection('blocked').doc(blockedUid),
      {'blockedAt': FieldValue.serverTimestamp()},
    );

    // Notify developer via reports collection
    batch.set(
      _db.collection('reports').doc('block_${uid}_$blockedUid'),
      {
        'type': 'block',
        'reporterUid': uid,
        'reportedUid': blockedUid,
        'status': 'open',
        'createdAt': FieldValue.serverTimestamp(),
      },
    );

    await batch.commit();
  }

  Future<bool> isBlocked(String otherUid) async {
    final snap = await _db
        .collection('users')
        .doc(uid)
        .collection('blocked')
        .doc(otherUid)
        .get();
    return snap.exists;
  }
}