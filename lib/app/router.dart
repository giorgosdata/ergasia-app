import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/widgets/app_scaffold.dart';
import '../features/auth/ui/login_screen.dart';
import '../features/auth/ui/complete_profile_screen.dart';
import '../features/profile/ui/avatar_picker_screen.dart';
import '../services/analytics/analytics_service.dart';

class AppRouter extends StatelessWidget {
  const AppRouter({super.key});

  static bool _profileComplete(Map<String, dynamic> u) {
    String s(dynamic v) => (v ?? '').toString().trim();
    final ageOk = (u['age'] is int) || int.tryParse(s(u['age'])) != null;
    final countryOk = s(u['country']).isNotEmpty;
    final jobOk = s(u['job']).isNotEmpty;
    return ageOk && countryOk && jobOk;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snap.data;
        if (user == null) return const LoginScreen();

        // ignore: unawaited_futures
        AnalyticsService.instance.setUser();

        // ── Έλεγχος αν το προφίλ είναι πλήρες ──
        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .snapshots(),
          builder: (context, profileSnap) {
            if (profileSnap.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final data = profileSnap.data?.data() ?? {};
            if (!_profileComplete(data)) {
              return const CompleteProfileScreen();
            }

            final String s = ((data['avatar'] ?? '') as Object).toString().trim();
            if (s.isEmpty) {
              return const AvatarPickerScreen(mandatory: true);
            }

            return const AppScaffold();
          },
        );
      },
    );
  }
}
