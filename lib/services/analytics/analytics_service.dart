import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AnalyticsService {
  AnalyticsService._();
  static final AnalyticsService instance = AnalyticsService._();

  final FirebaseAnalytics _a = FirebaseAnalytics.instance;

  Future<void> setUser() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await _a.setUserId(id: uid);
    }
  }

  Future<void> mapOpened() => _a.logEvent(name: 'map_opened');

  Future<void> profileCompleted() => _a.logEvent(name: 'profile_completed');

  Future<void> chatOpened({required String chatId}) =>
      _a.logEvent(name: 'chat_opened', parameters: {'chat_id': chatId});

  Future<void> messageSent({required String chatId}) =>
      _a.logEvent(name: 'message_sent', parameters: {'chat_id': chatId});

  Future<void> userBlocked() => _a.logEvent(name: 'user_blocked');

  Future<void> userReported({String? reason}) =>
      _a.logEvent(name: 'user_reported', parameters: {'reason': ?reason});
}
