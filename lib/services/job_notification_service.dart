import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:ergasiagr/services/notification_services.dart';

/// Watches for new job posts in Firestore and fires a local notification
/// when one appears that matches the current employee's job category.
///
/// FCM token saving and permission requests are handled by [PushService]
/// and [main.dart] — this service does not duplicate them.
class JobNotificationService {
  static final JobNotificationService instance = JobNotificationService._();
  JobNotificationService._();

  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  StreamSubscription<QuerySnapshot>? _jobSub;
  StreamSubscription<RemoteMessage>? _fcmSub;
  bool _running = false;

  /// Start watching for new job posts.
  /// Safe to call multiple times — only one watcher will run.
  Future<void> start() async {
    if (_running) return;
    _running = true;

    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      _running = false;
      return;
    }

    // Load the user's role and job category once.
    DocumentSnapshot<Map<String, dynamic>> snap;
    try {
      snap = await _db.collection('users').doc(uid).get();
    } catch (_) {
      _running = false;
      return;
    }

    final data = snap.data() ?? {};
    final role = (data['role'] ?? '').toString().trim();

    // Employers post jobs — they don't need job-match alerts.
    if (role == 'employer') {
      _running = false;
      return;
    }

    final userJob = (data['job'] ?? '').toString().trim().toLowerCase();

    // Only watch posts created from now on.
    final since = DateTime.now();

    _jobSub?.cancel();
    _jobSub = _db
        .collection('job_posts')
        .where('createdAt', isGreaterThan: since.toIso8601String())
        .snapshots()
        .listen((snapshot) {
      for (final change in snapshot.docChanges) {
        if (change.type != DocumentChangeType.added) continue;

        final jobData = change.doc.data() ?? {};
        final createdBy = (jobData['createdBy'] ?? '').toString();
        if (createdBy == uid) continue; // skip the user's own posts

        final title = (jobData['title'] ?? '').toString().trim();
        final category =
            (jobData['category'] ?? '').toString().trim().toLowerCase();
        final company = (jobData['company'] ?? '').toString().trim();

        // Determine whether the post matches the user's job category.
        final isMatch =
            userJob.isNotEmpty && _categoriesMatch(userJob, category);

        final notifTitle =
            isMatch ? 'Νέα αγγελία για εσένα!' : 'Νέα αγγελία εργασίας!';
        final notifBody =
            company.isNotEmpty ? '$title — $company' : title;

        // Reuse the existing NotificationService to avoid a second plugin
        // instance and to keep the same Android channel ('worknow_jobs').
        NotificationService.showJobPost(
          postId: change.doc.id,
          title: notifTitle,
          body: notifBody.isNotEmpty ? notifBody : 'Δες τη νέα αγγελία!',
        );
      }
    }, onError: (_) {});

    // Also show a local notification when an FCM message arrives in the
    // foreground with a 'jobId' data field (sent by Cloud Functions).
    _fcmSub?.cancel();
    _fcmSub = FirebaseMessaging.onMessage.listen((message) {
      final jobId = message.data['jobId'] as String?;
      if (jobId == null || jobId.isEmpty) return;

      final notification = message.notification;
      final notifTitle = notification?.title ?? 'Νέα αγγελία εργασίας!';
      final notifBody = notification?.body ?? '';

      NotificationService.showJobPost(
        postId: jobId,
        title: notifTitle,
        body: notifBody.isNotEmpty ? notifBody : 'Δες τη νέα αγγελία!',
      );
    });
  }

  /// Returns true when the user's job keyword overlaps with the post category.
  bool _categoriesMatch(String userJob, String category) {
    // Split both into words and look for any overlap.
    final userWords =
        userJob.split(RegExp(r'\s+')).where((w) => w.length > 2).toList();
    if (userWords.isEmpty) return false;
    return userWords.any((w) => category.contains(w));
  }

  /// Stop the watcher (e.g. on sign-out or widget disposal).
  void dispose() {
    _jobSub?.cancel();
    _jobSub = null;
    _fcmSub?.cancel();
    _fcmSub = null;
    _running = false;
  }
}
