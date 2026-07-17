import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final _plugin = FlutterLocalNotificationsPlugin();

const _chatChannel = AndroidNotificationChannel(
  'worknow_chat',
  'Chat',
  description: 'Μηνύματα chat',
  importance: Importance.high,
);

const _jobsChannel = AndroidNotificationChannel(
  'worknow_jobs',
  'Αγγελίες',
  description: 'Νέες αγγελίες εργασίας',
  importance: Importance.defaultImportance,
);

class NotificationService {
  static Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );

    final androidImpl = _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.createNotificationChannel(_chatChannel);
    await androidImpl?.createNotificationChannel(_jobsChannel);
  }

  // Chat notification — one per chatId (same id cancels previous)
  static Future<void> showChat({
    required String chatId,
    required String title,
    required String body,
  }) async {
    await _plugin.show(
      _chatId(chatId),
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _chatChannel.id,
          _chatChannel.name,
          channelDescription: _chatChannel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  static Future<void> cancelChat(String chatId) async {
    await _plugin.cancel(_chatId(chatId));
  }

  static Future<void> showJobPost({
    required String postId,
    required String title,
    required String body,
  }) async {
    await _plugin.show(
      _jobId(postId),
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _jobsChannel.id,
          _jobsChannel.name,
          channelDescription: _jobsChannel.description,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: false,
          presentSound: false,
        ),
      ),
    );
  }

  static int _chatId(String chatId) => chatId.hashCode & 0x7FFFFFFF;
  static int _jobId(String postId) => (postId.hashCode + 1000000) & 0x7FFFFFFF;
}
