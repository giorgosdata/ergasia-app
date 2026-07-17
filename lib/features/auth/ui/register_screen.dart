import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ergasiagr/app/theme.dart';
import 'package:ergasiagr/core/constants/work_data.dart';
import 'package:ergasiagr/core/utils/validators.dart';
import 'package:ergasiagr/features/profile/ui/terms_of_service_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameC = TextEditingController();
  final _surnameC = TextEditingController();
  final _emailC = TextEditingController();
  final _passC = TextEditingController();
  final _cityC = TextEditingController();
  final _countryC = TextEditingController();
  final _jobC = TextEditingController();
  final _cityFn = FocusNode();
  final _countryFn = FocusNode();
  final _jobFn = FocusNode();
  bool _loading = false;
  bool _obscure = true;
  bool _acceptedTerms = false;
  String _role = 'employee';

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  Future<void> _loadRole() async {
    final prefs = await SharedPreferences.getInstance();
    final role = prefs.getString('worknow_role') ?? 'employee';
    if (mounted) setState(() => _role = role);
  }

  Color get _primaryColor =>
      _role == 'employer' ? const Color(0xFF7C3AED) : AppColors.primary;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Πρέπει να αποδεχτείς τους Όρους Χρήσης'),
        ),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      final credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailC.text.trim(),
        password: _passC.text.trim(),
      );

      final uid = credential.user!.uid;
      final name = _nameC.text.trim();
      final surname = _surnameC.text.trim();

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'email': _emailC.text.trim(),
        'nickname': '$name $surname',
        'name': name,
        'surname': surname,
        'job': _jobC.text.trim(),
        'city': _cityC.text.trim(),
        'country': _countryC.text.trim(),
        'role': _role,
        'rating': 3.0,
        'skills': [],
        'createdAt': FieldValue.serverTimestamp(),
        'prefs': {'locale': 'el'},
      });

      if (mounted) Navigator.pushReplacementNamed(context, '/home');
    } on FirebaseAuthException catch (e) {
      String msg;
      switch (e.code) {
        case 'email-already-in-use':
          msg = 'Αυτό το email χρησιμοποιείται ήδη.';
          break;
        case 'weak-password':
          msg = 'Ο κωδικός πρέπει να έχει τουλάχιστον 8 χαρακτήρες.';
          break;
        case 'invalid-email':
          msg = 'Μη έγκυρο email.';
          break;
        default:
          msg = 'Σφάλμα εγγραφής. Δοκίμασε ξανά.';
      }
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Σφάλμα: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameC.dispose();
    _surnameC.dispose();
    _emailC.dispose();
    _passC.dispose();
    _cityC.dispose();
    _countryC.dispose();
    _jobC.dispose();
    _cityFn.dispose();
    _countryFn.dispose();
    _jobFn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(
          'Δημιουργία Λογαριασμού',
          style: GoogleFonts.sora(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Role chip
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _primaryColor.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _role == 'employer'
                            ? Icons.business_center_rounded
                            : Icons.search_rounded,
                        color: _primaryColor,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _role == 'employer'
                            ? 'Εγγραφή ως Εργοδότης'
                            : 'Εγγραφή ως Εργαζόμενος',
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Name fields
                Row(
                  children: [
                    Expanded(
                      child: _field(
                        controller: _nameC,
                        label: 'Όνομα *',
                        icon: Icons.person_outline,
                        validator: (v) {
                          if ((v ?? '').trim().isEmpty) return 'Υποχρεωτικό';
                          if (v!.trim().length < 2) return 'Τουλάχιστον 2 χαρακτήρες';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _field(
                        controller: _surnameC,
                        label: 'Επώνυμο *',
                        icon: Icons.person_outline,
                        validator: (v) {
                          if ((v ?? '').trim().isEmpty) return 'Υποχρεωτικό';
                          if (v!.trim().length < 2) return 'Τουλάχιστον 2 χαρακτήρες';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                _field(
                  controller: _emailC,
                  label: 'Email *',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email(context),
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _passC,
                  obscureText: _obscure,
                  validator: Validators.passwordStrong(context),
                  decoration: InputDecoration(
                    labelText: 'Κωδικός *',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined),
                      onPressed: () =>
                          setState(() => _obscure = !_obscure),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                _autoField(
                  ctrl: _countryC,
                  fn: _countryFn,
                  label: 'Χώρα',
                  icon: Icons.public,
                  options: kCountries,
                ),
                const SizedBox(height: 14),

                _autoField(
                  ctrl: _cityC,
                  fn: _cityFn,
                  label: 'Πόλη',
                  icon: Icons.location_city_outlined,
                  options: kCitiesFlat,
                ),
                const SizedBox(height: 14),

                _autoField(
                  ctrl: _jobC,
                  fn: _jobFn,
                  label: 'Επάγγελμα / Κλάδος',
                  icon: Icons.work_outline,
                  options: kJobs,
                ),
                const SizedBox(height: 24),

                // Terms checkbox
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: _acceptedTerms,
                      activeColor: _primaryColor,
                      onChanged: (v) =>
                          setState(() => _acceptedTerms = v ?? false),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text.rich(
                          TextSpan(
                            style: GoogleFonts.dmSans(
                                fontSize: 13, color: AppColors.sub),
                            children: [
                              const TextSpan(text: 'Αποδέχομαι τους '),
                              TextSpan(
                                text: 'Όρους Χρήσης',
                                style: TextStyle(
                                  color: _primaryColor,
                                  fontWeight: FontWeight.w700,
                                  decoration: TextDecoration.underline,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const TermsOfServiceScreen(),
                                      ),
                                    );
                                  },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Εγγραφή →',
                            style: GoogleFonts.dmSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
    );
  }

  Widget _autoField({
    required TextEditingController ctrl,
    required FocusNode fn,
    required String label,
    required IconData icon,
    required List<String> options,
    String? Function(String?)? validator,
  }) {
    return RawAutocomplete<String>(
      textEditingController: ctrl,
      focusNode: fn,
      optionsBuilder: (v) {
        if (v.text.length < 2) return const [];
        final q = v.text.toLowerCase();
        return options.where((o) => o.toLowerCase().contains(q)).take(10);
      },
      optionsViewBuilder: (ctx, onSel, opts) => Align(
        alignment: Alignment.topLeft,
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 210),
            child: ListView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: opts.length,
              itemBuilder: (_, i) {
                final o = opts.elementAt(i);
                return ListTile(
                  dense: true,
                  title: Text(o, style: const TextStyle(fontSize: 14)),
                  onTap: () => onSel(o),
                );
              },
            ),
          ),
        ),
      ),
      fieldViewBuilder: (ctx, tc, fn, _) => TextFormField(
        controller: tc,
        focusNode: fn,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          suffixIcon: const Icon(Icons.arrow_drop_down, color: Colors.grey),
        ),
      ),
    );
  }
}
