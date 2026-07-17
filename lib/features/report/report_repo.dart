import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ergasiagr/services/local/local_auth_service.dart';

class ReportRepo {
  static final _db = FirebaseFirestore.instance;

  String get uid => LocalAuthService.instance.currentUser?.uid ?? '';

  // ── Report a user ─────────────────────────────────────────────────────────
  Future<void> reportUser({
    required String reportedUid,
    required String chatId,
    required String reason,
    String? details,
  }) async {
    if (uid.isEmpty || reportedUid.isEmpty) return;
    final docId = '${uid}_${reportedUid}_${DateTime.now().millisecondsSinceEpoch}';
    await _db.collection('reports').doc(docId).set({
      'type': 'user',
      'reporterUid': uid,
      'reportedUid': reportedUid,
      'chatId': chatId,
      'reason': reason,
      'details': details ?? '',
      'status': 'pending',
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  // ── Report a message ──────────────────────────────────────────────────────
  Future<void> reportMessage({
    required String reportedUid,
    required String chatId,
    required String messageId,
    required String messageSnippet,
    required String reason,
    String? details,
  }) async {
    if (uid.isEmpty || reportedUid.isEmpty) return;
    final docId = '${uid}_${messageId}_${DateTime.now().millisecondsSinceEpoch}';
    await _db.collection('reports').doc(docId).set({
      'type': 'message',
      'reporterUid': uid,
      'reportedUid': reportedUid,
      'chatId': chatId,
      'messageId': messageId,
      'messageSnippet': messageSnippet,
      'reason': reason,
      'details': details ?? '',
      'status': 'pending',
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  // ── Report a job post ─────────────────────────────────────────────────────
  Future<void> reportJobPost({
    required String postId,
    required String postOwnerUid,
    required String reason,
    String? details,
  }) async {
    if (uid.isEmpty) return;
    final docId = '${uid}_${postId}_${DateTime.now().millisecondsSinceEpoch}';
    await _db.collection('reports').doc(docId).set({
      'type': 'job_post',
      'reporterUid': uid,
      'reportedUid': postOwnerUid,
      'postId': postId,
      'reason': reason,
      'details': details ?? '',
      'status': 'pending',
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  // ── Block a user ──────────────────────────────────────────────────────────
  Future<void> blockUser(String blockedUid) async {
    if (uid.isEmpty || blockedUid.isEmpty) return;
    await _db.collection('users').doc(uid).set({
      'blockedUsers': FieldValue.arrayUnion([blockedUid]),
    }, SetOptions(merge: true));
  }

  Future<void> unblockUser(String blockedUid) async {
    if (uid.isEmpty || blockedUid.isEmpty) return;
    await _db.collection('users').doc(uid).set({
      'blockedUsers': FieldValue.arrayRemove([blockedUid]),
    }, SetOptions(merge: true));
  }

  Future<bool> isBlocked(String otherUid) async {
    if (uid.isEmpty || otherUid.isEmpty) return false;
    try {
      final doc = await _db.collection('users').doc(uid).get();
      final blocked = List<String>.from(doc.data()?['blockedUsers'] ?? []);
      return blocked.contains(otherUid);
    } catch (_) {
      return false;
    }
  }

  Future<List<String>> myBlockedUsers() async {
    if (uid.isEmpty) return [];
    try {
      final doc = await _db.collection('users').doc(uid).get();
      return List<String>.from(doc.data()?['blockedUsers'] ?? []);
    } catch (_) {
      return [];
    }
  }
}
