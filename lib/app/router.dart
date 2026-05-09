import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/widgets/app_scaffold.dart';
import '../features/auth/ui/login_screen.dart';
import '../features/auth/ui/complete_profile_screen.dart';
import '../features/profile/ui/avatar_picker_screen.dart';
import '../services/analytics/analytics_service.dart';

class AppRouter extends StatelessWidget {
  const AppRouter({super.key});

  static bool _profileComplete(Map<String, dynamic> u) {
    String s(dynamic v) => (v ?? '').toString().trim();
    final jobOk = s(u['job']).isNotEmpty;
    return jobOk;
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

        // Guest (anonymous) — skip profile completion
        if (user.isAnonymous) return const AppScaffold(isGuest: true);

        // ignore: unawaited_futures
        AnalyticsService.instance.setUser();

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

            // Don't kick the user back to onboarding on a transient
            // Firestore error (offline, permission-denied during token
            // refresh). Show a retry screen and stay logged in.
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
                            'Connection problem',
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

            final String avatarStr =
                ((data['avatar'] ?? '') as Object).toString().trim();
            if (avatarStr.isEmpty) {
              return const AvatarPickerScreen(mandatory: true);
            }

            // Email verification is now handled at registration via the
            // custom OTP flow (VerifyEmailOTPScreen), so we no longer
            // wrap the home with a persistent banner. The legacy
            // _EmailVerifyWrapper class below is kept for now but unused.
            return const _EulaGate();
          },
        );
      },
    );
  }
}

class _EulaGate extends StatefulWidget {
  const _EulaGate();

  @override
  State<_EulaGate> createState() => _EulaGateState();
}

class _EulaGateState extends State<_EulaGate> {
  bool _checked = false;
  bool _accepted = false;

  @override
  void initState() {
    super.initState();
    _checkEula();
  }

  Future<void> _checkEula() async {
    final prefs = await SharedPreferences.getInstance();
    final accepted = prefs.getBool('eula_accepted') ?? false;
    if (mounted) {
      setState(() {
        _accepted = accepted;
        _checked = true;
      });
    }
  }

  Future<void> _accept() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('eula_accepted', true);
    if (mounted) setState(() => _accepted = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_checked) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_accepted) return const AppScaffold();

    final locale = Localizations.localeOf(context).languageCode;
    final isEl = locale == 'el';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEl ? 'Όροι Χρήσης & Κανόνες Κοινότητας' : 'Terms of Service & Community Guidelines',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isEl
                            ? 'Καλώς ήρθες στο RePose!\n\n'
                              'Για να χρησιμοποιήσεις την εφαρμογή πρέπει να αποδεχτείς τους παρακάτω όρους:\n\n'
                              '1. Σεβασμός στους άλλους χρήστες — απαγορεύεται η παρενόχληση, η βία και το hate speech.\n\n'
                              '2. Χρησιμοποίησε το κουμπί "⚑ Αναφορά" για να αναφέρεις ακατάλληλο περιεχόμενο.\n\n'
                              '3. Χρησιμοποίησε το κουμπί "Αποκλεισμός" για να αποκλείσεις χρήστες που σε ενοχλούν. Μόλις αποκλείσεις κάποιον, το περιεχόμενό του αφαιρείται αμέσως από τη ροή σου.\n\n'
                              '4. Δεν επιτρέπεται η δημοσίευση προσωπικών δεδομένων τρίτων.\n\n'
                              '5. Η εφαρμογή διατηρεί το δικαίωμα να αφαιρέσει λογαριασμούς που παραβιάζουν τους όρους.\n\n'
                              'Για πλήρεις Όρους Χρήσης και Πολιτική Απορρήτου, δες τις Ρυθμίσεις → Υποστήριξη.'
                            : 'Welcome to RePose!\n\n'
                              'To use this app you must accept the following terms:\n\n'
                              '1. Respect other users — harassment, violence and hate speech are prohibited.\n\n'
                              '2. Use the "⚑ Report" button to flag inappropriate content.\n\n'
                              '3. Use the "Block" button to block users who bother you. Once you block someone, their content is instantly removed from your feed.\n\n'
                              '4. Do not post personal data of third parties.\n\n'
                              '5. The app reserves the right to remove accounts that violate these terms.\n\n'
                              'For full Terms of Service and Privacy Policy, see Settings → Support.',
                        style: const TextStyle(fontSize: 14, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _accept,
                  child: Text(isEl ? 'Αποδέχομαι & Συνεχίζω' : 'I Accept & Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Soft email-verification banner. Shown above the main UI for email/password
// users whose email isn't verified yet. Does NOT block usage — user can dismiss
// it (persists for 24h) so it doesn't keep slapping them on every restart.
// Auto-reloads on app resume so verifying via email link makes the banner
// disappear without manual refresh.
class _EmailVerifyWrapper extends StatefulWidget {
  final Widget child;
  const _EmailVerifyWrapper({required this.child});

  @override
  State<_EmailVerifyWrapper> createState() => _EmailVerifyWrapperState();
}

class _EmailVerifyWrapperState extends State<_EmailVerifyWrapper>
    with WidgetsBindingObserver {
  static const _dismissPrefix = 'email_verify_dismissed_at_';
  static const Duration _dismissTtl = Duration(hours: 24);

  bool _dismissed = false;
  bool _sending = false;
  bool _checkedDismiss = false;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;
  String get _dismissKey => '$_dismissPrefix${_uid ?? ''}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadDismissState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refresh();
    }
  }

  Future<void> _loadDismissState() async {
    final uid = _uid;
    if (uid == null) {
      if (mounted) setState(() => _checkedDismiss = true);
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final ts = prefs.getInt(_dismissKey);
    final stillDismissed = ts != null &&
        DateTime.now().millisecondsSinceEpoch - ts < _dismissTtl.inMilliseconds;
    if (mounted) {
      setState(() {
        _dismissed = stillDismissed;
        _checkedDismiss = true;
      });
    }
  }

  Future<void> _persistDismiss() async {
    final uid = _uid;
    if (uid == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_dismissKey, DateTime.now().millisecondsSinceEpoch);
  }

  Future<void> _resend() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final isEl = Localizations.localeOf(context).languageCode == 'el';
    setState(() => _sending = true);

    String? errorMsg;
    try {
      await user.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'too-many-requests') {
        errorMsg = isEl
            ? 'Έχεις ζητήσει πολλά email πρόσφατα. Δοκίμασε ξανά σε λίγα λεπτά.'
            : 'Too many requests recently. Try again in a few minutes.';
      } else {
        errorMsg = e.message ?? e.code;
      }
    } catch (e) {
      errorMsg = e.toString();
    } finally {
      if (mounted) setState(() => _sending = false);
    }

    if (!mounted) return;

    final email = user.email ?? '';
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          errorMsg == null
              ? (isEl ? 'Email στάλθηκε' : 'Email sent')
              : (isEl ? 'Σφάλμα αποστολής' : 'Send failed'),
        ),
        content: Text(
          errorMsg ??
              (isEl
                  ? 'Στείλαμε email επιβεβαίωσης στο:\n\n$email\n\n'
                      '1. Άνοιξε το email σου (έλεγξε και τον φάκελο spam).\n'
                      '2. Πάτα τον σύνδεσμο επιβεβαίωσης.\n'
                      '3. Γύρισε εδώ — το banner θα φύγει αυτόματα.'
                  : 'We sent a verification email to:\n\n$email\n\n'
                      '1. Open your inbox (check the spam folder too).\n'
                      '2. Tap the verification link.\n'
                      '3. Come back here — the banner will disappear automatically.'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isEl ? 'Εντάξει' : 'OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _refresh() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await user.reload();
    } catch (_) {
      // network blip — ignore, user can press refresh again
    }
    if (mounted) setState(() {});
  }

  Future<void> _dismiss() async {
    await _persistDismiss();
    if (mounted) setState(() => _dismissed = true);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final hasPasswordProvider = user?.providerData.any(
          (p) => p.providerId == 'password',
        ) ??
        false;
    final needsVerify =
        user != null && hasPasswordProvider && !user.emailVerified;

    if (!needsVerify || _dismissed || !_checkedDismiss) return widget.child;

    final isEl = Localizations.localeOf(context).languageCode == 'el';

    return Column(
      children: [
        Material(
          color: const Color(0xFFFFF7E0),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              child: Row(
                children: [
                  const Icon(Icons.mark_email_unread_outlined, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isEl
                          ? 'Επιβεβαίωσε το email σου για ασφάλεια.'
                          : 'Please verify your email for security.',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  TextButton(
                    onPressed: _sending ? null : _resend,
                    child: Text(isEl ? 'Αποστολή' : 'Resend'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh, size: 20),
                    tooltip: isEl ? 'Έλεγχος' : 'Check',
                    onPressed: _refresh,
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: _dismiss,
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(child: widget.child),
      ],
    );
  }
}
