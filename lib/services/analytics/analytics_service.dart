import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../consent/consent_service.dart';

/// Thin wrapper around FirebaseAnalytics that gates EVERY call behind
/// the user's consent decision. If the user has not opted in (default
/// state, or after they tapped Decline / toggled off in Settings) all
/// methods become no-ops — no events sent, no user ID set.
///
/// This is required for GDPR: even when
/// [FirebaseAnalytics.setAnalyticsCollectionEnabled] is false, calling
/// SDK methods like setUserId can still queue data for the next time
/// collection is enabled. By short-circuiting at the call site we
/// guarantee nothing leaves the device.
class AnalyticsService {
  AnalyticsService._();
  static final AnalyticsService instance = AnalyticsService._();

  final FirebaseAnalytics _a = FirebaseAnalytics.instance;

  bool get _enabled => ConsentService.instance.optedIn;

  Future<void> setUser() async {
    if (!_enabled) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await _a.setUserId(id: uid);
    }
  }

  Future<void> mapOpened() async {
    if (!_enabled) return;
    await _a.logEvent(name: 'map_opened');
  }

  Future<void> profileCompleted() async {
    if (!_enabled) return;
    await _a.logEvent(name: 'profile_completed');
  }

  Future<void> chatOpened({required String chatId}) async {
    if (!_enabled) return;
    await _a.logEvent(name: 'chat_opened', parameters: {'chat_id': chatId});
  }

  Future<void> messageSent({required String chatId}) async {
    if (!_enabled) return;
    await _a.logEvent(name: 'message_sent', parameters: {'chat_id': chatId});
  }

  Future<void> userBlocked() async {
    if (!_enabled) return;
    await _a.logEvent(name: 'user_blocked');
  }

  Future<void> userReported({String? reason}) async {
    if (!_enabled) return;
    await _a.logEvent(name: 'user_reported', parameters: {'reason': ?reason});
  }
}
