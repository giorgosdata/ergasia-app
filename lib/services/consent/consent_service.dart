import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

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

  Future<void> apply() async {
    await load();
    await _applyToFirebase(_optedIn);
  }

  Future<void> setOptIn(bool optedIn) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDecidedKey, true);
    await prefs.setBool(_kOptedInKey, optedIn);
    _decided = true;
    _optedIn = optedIn;
    await _applyToFirebase(optedIn);
  }

  Future<void> _applyToFirebase(bool enabled) async {
    await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(enabled);
    if (!kIsWeb) {
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(enabled);
      await FirebasePerformance.instance.setPerformanceCollectionEnabled(enabled);
    }
  }
}
