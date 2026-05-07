import 'package:flutter/material.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:provider/provider.dart';

import 'package:mixalis_app/app/theme.dart';
import 'package:mixalis_app/app/router.dart';
import 'package:mixalis_app/core/widgets/analytics_consent_gate.dart';
import 'package:mixalis_app/l10n/app_localizations.dart';
import 'package:mixalis_app/services/locale/locale_controller.dart';

class _SmoothScrollBehavior extends ScrollBehavior {
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static final FirebaseAnalytics analytics = FirebaseAnalytics.instance;

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleController>().locale;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      scrollBehavior: _SmoothScrollBehavior(),
      home: const AnalyticsConsentGate(child: AppRouter()),
      navigatorObservers: [FirebaseAnalyticsObserver(analytics: analytics)],

      // Freeze the system text scale so device font-size settings can't break
      // the layout. Every screen renders at scale 1.0 regardless of OS setting.
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(textScaler: const TextScaler.linear(1.0)),
          child: child ?? const SizedBox.shrink(),
        );
      },

      // ✅ Language (from controller)
      locale: locale,

      // ✅ LOCALIZATIONS (from your generated file)
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}