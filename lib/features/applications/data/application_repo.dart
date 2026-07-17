import 'package:ergasiagr/features/chat/data/chat_repo.dart';
import 'package:ergasiagr/services/local/local_auth_service.dart';
import 'package:ergasiagr/services/local/local_store.dart';

class ApplicationRepo {
  static String _docId(String applicantUid, String jobId) =>
      '${applicantUid}_$jobId';

  // ── Job seeker: submit application ──────────────────────────────────────

  static Future<void> apply({
    required String jobId,
    required String jobTitle,
    required String employerUid,
    required Map<String, dynamic> cvSnapshot,
  }) async {
    final uid = LocalAuthService.instance.currentUser?.uid;
    if (uid == null) return;

    final docId = _docId(uid, jobId);
    await LocalStore.instance.set('applications', docId, {
      'applicantUid': uid,
      'employerUid': employerUid,
      'jobId': jobId,
      'jobTitle': jobTitle,
      'status': 'sent',
      'appliedAt': DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
      'cvSnapshot': cvSnapshot,
    });

    // Notify employer via chat
    try {
      final chatRepo = ChatRepo();
      final chatId = await chatRepo.getOrCreateChat(employerUid);
      final nick = (cvSnapshot['nickname'] as String?)?.trim();
      final applicantName = (nick != null && nick.isNotEmpty) ? nick : 'κάποιον υποψήφιο';
      await chatRepo.sendMessage(
        chatId,
        '📩 Νέα αίτηση για "$jobTitle" από $applicantName',
      );
    } catch (_) {}
  }

  static Future<bool> hasApplied(String jobId) async {
    final uid = LocalAuthService.instance.currentUser?.uid;
    if (uid == null) return false;
    final doc = await LocalStore.instance.get(
      'applications',
      _docId(uid, jobId),
    );
    return doc.exists;
  }

  // ── Job seeker: my applications stream ──────────────────────────────────

  static Stream<LocalQuerySnapshot> myApplications() {
    final uid = LocalAuthService.instance.currentUser?.uid ?? '';
    return LocalStore.instance.queryStream(
      'applications',
      whereField: 'applicantUid',
      whereValue: uid,
    );
  }

  // ── Employer: applicants for a job ──────────────────────────────────────

  static Stream<LocalQuerySnapshot> applicantsForJob(String jobId) {
    return LocalStore.instance.queryStream(
      'applications',
      whereField: 'jobId',
      whereValue: jobId,
    );
  }

  // ── Employer: update status ──────────────────────────────────────────────

  static Future<void> updateStatus({
    required String applicantUid,
    required String jobId,
    required String status,
  }) async {
    await LocalStore.instance.update(
      'applications',
      _docId(applicantUid, jobId),
      {
        'status': status,
        'updatedAt': DateTime.now().toIso8601String(),
      },
    );
  }
}
