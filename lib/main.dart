import 'dart:ui';
import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:ergasiagr/firebase_options.dart';
import 'package:ergasiagr/services/consent/consent_service.dart';
import 'package:ergasiagr/services/locale/locale_controller.dart';
import 'package:ergasiagr/services/presence/presence_service.dart';
import 'package:ergasiagr/services/push_service.dart';
import 'package:ergasiagr/services/notification_services.dart';
import 'package:ergasiagr/app/app.dart';

late final PresenceService presence;

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage m) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (!kIsWeb && kReleaseMode) {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: const AndroidPlayIntegrityProvider(),
      providerApple: const AppleAppAttestProvider(),
    );
  }

  await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(false);
  if (!kIsWeb) {
    await FirebaseCrashlytics.instance
        .setCrashlyticsCollectionEnabled(false);
  }
  await FirebasePerformance.instance.setPerformanceCollectionEnabled(false);
  await ConsentService.instance.apply();

  if (!kIsWeb) {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    FlutterError.onError =
        (d) => FirebaseCrashlytics.instance.recordFlutterFatalError(d);
    PlatformDispatcher.instance.onError = (e, s) {
      FirebaseCrashlytics.instance.recordError(e, s, fatal: true);
      return true;
    };
    await NotificationService.init();
    await PushService.init();
  }

  presence = PresenceService();
  final localeController = LocaleController();
  await localeController.load();

  runApp(
    ChangeNotifierProvider.value(
      value: localeController,
      child: const MyApp(),
    ),
  );
}
