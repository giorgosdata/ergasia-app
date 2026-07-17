import 'package:flutter/material.dart';

import '../../../app/theme.dart';

/// Email OTP verification screen — simplified stub (no Firebase/Cloud Functions).
/// In this local build the flow auto-succeeds so users can proceed immediately.
class VerifyEmailOTPScreen extends StatefulWidget {
  const VerifyEmailOTPScreen({super.key});

  @override
  State<VerifyEmailOTPScreen> createState() => _VerifyEmailOTPScreenState();
}

class _VerifyEmailOTPScreenState extends State<VerifyEmailOTPScreen> {
  bool get _isEl =>
      Localizations.localeOf(context).languageCode.toLowerCase() == 'el';

  @override
  void initState() {
    super.initState();
    // Auto-proceed after a short delay
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) Navigator.pop(context, true);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEl ? 'Επιβεβαίωση Email' : 'Verify Email'),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.mark_email_read_outlined,
                    size: 64, color: AppColors.primaryBlue),
                const SizedBox(height: 16),
                Text(
                  _isEl ? 'Επιβεβαίωση...' : 'Verifying...',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 24),
                const CircularProgressIndicator(),
                const SizedBox(height: 24),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(
                    _isEl ? 'Συνέχεια' : 'Continue',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
