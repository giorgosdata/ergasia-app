import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:ergasiagr/app/theme.dart';
import 'package:ergasiagr/services/local/local_auth_service.dart';
import 'package:ergasiagr/features/profile/ui/terms_of_service_screen.dart';
import 'package:ergasiagr/l10n/app_localizations.dart';
import 'package:ergasiagr/services/locale/locale_controller.dart';
import 'package:ergasiagr/features/auth/data/auth_repo.dart';
import 'package:ergasiagr/features/profile/ui/privacy_policy_screen.dart';
import 'package:ergasiagr/features/profile/ui/support_screen.dart';
import 'package:ergasiagr/services/consent/consent_service.dart';
import 'package:ergasiagr/services/gdpr/data_export_service.dart';
import 'package:ergasiagr/features/profile/ui/edit_profile_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifPush = true;
  bool _notifEmail = false;
  bool _notifNearby = true;
  String _currentRole = '';

  @override
  void initState() {
    super.initState();
    _loadNotifPrefs();
  }

  Future<void> _loadNotifPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _notifPush = prefs.getBool('notif_push') ?? true;
      _notifEmail = prefs.getBool('notif_email') ?? false;
      _notifNearby = prefs.getBool('notif_nearby') ?? true;
      _currentRole = prefs.getString('worknow_role') ?? '';
    });
  }

  String get _roleLabel {
    switch (_currentRole) {
      case 'worker':
        return 'Εργαζόμενος';
      case 'employer':
        return 'Εργοδότης';
      default:
        return 'Δεν έχει οριστεί';
    }
  }

  Future<void> _saveNotifPref(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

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
    final user = LocalAuthService.instance.currentUser;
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
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.error}: $e')),
      );
      return;
    }

    try {
      await LocalAuthService.instance.delete();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.accountDeleted)),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.error}: $e')),
      );
    }
  }

  Future<void> _showChangePasswordDialog(BuildContext context) async {
    final email = FirebaseAuth.instance.currentUser?.email ?? '';
    final emailCtrl = TextEditingController(text: email);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Αλλαγή Κωδικού',
          style: GoogleFonts.sora(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Θα στείλουμε email επαναφοράς στη διεύθυνση:',
              style: GoogleFonts.dmSans(
                fontSize: 13,
                color: AppColors.sub,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Ακύρωση',
              style: GoogleFonts.dmSans(color: AppColors.sub),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              final targetEmail = emailCtrl.text.trim();
              Navigator.pop(ctx);
              try {
                await FirebaseAuth.instance
                    .sendPasswordResetEmail(email: targetEmail);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Στάλθηκε email επαναφοράς ✓'),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Σφάλμα: $e')),
                  );
                }
              }
            },
            child: Text(
              'Αποστολή email επαναφοράς',
              style: GoogleFonts.dmSans(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );

    emailCtrl.dispose();
  }

  Future<void> _showLanguageBottomSheet(BuildContext context) async {
    final localeController = context.read<LocaleController>();
    final current = localeController.locale?.languageCode ?? '';

    const languages = [
      ('el', 'Ελληνικά'),
      ('en', 'English'),
      ('de', 'Deutsch'),
      ('es', 'Español'),
      ('fr', 'Français'),
      ('it', 'Italiano'),
      ('pt', 'Português'),
      ('ro', 'Română'),
      ('ru', 'Русский'),
      ('sq', 'Shqip'),
      ('tr', 'Türkçe'),
    ];

    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text(
                'Επιλογή Γλώσσας',
                style: GoogleFonts.sora(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: languages.map((lang) {
                  final code = lang.$1;
                  final name = lang.$2;
                  final isSelected = current == code;
                  return ListTile(
                    title: Text(
                      name,
                      style: GoogleFonts.dmSans(
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w400,
                        color: isSelected ? AppColors.primary : AppColors.text,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check, color: AppColors.primary)
                        : null,
                    onTap: () {
                      localeController.setLocale(Locale(code));
                      Navigator.pop(ctx);
                    },
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showChangeRoleDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Αλλαγή Ρόλου',
          style: GoogleFonts.sora(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Επίλεξε πώς θέλεις να χρησιμοποιείς το ergasia.gr:',
              style: GoogleFonts.dmSans(
                fontSize: 13,
                color: AppColors.sub,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _RoleCard(
                    icon: Icons.search_rounded,
                    label: 'Ψάχνω\nδουλειά',
                    color: AppColors.primary,
                    isSelected: _currentRole == 'worker',
                    onTap: () async {
                      Navigator.pop(ctx);
                      await _applyRole(context, 'worker');
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _RoleCard(
                    icon: Icons.business_center_rounded,
                    label: 'Ψάχνω\nπροσωπικό',
                    color: AppColors.employerPrimary,
                    isSelected: _currentRole == 'employer',
                    onTap: () async {
                      Navigator.pop(ctx);
                      await _applyRole(context, 'employer');
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _applyRole(BuildContext context, String role) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({'role': role});

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('worknow_role', role);

      if (!mounted) return;
      setState(() => _currentRole = role);

      final label = role == 'worker' ? 'Εργαζόμενος' : 'Εργοδότης';
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ρόλος αλλάχθηκε σε: $label'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Σφάλμα: $e')),
        );
      }
    }
  }

  Widget _sectionHeader(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: GoogleFonts.sora(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.sub,
          letterSpacing: 0.6,
        ),
      ),
    );
  }

  Widget _card({required List<Widget> children}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required String label,
    Color iconColor = AppColors.sub,
    VoidCallback? onTap,
    Widget? trailing,
    String? subtitle,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor, size: 22),
      title: Text(
        label,
        style: GoogleFonts.dmSans(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.text,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.sub),
            )
          : null,
      trailing: trailing ??
          const Icon(Icons.chevron_right, color: AppColors.sub, size: 20),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  Widget _divider() {
    return const Divider(
      height: 1,
      indent: 56,
      endIndent: 0,
      color: AppColors.border,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeController = context.watch<LocaleController>();
    final current = localeController.locale?.languageCode ?? 'el';

    const languageNames = {
      'el': 'Ελληνικά',
      'en': 'English',
      'de': 'Deutsch',
      'es': 'Español',
      'fr': 'Français',
      'it': 'Italiano',
      'pt': 'Português',
      'ro': 'Română',
      'ru': 'Русский',
      'sq': 'Shqip',
      'tr': 'Türkçe',
    };

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(
          l10n.settings,
          style: GoogleFonts.sora(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: AppColors.text,
          ),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ─── ΛΟΓΑΡΙΑΣΜΟΣ ───────────────────────────────────────────
          _sectionHeader('ΛΟΓΑΡΙΑΣΜΟΣ'),
          _card(
            children: [
              _tile(
                icon: Icons.person_outline,
                label: 'Επεξεργασία Προφίλ',
                iconColor: AppColors.primary,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EditProfileScreen(userData: {}),
                    ),
                  );
                },
              ),
              _divider(),
              _tile(
                icon: Icons.lock_outline,
                label: 'Αλλαγή Κωδικού',
                iconColor: AppColors.primary,
                onTap: () => _showChangePasswordDialog(context),
              ),
              _divider(),
              _tile(
                icon: Icons.language,
                label: 'Γλώσσα',
                iconColor: AppColors.primary,
                subtitle: languageNames[current] ?? 'Ελληνικά',
                onTap: () => _showLanguageBottomSheet(context),
              ),
              _divider(),
              _tile(
                icon: Icons.swap_horiz_outlined,
                label: 'Ρόλος',
                subtitle: _roleLabel,
                iconColor: AppColors.primary,
                onTap: () => _showChangeRoleDialog(context),
              ),
            ],
          ),

          // ─── ΕΙΔΟΠΟΙΗΣΕΙΣ ──────────────────────────────────────────
          _sectionHeader('ΕΙΔΟΠΟΙΗΣΕΙΣ'),
          _card(
            children: [
              SwitchListTile(
                secondary: const Icon(
                  Icons.notifications_outlined,
                  color: AppColors.sub,
                  size: 22,
                ),
                title: Text(
                  'Push Notifications',
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.text,
                  ),
                ),
                value: _notifPush,
                activeColor: AppColors.primary,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                onChanged: (v) {
                  setState(() => _notifPush = v);
                  _saveNotifPref('notif_push', v);
                },
              ),
              _divider(),
              SwitchListTile(
                secondary: const Icon(
                  Icons.email_outlined,
                  color: AppColors.sub,
                  size: 22,
                ),
                title: Text(
                  'Email Ειδοποιήσεις',
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.text,
                  ),
                ),
                value: _notifEmail,
                activeColor: AppColors.primary,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                onChanged: (v) {
                  setState(() => _notifEmail = v);
                  _saveNotifPref('notif_email', v);
                },
              ),
              _divider(),
              SwitchListTile(
                secondary: const Icon(
                  Icons.near_me_outlined,
                  color: AppColors.sub,
                  size: 22,
                ),
                title: Text(
                  'Νέες Αγγελίες κοντά',
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.text,
                  ),
                ),
                value: _notifNearby,
                activeColor: AppColors.primary,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                onChanged: (v) {
                  setState(() => _notifNearby = v);
                  _saveNotifPref('notif_nearby', v);
                },
              ),
            ],
          ),

          // ─── ΑΛΛΑ ──────────────────────────────────────────────────
          _sectionHeader('ΑΛΛΑ'),
          _card(
            children: [
              _tile(
                icon: Icons.privacy_tip_outlined,
                label: 'Απόρρητο & Όροι Χρήσης',
                iconColor: AppColors.sub,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PrivacyPolicyScreen(),
                    ),
                  );
                },
              ),
              _divider(),
              _tile(
                icon: Icons.star_outline,
                label: 'Αξιολογήστε το App',
                iconColor: AppColors.sub,
                onTap: () async {
                  final uri =
                      Uri.parse('market://details?id=com.ergasia.ergasiagr');
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri);
                  }
                },
              ),
              _divider(),
              _tile(
                icon: Icons.info_outline,
                label: 'Έκδοση 1.0.0',
                iconColor: AppColors.sub,
                trailing: const SizedBox.shrink(),
                onTap: null,
              ),
              _divider(),
              const _AnalyticsConsentTile(),
              _divider(),
              _tile(
                icon: Icons.download_outlined,
                label: 'Κατέβασε τα δεδομένα μου',
                subtitle: 'Εξαγωγή σε αρχείο JSON (GDPR Άρθρο 20)',
                iconColor: AppColors.sub,
                onTap: () => _exportDataFlow(context),
              ),
              _divider(),
              ListTile(
                leading: const Icon(
                  Icons.delete_forever,
                  color: AppColors.red,
                  size: 22,
                ),
                title: Text(
                  l10n.deleteAccount,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.red,
                  ),
                ),
                subtitle: Text(
                  l10n.deleteAccountSubtitle,
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: AppColors.sub,
                  ),
                ),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: AppColors.red,
                  size: 20,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                onTap: () => _deleteAccountFlow(context),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // ─── ΑΠΟΣΥΝΔΕΣΗ button ──────────────────────────────────────
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.logout, size: 20),
              label: Text(
                l10n.logout,
                style: GoogleFonts.sora(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              onPressed: () async {
                await AuthRepo().signOut();
                if (!mounted) return;
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/',
                  (r) => false,
                );
              },
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

// ─── Role card widget ─────────────────────────────────────────────────────────

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool isSelected;

  const _RoleCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.12) : color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? color : color.withValues(alpha: 0.25),
            width: isSelected ? 2 : 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.sora(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Ενεργός',
                  style: GoogleFonts.dmSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Analytics consent tile (kept as-is) ─────────────────────────────────────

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
      secondary: const Icon(Icons.analytics_outlined, color: AppColors.sub),
      title: Text(
        isEl ? 'Στατιστικά & Σφάλματα' : 'Analytics & Crash Reports',
        style: GoogleFonts.dmSans(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.text,
        ),
      ),
      subtitle: Text(
        isEl
            ? 'Ανώνυμα δεδομένα για βελτίωση της εφαρμογής'
            : 'Anonymous data to help improve the app',
        style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.sub),
      ),
      value: _value,
      activeColor: AppColors.primary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      onChanged: (v) async {
        setState(() => _value = v);
        await ConsentService.instance.setOptIn(v);
      },
    );
  }
}
