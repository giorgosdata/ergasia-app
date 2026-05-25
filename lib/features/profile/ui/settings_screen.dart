import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:mixalis_app/features/profile/ui/terms_of_service_screen.dart';
import 'package:mixalis_app/l10n/app_localizations.dart';
import 'package:mixalis_app/services/locale/locale_controller.dart';
import 'package:mixalis_app/features/auth/data/auth_repo.dart';
import 'package:mixalis_app/features/profile/ui/privacy_policy_screen.dart';
import 'package:mixalis_app/features/profile/ui/support_screen.dart';
import 'package:mixalis_app/services/consent/consent_service.dart';
import 'package:mixalis_app/services/gdpr/data_export_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<String?> _askPassword(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final isEl = Localizations.localeOf(context).languageCode == 'el';
    final ctrl = TextEditingController();
    try {
      return await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: Text(isEl ? 'Επιβεβαίωση κωδικού' : 'Confirm password'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isEl
                    ? 'Για ασφάλεια, βάλε ξανά τον κωδικό σου πριν διαγραφεί ο λογαριασμός.'
                    : 'For security, re-enter your password before deleting the account.',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                obscureText: true,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: isEl ? 'Κωδικός' : 'Password',
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, ctrl.text),
              child: Text(l10n.ok),
            ),
          ],
        ),
      );
    } finally {
      ctrl.dispose();
    }
  }

  Future<void> _exportDataFlow(BuildContext context) async {
    final isEl = Localizations.localeOf(context).languageCode == 'el';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await DataExportService.instance.exportAndShare();
      if (!context.mounted) return;
      Navigator.pop(context); // close progress
    } catch (e) {
      if (!context.mounted) return;
      Navigator.pop(context); // close progress
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEl
                ? 'Δεν ήταν δυνατή η εξαγωγή: $e'
                : 'Export failed: $e',
          ),
        ),
      );
      return;
    }

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isEl
              ? 'Τα δεδομένα σου είναι έτοιμα — αποθήκευσέ τα ή στείλ\' τα στον εαυτό σου.'
              : 'Your data is ready — save it or send it to yourself.',
        ),
      ),
    );
  }

  Future<void> _deleteAccountFlow(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final isEl = Localizations.localeOf(context).languageCode == 'el';
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.deleteAccount),
        content: Text(l10n.deleteAccountConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (ok != true) return;

    // Reauthenticate FIRST. If this fails or is canceled, abort with no
    // Firestore writes — otherwise we'd half-delete the user data and then
    // fail at user.delete() with requires-recent-login, leaving an orphan
    // Auth account that blocks future re-registration with the same email.
    final repo = AuthRepo();
    final providerId = repo.primaryProviderId();
    try {
      if (providerId == 'password') {
        if (!context.mounted) return;
        final pwd = await _askPassword(context);
        if (pwd == null || pwd.isEmpty) return;
        await repo.reauthenticateWithPassword(pwd);
      } else if (providerId == 'google.com') {
        final didReauth = await repo.reauthenticateWithGoogle();
        if (!didReauth) return; // user canceled the Google sheet
      } else if (providerId == 'apple.com') {
        await repo.reauthenticateWithApple();
      } else {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEl
                  ? 'Δεν υποστηρίζεται διαγραφή για αυτόν τον τύπο λογαριασμού. Επικοινώνησε με υποστήριξη.'
                  : 'Account type not supported for deletion. Contact support.',
            ),
          ),
        );
        return;
      }
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;
      final msg = e.code == 'wrong-password'
          ? (isEl ? 'Λάθος κωδικός.' : 'Wrong password.')
          : (e.message ?? e.code);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.error}: $msg')),
      );
      return;
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.error}: $e')),
      );
      return;
    }

    try {
      // Auth-delete only. The onUserDeleted Cloud Function (functions/index.js)
      // takes care of cleaning up job_posts, chats, messages, inbox, blocked,
      // ratings and the user document. Doing it in this order means even if
      // the function is delayed/retried, the Auth account is gone first — no
      // zombie Auth accounts blocking future re-registration.
      await user.delete();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.accountDeleted)),
        );
        Navigator.pop(context);
      }
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;

      if (e.code == 'requires-recent-login') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.deleteNeedsRecentLogin)),
        );
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SupportScreen()),
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.error}: ${e.message ?? e.code}')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.error}: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeController = context.watch<LocaleController>();
    final authRepo = AuthRepo();

    final current = localeController.locale?.languageCode ?? 'system';

    const languageNames = {
      'system': 'System',
      'ar': 'العربية',
      'bg': 'Български',
      'de': 'Deutsch',
      'el': 'Ελληνικά',
      'en': 'English',
      'es': 'Español',
      'fr': 'Français',
      'it': 'Italiano',
      'pt': 'Português',
      'ro': 'Română',
      'ru': 'Русский',
      'sq': 'Shqip',
      'sy': 'عربي سوري',
      'tr': 'Türkçe',
      'fa': 'فارسی',
      'ur': 'اردو',
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ✅ Language
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(l10n.language),
            subtitle: Text(languageNames[current] ?? 'System'),
            trailing: DropdownButton<String>(
              value: current,
              items: languageNames.entries
                  .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                  .toList(),
              onChanged: (v) {
                if (v == null) return;
                if (v == 'system') {
                  localeController.setLocale(null);
                } else {
                  localeController.setLocale(Locale(v));
                }
              },
            ),
          ),

          const Divider(),

          // ✅ Privacy Policy
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(l10n.privacyPolicy),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(l10n.termsOfService),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TermsOfServiceScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: Text(
              Localizations.localeOf(context).languageCode == 'el'
                  ? 'Κατέβασε τα δεδομένα μου'
                  : 'Download my data',
            ),
            subtitle: Text(
              Localizations.localeOf(context).languageCode == 'el'
                  ? 'Εξαγωγή σε αρχείο JSON (GDPR Άρθρο 20)'
                  : 'Export as JSON file (GDPR Article 20)',
            ),
            onTap: () => _exportDataFlow(context),
          ),
          const _AnalyticsConsentTile(),
          const Divider(),

          // ✅ Help / Support
          ListTile(
            leading: const Icon(Icons.support_agent),
            title: Text(l10n.helpSupport),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SupportScreen()),
              );
            },
          ),

          const Divider(),

          // ✅ Logout
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(l10n.logout),
            onTap: () async {
              await authRepo.signOut();
            },
          ),

          const Divider(),

          // ✅ Delete Account (danger)
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: Text(
              l10n.deleteAccount,
              style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w800),
            ),
            subtitle: Text(l10n.deleteAccountSubtitle),
            onTap: () => _deleteAccountFlow(context),
          ),
        ],
      ),
    );
  }
}

class _AnalyticsConsentTile extends StatefulWidget {
  const _AnalyticsConsentTile();

  @override
  State<_AnalyticsConsentTile> createState() => _AnalyticsConsentTileState();
}

class _AnalyticsConsentTileState extends State<_AnalyticsConsentTile> {
  bool _value = ConsentService.instance.optedIn;

  @override
  Widget build(BuildContext context) {
    final isEl = Localizations.localeOf(context).languageCode == 'el';
    return SwitchListTile(
      secondary: const Icon(Icons.analytics_outlined),
      title: Text(isEl ? 'Στατιστικά & Σφάλματα' : 'Analytics & Crash Reports'),
      subtitle: Text(
        isEl
            ? 'Ανώνυμα δεδομένα για βελτίωση της εφαρμογής'
            : 'Anonymous data to help improve the app',
        style: const TextStyle(fontSize: 12),
      ),
      value: _value,
      onChanged: (v) async {
        setState(() => _value = v);
        await ConsentService.instance.setOptIn(v);
      },
    );
  }
}