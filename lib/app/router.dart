import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ergasiagr/core/widgets/app_scaffold.dart';
import 'package:ergasiagr/features/onboarding/splash_screen.dart';
import 'package:ergasiagr/features/auth/ui/complete_profile_screen.dart';

class AppRouter extends StatelessWidget {
  const AppRouter({super.key});

  static bool _profileComplete(Map<String, dynamic> data) {
    final job = (data['job'] ?? '').toString().trim();
    return job.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        // While checking auth state
        if (snap.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }

        // Not logged in → show splash (which redirects to role-select or login)
        final user = snap.data;
        if (user == null) {
          return const SplashScreen();
        }

        // Logged in → check profile completion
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

            if (profileSnap.hasError) {
              return Scaffold(
                body: SafeArea(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.cloud_off, size: 56),
                          const SizedBox(height: 12),
                          const Text(
                            'Πρόβλημα σύνδεσης',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${profileSnap.error}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }

            final data = profileSnap.data?.data() ?? {};
            if (!_profileComplete(data)) {
              return const CompleteProfileScreen();
            }

            return const AppScaffold();
          },
        );
      },
    );
  }
}
