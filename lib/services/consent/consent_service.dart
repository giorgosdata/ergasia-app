import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// GDPR analytics opt-in/out tracker.
///
/// Persists the decision in SharedPreferences (so we know on next launch
/// whether to show the banner) and mirrors it to Firestore on the user doc
/// for cross-device consistency. Also flips the actual collection switches
/// on Firebase Analytics / Crashlytics / Performance — so opting out on
/// device truly stops the SDKs from sending data.
class ConsentService {
  ConsentService._();
  static final ConsentService instance = ConsentService._();

  static const _kDecidedKey = 'gdpr_analytics_decided';
  static const _kOptedInKey = 'gdpr_analytics_opted_in';

  bool _loaded = false;
  bool _decided = false;
  bool _optedIn = false;

  bool get hasDecided => _decided;
  bool get optedIn => _optedIn;

  Future<void> load() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    _decided = prefs.getBool(_kDecidedKey) ?? false;
    _optedIn = prefs.getBool(_kOptedInKey) ?? false;
    _loaded = true;
  }

  /// Called on every app launch after [load] — applies whatever decision
  /// the user has previously made to the Firebase SDKs. If the user has
  /// not decided yet, analytics stay disabled.
  Future<void> apply() async {
    await load();
    final enable = _decided && _optedIn;
    await _setCollection(enable);
  }

  /// User accepted/declined in the consent banner.
  Future<void> setOptIn(bool optedIn) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDecidedKey, true);
    await prefs.setBool(_kOptedInKey, optedIn);
    _decided = true;
    _optedIn = optedIn;

    await _setCollection(optedIn);
    await _mirrorToFirestore(optedIn);
  }

  Future<void> _setCollection(bool enabled) async {
    try {
      await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(enabled);
    } catch (_) {}
    try {
      await FirebaseCrashlytics.instance
          .setCrashlyticsCollectionEnabled(enabled);
    } catch (_) {}
    try {
      await FirebasePerformance.instance
          .setPerformanceCollectionEnabled(enabled);
    } catch (_) {}

    // On opt-out: wipe any analytics state already cached on-device
    // (Firebase Analytics user ID, app instance ID seed, etc). Without
    // this, the SDK may keep its identifiers even though collection is
    // disabled — which is not what the user asked for.
    if (!enabled) {
      try {
        await FirebaseAnalytics.instance.resetAnalyticsData();
      } catch (_) {}
    }
  }

  Future<void> _mirrorToFirestore(bool optedIn) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'consent': {
          'analyticsOptIn': optedIn,
          'analyticsDecidedAt': FieldValue.serverTimestamp(),
        },
      }, SetOptions(merge: true));
    } catch (_) {}
  }
}
