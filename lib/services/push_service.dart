import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'notification_services.dart';

class PushService {
  // Single global topic for new job posts. Clients toggle membership via
  // their notifyJobPosts pref (see syncJobPostsTopic). Server-side fan-out
  // is one messaging().send() call regardless of user count.
  static const String topicJobPosts = 'job_posts';

  static bool _inited = false;

  static Future<void> init() async {
    if (_inited) return;
    _inited = true;

    // Web has no FCM token flow we ship (no VAPID key, no service worker),
    // and dart:io's Platform throws if touched in a browser. Skip cleanly.
    if (kIsWeb) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final fm = FirebaseMessaging.instance;

    await fm.requestPermission(alert: true, badge: true, sound: true);

    if (Platform.isAndroid) {
      await fm.setAutoInitEnabled(true);
    }

    // Save token
    final token = await fm.getToken();
    if (token != null && token.isNotEmpty) {
      await _saveToken(user.uid, token);
    }

    // Sync topic subscription with the user's current notifyJobPosts pref.
    await syncJobPostsTopic(user.uid);

    // Token refresh
    fm.onTokenRefresh.listen((newToken) async {
      final u = FirebaseAuth.instance.currentUser;
      if (u == null) return;
      await _saveToken(u.uid, newToken);
    });

    // Foreground messages
    FirebaseMessaging.onMessage.listen((message) {
      final data = message.data;
      final type = data['type'] ?? '';

      if (type == 'new_job_post') {
        // Topic fan-out reaches the post's author too. Suppress in
        // foreground so they don't get pinged about their own post.
        final myUid = FirebaseAuth.instance.currentUser?.uid;
        final createdBy = (data['createdBy'] ?? '').toString();
        if (createdBy.isNotEmpty && createdBy == myUid) return;

        final postId = data['postId'] ?? '';
        final title = message.notification?.title ?? 'Νέα αγγελία';
        final body = message.notification?.body ?? '';
        NotificationService.showJobPost(postId: postId, title: title, body: body);
      }
    });
  }

  static Future<void> _saveToken(String uid, String token) async {
    await FirebaseFirestore.instance.collection('users').doc(uid).set(
      {'fcmToken': token},
      SetOptions(merge: true),
    );
  }

  /// Subscribe or unsubscribe the current device to the job_posts topic
  /// based on the user's notifyJobPosts pref (defaults to true).
  static Future<void> syncJobPostsTopic(String uid) async {
    final fm = FirebaseMessaging.instance;
    try {
      final snap =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final notify = snap.data()?['notifyJobPosts'] != false;
      if (notify) {
        await fm.subscribeToTopic(topicJobPosts);
      } else {
        await fm.unsubscribeFromTopic(topicJobPosts);
      }
    } catch (_) {
      // Best-effort. If this fails the user can re-toggle from profile.
    }
  }
}
