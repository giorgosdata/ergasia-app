import 'package:flutter/material.dart';
import 'package:mixalis_app/features/profile/ui/privacy_policy_screen.dart';
import 'package:mixalis_app/services/consent/consent_service.dart';

/// First-launch GDPR analytics consent banner.
///
/// Wrap your home widget with this. It defers to the child immediately and
/// shows a dismissible dialog after first frame if the user has not yet
/// made an analytics opt-in decision.
class AnalyticsConsentGate extends StatefulWidget {
  const AnalyticsConsentGate({super.key, required this.child});

  final Widget child;

  @override
  State<AnalyticsConsentGate> createState() => _AnalyticsConsentGateState();
}

class _AnalyticsConsentGateState extends State<AnalyticsConsentGate> {
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShow());
  }

  Future<void> _maybeShow() async {
    if (_shown) return;
    await ConsentService.instance.load();
    if (ConsentService.instance.hasDecided) return;
    if (!mounted) return;
    _shown = true;

    final isEl = Localizations.localeOf(context).languageCode == 'el';

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(isEl ? 'Στατιστικά & Σφάλματα' : 'Analytics & Crash Reports'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isEl
                    ? 'Με τη συγκατάθεσή σας, μοιραζόμαστε ανώνυμα '
                        'στατιστικά χρήσης και αναφορές σφαλμάτων με τη '
                        'Firebase, για να βελτιώνουμε την εφαρμογή. '
                        'Δεν χρησιμοποιούνται για διαφήμιση.\n\n'
                        'Μπορείτε να αλλάξετε την επιλογή σας ανά πάσα '
                        'στιγμή από τις Ρυθμίσεις.'
                    : 'With your consent, we share anonymous usage '
                        'analytics and crash reports with Firebase to '
                        'improve the app. We do not use them for ads.\n\n'
                        'You can change this anytime in Settings.',
                style: const TextStyle(fontSize: 13.5, height: 1.4),
              ),
              const SizedBox(height: 12),
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () {
                  Navigator.push(
                    ctx,
                    MaterialPageRoute(
                      builder: (_) => const PrivacyPolicyScreen(),
                    ),
                  );
                },
                child: Text(
                  isEl ? 'Διαβάστε την Πολιτική Απορρήτου' : 'Read the Privacy Policy',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(isEl ? 'Άρνηση' : 'Decline'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(isEl ? 'Αποδοχή' : 'Accept'),
          ),
        ],
      ),
    );

    await ConsentService.instance.setOptIn(result ?? false);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
