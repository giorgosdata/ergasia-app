import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'notification_services.dart';

class PushService {
  static bool _inited = false;

  static Future<void> init() async {
    if (_inited) return;
    _inited = true;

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
}
