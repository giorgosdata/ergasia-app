import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final _fln = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(android: androidInit, iOS: iosInit);
    await _fln.initialize(initSettings);
  }

  static int _notifId(String key) => key.hashCode & 0x7fffffff;

  // ── Chat ──────────────────────────────────────────────────
  static Future<void> showChat({
    required String chatId,
    required String title,
    required String body,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'chat_channel',
      'Chat messages',
      importance: Importance.max,
      priority: Priority.high,
      autoCancel: true,
    );
    await _fln.show(
      _notifId(chatId),
      title,
      body,
      const NotificationDetails(android: androidDetails),
      payload: 'chat:$chatId',
    );
  }

  static Future<void> cancelChat(String chatId) async {
    await _fln.cancel(_notifId(chatId));
  }

  // ── Job Post ──────────────────────────────────────────────
  static Future<void> showJobPost({
    required String postId,
    required String title,
    required String body,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'job_posts_channel',
      'Αγγελίες εργασίας',
      channelDescription: 'Ειδοποιήσεις για νέες αγγελίες εργασίας',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      autoCancel: true,
    );
    await _fln.show(
      _notifId('job_$postId'),
      title,
      body,
      const NotificationDetails(android: androidDetails),
      payload: 'job_post:$postId',
    );
  }
}
