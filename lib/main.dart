import 'dart:io';
import 'dart:ui';
import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:provider/provider.dart';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_performance/firebase_performance.dart';

import 'package:mixalis_app/services/consent/consent_service.dart';
import 'package:mixalis_app/services/notification_services.dart';
import 'firebase_options.dart';
import 'services/presence/presence_service.dart';
import 'services/locale/locale_controller.dart';
import 'app/app.dart';

late final PresenceService presence;

/// ✅ Background handler (ΠΡΕΠΕΙ να είναι top-level function)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage m) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ✅ init local notifications (safe to call multiple times)
  await NotificationService.init();

  final d = m.data;
  if (d['type'] == 'chat_message') {
    final chatId = d['chatId'] ?? '';
    final senderName = d['senderName'] ?? 'New message';
    final text = d['text'] ?? '';
    if (chatId.isNotEmpty) {
      await NotificationService.showChat(
        chatId: chatId,
        title: senderName,
        body: text,
      );
    }
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // App Check — debug provider on dev builds, hardware attestation on release.
  // Required: enable App Check in Firebase Console (Build → App Check) and
  // register the debug token printed in the console on first run.
  // Web: skipped — the web provider needs a reCAPTCHA v3 site key set up
  // separately, and we don't ship an enforced web client today.
  if (!kIsWeb) {
    await FirebaseAppCheck.instance.activate(
      androidProvider: kReleaseMode
          ? AndroidProvider.playIntegrity
          : AndroidProvider.debug,
      appleProvider: kReleaseMode
          ? AppleProvider.appAttest
          : AppleProvider.debug,
    );
  }

  // GDPR — disable analytics/crashlytics/performance by default. The
  // ConsentService.apply() call below re-enables them only if the user
  // has previously opted in. The first-launch banner (shown by AppRoot)
  // captures the decision for new users.
  await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(false);
  // Crashlytics has no web implementation — calling these on web throws.
  if (!kIsWeb) {
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(false);
  }
  await FirebasePerformance.instance.setPerformanceCollectionEnabled(false);
  await ConsentService.instance.apply();

  // FirebaseMessaging + flutter_local_notifications: mobile-only.
  // The web messaging flow requires VAPID + a service worker we don't ship.
  if (!kIsWeb) {
    // ✅ Ζήτα άδεια ειδοποιήσεων (Android 13+ / iOS)
    await FirebaseMessaging.instance.requestPermission();

    // ✅ Register background handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // ✅ Init local notifications
    await NotificationService.init();

    // ✅ Foreground messages (όταν είσαι μέσα στην εφαρμογή)
    FirebaseMessaging.onMessage.listen((m) {
      final d = m.data;
      if (d['type'] == 'chat_message') {
        final chatId = d['chatId'] ?? '';
        final senderName = d['senderName'] ?? 'New message';
        final text = d['text'] ?? '';
        if (chatId.isNotEmpty) {
          NotificationService.showChat(
            chatId: chatId,
            title: senderName,
            body: text,
          );
        }
      }
    });

    FlutterError.onError = (FlutterErrorDetails details) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  // ✅ Check for updates — Android, release builds only.
  //
  // We gate on kReleaseMode so dev / debug / sideloaded APKs (which Play
  // Store has no record of) don't trigger the native "Something went
  // wrong" modal. We also use the FLEXIBLE flow instead of IMMEDIATE: it
  // downloads in the background and surfaces a small banner at the end,
  // so a transient Play Store error never blocks the user with a popup
  // that we can't catch from Dart.
  // Short-circuit on web: dart:io's Platform throws UnsupportedError there.
  if (!kIsWeb && Platform.isAndroid && kReleaseMode) {
    try {
      final updateInfo = await InAppUpdate.checkForUpdate();
      if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
        await InAppUpdate.startFlexibleUpdate();
      }
    } catch (_) {}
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