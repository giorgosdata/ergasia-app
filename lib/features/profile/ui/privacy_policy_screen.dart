import 'package:flutter/material.dart';
import 'package:mixalis_app/l10n/app_localizations.dart';
import 'package:mixalis_app/services/iubenda/iubenda_config.dart';
import 'package:mixalis_app/core/widgets/iubenda_webview.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.privacyPolicy)),
      body: IubendaWebView(
        url: IubendaConfig.privacyPolicyUrl(localeCode: lang),
        configured: IubendaConfig.isConfigured,
      ),
    );
  }
}
