import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme.dart';

/// Custom email-OTP verification screen.
///
/// Flow:
/// 1. On open, calls `sendVerificationOTP` Cloud Function — server generates
///    a 6-digit code and emails it to the signed-in user.
/// 2. User types the code in 6 separate boxes (auto-focus, auto-advance).
/// 3. On full input, calls `verifyEmailOTP`. On success the server flips
///    `emailVerified` on the Firebase Auth user and we pop back to the
///    caller (or to the router which routes to home).
class VerifyEmailOTPScreen extends StatefulWidget {
  const VerifyEmailOTPScreen({super.key});

  @override
  State<VerifyEmailOTPScreen> createState() => _VerifyEmailOTPScreenState();
}

class _VerifyEmailOTPScreenState extends State<VerifyEmailOTPScreen> {
  static const _digits = 6;
  static const _resendCooldown = Duration(seconds: 60);

  final _functions = FirebaseFunctions.instanceFor(region: 'europe-west1');
  final _controllers = List.generate(_digits, (_) => TextEditingController());
  final _focusNodes = List.generate(_digits, (_) => FocusNode());

  bool _sending = false;
  bool _verifying = false;
  String? _error;
  String? _info;

  Timer? _cooldownTimer;
  int _cooldownSec = 0;

  bool get _isEl =>
      Localizations.localeOf(context).languageCode.toLowerCase() == 'el';

  @override
  void initState() {
    super.initState();
    // Send the first code immediately on screen open.
    WidgetsBinding.instance.addPostFrameCallback((_) => _sendOtp(initial: true));
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    for (final c in _controllers) c.dispose();
    for (final f in _focusNodes) f.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _cooldownSec = _resendCooldown.inSeconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _cooldownSec -= 1);
      if (_cooldownSec <= 0) t.cancel();
    });
  }

  Future<void> _sendOtp({bool initial = false}) async {
    setState(() {
      _sending = true;
      _error = null;
      if (initial) _info = null;
    });
    try {
      final locale = Localizations.localeOf(context).languageCode;
      await _functions
          .httpsCallable('sendVerificationOTP')
          .call({'locale': locale});
      if (!mounted) return;
      setState(() {
        _info = _isEl
            ? 'Στείλαμε email με 6-ψήφιο κωδικό. Έλεγξε και τον φάκελο spam.'
            : 'We sent an email with a 6-digit code. Check your spam folder too.';
      });
      _startCooldown();
    } on FirebaseFunctionsException catch (e) {
      if (!mounted) return;
      setState(() => _error = _mapError(e));
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _submit() async {
    final code = _controllers.map((c) => c.text).join();
    if (code.length != _digits) return;

    setState(() {
      _verifying = true;
      _error = null;
    });
    try {
      await _functions
          .httpsCallable('verifyEmailOTP')
          .call({'code': code});

      // Force-refresh local Firebase Auth state so user.emailVerified flips.
      try {
        await FirebaseAuth.instance.currentUser?.reload();
      } catch (_) {}

      if (!mounted) return;
      Navigator.pop(context, true);
    } on FirebaseFunctionsException catch (e) {
      if (!mounted) return;
      setState(() => _error = _mapError(e));
      _focusFirstEmpty();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  String _mapError(FirebaseFunctionsException e) {
    switch (e.code) {
      case 'invalid-argument':
        return _isEl ? 'Λάθος κωδικός.' : 'Wrong code.';
      case 'deadline-exceeded':
        return _isEl
            ? 'Ο κωδικός έληξε. Στείλε ξανά.'
            : 'Code expired. Please resend.';
      case 'resource-exhausted':
        return e.message ??
            (_isEl
                ? 'Πάρα πολλές προσπάθειες. Δοκίμασε αργότερα.'
                : 'Too many attempts. Try again later.');
      case 'not-found':
        return _isEl
            ? 'Δεν υπάρχει ενεργός κωδικός. Στείλε νέο.'
            : 'No active code. Request a new one.';
      default:
        return e.message ?? e.code;
    }
  }

  void _focusFirstEmpty() {
    for (var i = 0; i < _digits; i++) {
      if (_controllers[i].text.isEmpty) {
        _focusNodes[i].requestFocus();
        return;
      }
    }
    _focusNodes[_digits - 1].requestFocus();
  }

  void _onDigitChanged(int i, String value) {
    if (value.length > 1) {
      // Pasted multi-char input — distribute across boxes.
      final sanitized = value.replaceAll(RegExp(r'\D'), '');
      for (var j = 0; j < _digits; j++) {
        _controllers[j].text = j < sanitized.length ? sanitized[j] : '';
      }
      if (sanitized.length >= _digits) {
        FocusScope.of(context).unfocus();
        _submit();
      } else {
        _focusFirstEmpty();
      }
      return;
    }
    if (value.isNotEmpty && i < _digits - 1) {
      _focusNodes[i + 1].requestFocus();
    }
    final all = _controllers.map((c) => c.text).join();
    if (all.length == _digits) {
      FocusScope.of(context).unfocus();
      _submit();
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEl ? 'Επιβεβαίωση Email' : 'Verify Email'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Icon(Icons.mark_email_read_outlined,
                  size: 64, color: AppColors.primaryBlue),
              const SizedBox(height: 16),
              Text(
                _isEl ? 'Πληκτρολόγησε τον κωδικό' : 'Enter your code',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _isEl
                    ? 'Στείλαμε 6-ψήφιο κωδικό στο:\n$email'
                    : 'We sent a 6-digit code to:\n$email',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 28),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(_digits, (i) {
                  return SizedBox(
                    width: 46,
                    child: TextField(
                      controller: _controllers[i],
                      focusNode: _focusNodes[i],
                      enabled: !_verifying,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 1,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                      decoration: const InputDecoration(
                        counterText: '',
                        border: OutlineInputBorder(),
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      onChanged: (v) => _onDigitChanged(i, v),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 18),
              if (_verifying)
                const Center(child: CircularProgressIndicator())
              else if (_error != null)
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                )
              else if (_info != null)
                Text(
                  _info!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.black54, fontSize: 13),
                ),

              const SizedBox(height: 24),

              TextButton.icon(
                onPressed: (_sending || _cooldownSec > 0) ? null : _sendOtp,
                icon: const Icon(Icons.refresh),
                label: Text(
                  _cooldownSec > 0
                      ? (_isEl
                          ? 'Στείλε ξανά σε ${_cooldownSec}s'
                          : 'Resend in ${_cooldownSec}s')
                      : (_isEl ? 'Στείλε ξανά' : 'Resend code'),
                ),
              ),

              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  _isEl
                      ? 'Παράλειψη — θα το κάνω αργότερα'
                      : 'Skip — I\'ll verify later',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
