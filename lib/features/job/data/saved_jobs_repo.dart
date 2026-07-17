import 'package:ergasiagr/services/local/local_auth_service.dart';
import 'package:ergasiagr/services/local/local_store.dart';

class SavedJobsRepo {
  static String get _uid => LocalAuthService.instance.currentUser?.uid ?? '';

  static Future<bool> isSaved(String jobId) async {
    if (_uid.isEmpty) return false;
    final doc = await LocalStore.instance.get('saved_jobs_$_uid', jobId);
    return doc.exists;
  }

  static Future<void> save(String jobId, Map<String, dynamic> jobData) async {
    if (_uid.isEmpty) return;
    await LocalStore.instance.set('saved_jobs_$_uid', jobId, {
      'jobId': jobId,
      'savedAt': DateTime.now().toIso8601String(),
      'title': jobData['title'] ?? '',
      'company': jobData['company'] ?? '',
      'city': jobData['city'] ?? '',
      'createdBy': jobData['createdBy'] ?? '',
    });
  }

  static Future<void> unsave(String jobId) async {
    if (_uid.isEmpty) return;
    await LocalStore.instance.delete('saved_jobs_$_uid', jobId);
  }

  static Stream<LocalQuerySnapshot> savedStream() {
    if (_uid.isEmpty) return const Stream.empty();
    return LocalStore.instance.queryStream('saved_jobs_$_uid');
  }
}
