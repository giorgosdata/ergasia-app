import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:ergasiagr/app/theme.dart';
import 'package:ergasiagr/app/router.dart';
import 'package:ergasiagr/core/widgets/analytics_consent_gate.dart';
import 'package:ergasiagr/l10n/app_localizations.dart';
import 'package:ergasiagr/services/locale/locale_controller.dart';
import 'package:ergasiagr/features/onboarding/role_selection_screen.dart';
import 'package:ergasiagr/features/auth/ui/login_screen.dart';
import 'package:ergasiagr/features/auth/ui/register_screen.dart';
import 'package:ergasiagr/core/widgets/app_scaffold.dart';

class _SmoothScrollBehavior extends ScrollBehavior {
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleController>().locale;

    return MaterialApp(
      title: 'ergasia.gr',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      scrollBehavior: _SmoothScrollBehavior(),
      home: const AnalyticsConsentGate(child: AppRouter()),

      // Named routes for onboarding flow
      routes: {
        '/role-select': (_) => const RoleSelectionScreen(),
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/home': (_) => const AppScaffold(),
      },

      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(textScaler: const TextScaler.linear(1.0)),
          child: child ?? const SizedBox.shrink(),
        );
      },

      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
