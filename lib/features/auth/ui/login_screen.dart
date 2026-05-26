import 'dart:math';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'dart:io';
import '../../auth/data/auth_repo.dart';
import '../../../core/utils/validators.dart';
import 'register_screen.dart';
import '../../../services/locale/locale_controller.dart';
import '../../../app/theme.dart';
import '../../../l10n/app_localizations.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _repo = AuthRepo();
  final _formKey = GlobalKey<FormState>();
  final _emailC = TextEditingController();
  final _passC = TextEditingController();

  bool _loading = false;
  String? _error;

  // CAPTCHA
  late int _capA;
  late int _capB;
  late String _capOp;
  late int _capResult;
  final _capCtrl = TextEditingController();

  void _genCaptcha() {
    final rng = Random();
    _capA = rng.nextInt(9) + 1;
    _capB = rng.nextInt(9) + 1;
    _capOp = rng.nextBool() ? '+' : '-';
    if (_capOp == '-' && _capB > _capA) {
      final tmp = _capA;
      _capA = _capB;
      _capB = tmp;
    }
    _capResult = _capOp == '+' ? _capA + _capB : _capA - _capB;
    _capCtrl.clear();
  }

  @override
  void initState() {
    super.initState();
    _genCaptcha();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    // Reset CAPTCHA after each attempt
    setState(() => _genCaptcha());

    try {
      await _repo.signIn(_emailC.text.trim(), _passC.text.trim());

      // ✅ apply saved locale from account (multi-device)
      if (!mounted) return;
      await _repo.applyLocaleFromAccount(context);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loginWithApple() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final localeCode =
          context.read<LocaleController>().locale?.languageCode ?? 'el';
      await _repo.signInWithApple(localeCode: localeCode);
      if (!mounted) return;
      await _repo.applyLocaleFromAccount(context);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loginWithGoogle() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // ✅ current local language (for first-time Google create)
      final localeCode =
          context.read<LocaleController>().locale?.languageCode ?? 'el';

      await _repo.signInWithGoogle(localeCode: localeCode);

      // ✅ apply saved locale from account (if user already has prefs.locale)
      if (!mounted) return;
      await _repo.applyLocaleFromAccount(context);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _emailC.dispose();
    _passC.dispose();
    _capCtrl.dispose();
    super.dispose();
  }

  static const _languages = {
    'el': '🇬🇷 ΕΛ',
    'en': '🇬🇧 EN',
    'ar': '🇸🇦 AR',
    'bg': '🇧🇬 BG',
    'de': '🇩🇪 DE',
    'es': '🇪🇸 ES',
    'fr': '🇫🇷 FR',
    'it': '🇮🇹 IT',
    'pt': '🇵🇹 PT',
    'ro': '🇷🇴 RO',
    'ru': '🇷🇺 RU',
    'sq': '🇦🇱 SQ',
    'sy': '🇸🇾 SY',
    'tr': '🇹🇷 TR',
    'fa': '🇮🇷 FA',
    'ur': '🇵🇰 UR',
  };

  @override
  Widget build(BuildContext context) {
    final localeCtrl = context.watch<LocaleController>();
    final currentLang = localeCtrl.locale?.languageCode ?? 'el';
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 12),

                // ── Language selector ──
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _languages.entries.map((e) {
                      final selected = currentLang == e.key;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: GestureDetector(
                          onTap: () => localeCtrl.setLocale(Locale(e.key)),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: selected ? AppColors.primaryBlue : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: selected ? AppColors.primaryBlue : Colors.grey.shade300,
                              ),
                            ),
                            child: Text(
                              e.value,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: selected ? Colors.white : Colors.black87,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 14),

                // ── Prominent Register (TOP) ──
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RegisterScreen()),
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.accentGreen, AppColors.accentGreen.withValues(alpha: 0.75)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accentGreen.withValues(alpha: 0.35),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.person_add_rounded, color: Colors.white, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.noAccount,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                l10n.registerBtn,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 20),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // ── Browse without account (prominent, above login) ──
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: _loading
                        ? null
                        : () async {
                            setState(() => _loading = true);
                            try {
                              await _repo.signInAnonymously();
                            } catch (e) {
                              if (mounted) setState(() => _error = e.toString());
                            } finally {
                              if (mounted) setState(() => _loading = false);
                            }
                          },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.blueGrey, width: 1.5),
                      foregroundColor: Colors.blueGrey[700],
                      backgroundColor: Colors.blueGrey.shade50,
                    ),
                    icon: const Icon(Icons.explore_outlined, size: 22),
                    label: const Text(
                      'Browse without an account',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // ✅ Logo
                Image.asset(
                  'assets/logo/RePose.jpeg',
                  height: 92,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 10),

                Text(
                  l10n.loginTitle,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _emailC,
                  validator: Validators.email(context),
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 10),

                TextFormField(
                  controller: _passC,
                  validator: Validators.password(context),
                  obscureText: true,
                  decoration: InputDecoration(labelText: l10n.password),
                ),

                const SizedBox(height: 12),

                // CAPTCHA
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _capCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: '$_capA $_capOp $_capB = ?',
                          prefixIcon: const Icon(Icons.calculate_outlined),
                        ),
                        validator: (v) {
                          final ans = int.tryParse((v ?? '').trim());
                          if (ans == null || ans != _capResult) {
                            return l10n.captchaWrong;
                          }
                          return null;
                        },
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.captchaRefresh,
                      icon: const Icon(Icons.refresh),
                      onPressed: () => setState(() => _genCaptcha()),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                if (_error != null)
                  Text(_error!, style: const TextStyle(color: Colors.red)),

                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _login,
                    child: _loading
                        ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(l10n.loginButton),
                  ),
                ),

                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton(
                    onPressed: _loading ? null : _loginWithGoogle,
                    child: _loading
                        ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(l10n.googleSignIn),
                  ),
                ),

                if (!kIsWeb && Platform.isIOS) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: OutlinedButton.icon(
                      onPressed: _loading ? null : _loginWithApple,
                      icon: const Icon(Icons.apple, size: 22),
                      label: const Text('Sign in with Apple'),
                    ),
                  ),
                ],

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
