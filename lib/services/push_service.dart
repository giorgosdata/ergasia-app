import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PushService {
  static const String topicJobPosts = 'job_posts';

  static Future<void> init() async {
    final messaging = FirebaseMessaging.instance;

    // Get token and store it for the current user
    final token = await messaging.getToken();
    if (token != null) await _storeToken(token);

    // Refresh token automatically
    messaging.onTokenRefresh.listen(_storeToken);

    // Subscribe to global job-posts broadcast topic
    try {
      await messaging.subscribeToTopic(topicJobPosts);
    } catch (_) {}
  }

  static Future<void> _storeToken(String token) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'fcmToken': token,
        'fcmUpdatedAt': DateTime.now().toIso8601String(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  static Future<void> syncJobPostsTopic(String uid) async {
    try {
      await FirebaseMessaging.instance.subscribeToTopic(topicJobPosts);
    } catch (_) {}
  }
}
