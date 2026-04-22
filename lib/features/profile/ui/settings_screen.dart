import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mixalis_app/features/profile/ui/terms_of_service_screen.dart';
import 'package:mixalis_app/l10n/app_localizations.dart';
import 'package:mixalis_app/services/locale/locale_controller.dart';
import 'package:mixalis_app/features/auth/data/auth_repo.dart';
import 'package:mixalis_app/features/profile/ui/privacy_policy_screen.dart';
import 'package:mixalis_app/features/profile/ui/support_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _deleteAccountFlow(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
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

    try {
      final uid = user.uid;
      final db = FirebaseFirestore.instance;

      // Helper: διαγράφει όλα τα docs ενός query σε batches
      Future<void> deleteQuery(Query query) async {
        while (true) {
          final snap = await query.limit(400).get();
          if (snap.docs.isEmpty) break;
          final batch = db.batch();
          for (final d in snap.docs) {
            batch.delete(d.reference);
          }
          await batch.commit();
        }
      }

      // 1) Διαγραφή αγγελιών (job_posts)
      await deleteQuery(
        db.collection('job_posts').where('createdBy', isEqualTo: uid),
      );

      // 2) Διαγραφή chats & messages
      final chats = await db
          .collection('chats')
          .where('members', arrayContains: uid)
          .get();

      for (final chatDoc in chats.docs) {
        await deleteQuery(chatDoc.reference.collection('messages'));
        await chatDoc.reference.delete();
      }

      // 3) Διαγραφή inbox subcollection
      await deleteQuery(
        db.collection('users').doc(uid).collection('inbox'),
      );

      // 4) Διαγραφή ratings που έδωσε ο χρήστης
      await deleteQuery(
        db.collection('ratings').where('fromUid', isEqualTo: uid),
      );

      // 5) Διαγραφή user document
      await db.collection('users').doc(uid).delete();

      // 6) Διαγραφή Firebase Auth account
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