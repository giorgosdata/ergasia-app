import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:mixalis_app/app/theme.dart';
import 'package:mixalis_app/core/widgets/job_search_picker.dart';
import 'package:mixalis_app/features/profile/ui/privacy_policy_screen.dart';
import 'package:mixalis_app/features/profile/ui/terms_of_service_screen.dart';
import 'package:mixalis_app/l10n/app_localizations.dart';
import 'package:mixalis_app/services/iubenda/iubenda_config.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ageC = TextEditingController();

  String? _selectedCountry;
  String? _selectedJob;
  bool _loading = false;
  String? _error;

  // GDPR consent — required for new social-auth users finishing setup.
  bool _acceptedTerms = false;

  static const _other = '__other__';

  // ── Country list (same as register) ──
  static const kCountries = [
    'Albania','Austria','Belgium','Bosnia','Bulgaria','Croatia','Cyprus',
    'Czech Republic','Denmark','Estonia','Finland','France','Germany','Greece',
    'Hungary','Ireland','Italy','Kosovo','Latvia','Lithuania','Luxembourg',
    'Malta','Moldova','Montenegro','Netherlands','North Macedonia','Norway',
    'Poland','Portugal','Romania','Serbia','Slovakia','Slovenia','Spain',
    'Sweden','Switzerland','Ukraine','United Kingdom','United States',
    'Australia','Canada','Brazil','Argentina','Turkey','Russia','Georgia',
    'Armenia','Azerbaijan','Kazakhstan','Egypt','Morocco','South Africa',
    'Saudi Arabia','UAE','India','China','Japan','South Korea','Philippines',
  ];

  static const kJobs = [
    'Accountant',
    'Actor',
    'Administrative Assistant',
    'Baker',
    'Barista',
    'Bartender',
    'Bus Driver',
    'Call Center Agent',
    'Caregiver',
    'Cashier',
    'Cleaner',
    'Construction Worker',
    'Consultant',
    'Cook',
    'Customer Service',
    'Data Analyst',
    'Delivery Driver',
    'Driver',
    'Electrician',
    'Entrepreneur',
    'Freelancer',
    'Graphic Designer',
    'HR Manager',
    'Hotel Staff',
    'Housekeeper',
    'Journalist',
    'Marketing Specialist',
    'Mechanic',
    'Musician',
    'Nurse',
    'Office Worker',
    'Photographer',
    'Plumber',
    'Receptionist',
    'Sales Associate',
    'Security Guard',
    'Software Developer',
    'Store Manager',
    'Taxi Driver',
    'Teacher',
    'Train Driver',
    'Translator',
    'Truck Driver',
    'Tutor',
    'Videographer',
    'Waiter',
    'Warehouse Worker',
    'Web Developer',
  ];

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(Localizations.localeOf(context).languageCode == 'el'
            ? 'Πρέπει να αποδεχτείτε τους Όρους Χρήσης και την Πολιτική Απορρήτου'
            : 'You must accept the Terms of Service and Privacy Policy'),
      ));
      return;
    }
    setState(() { _loading = true; _error = null; });

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final age = int.tryParse(_ageC.text.trim());
      final country = _selectedCountry == _other ? '' : (_selectedCountry ?? '');
      final job = _selectedJob == _other ? '' : (_selectedJob ?? '');
      final locale = Localizations.localeOf(context).languageCode;

      String normKey(String v) =>
          v.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'age': age,
        'country': country,
        'countryKey': normKey(country),
        'job': job,
        'jobKey': normKey(job),
        'consent': {
          'acceptedTerms': true,
          'acceptedPrivacy': true,
          'tosVersion': IubendaConfig.termsVersion,
          'ppVersion': IubendaConfig.privacyPolicyVersion,
          'tosId': IubendaConfig.termsId,
          'ppId': IubendaConfig.privacyPolicyId,
          'locale': locale,
          'acceptedAt': FieldValue.serverTimestamp(),
        },
      }, SetOptions(merge: true));
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
    // AppRouter ακούει Firestore — θα κάνει αυτόματα redirect στο AppScaffold
  }

  @override
  void dispose() {
    _ageC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final countriesSorted = [...kCountries]..sort();
    final jobsSorted = [...kJobs]..sort();

    return PopScope(
      canPop: false, // δεν μπορεί να φύγει πίσω
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),

                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primaryBlue, AppColors.accentGreen],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.person_outline, size: 44, color: Colors.white),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Center(
                    child: Text(
                      l10n.completeProfileTitle,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      l10n.completeProfileSubtitle,
                      style: TextStyle(fontSize: 14, color: Colors.black.withValues(alpha: 0.6), height: 1.4),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ── Ηλικία ──
                  TextFormField(
                    controller: _ageC,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.age,
                      prefixIcon: const Icon(Icons.cake_outlined),
                    ),
                    validator: (v) {
                      final n = int.tryParse((v ?? '').trim());
                      if (n == null || n < 16 || n > 80) return l10n.ageInvalid;
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  // ── Χώρα ──
                  JobSearchFormField(
                    initialValue: _selectedCountry,
                    items: countriesSorted,
                    decoration: InputDecoration(
                      labelText: l10n.country,
                      prefixIcon: const Icon(Icons.flag_outlined),
                    ),
                    includeOther: true,
                    otherValue: _other,
                    otherLabel: l10n.other,
                    searchHint: l10n.searchCountry,
                    onChanged: (v) => setState(() => _selectedCountry = v),
                    validator: (v) {
                      if (v == null || v.isEmpty) return l10n.pickCountry;
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  // ── Επάγγελμα ──
                  JobSearchFormField(
                    initialValue: _selectedJob,
                    items: jobsSorted,
                    decoration: InputDecoration(
                      labelText: l10n.job,
                      prefixIcon: const Icon(Icons.work_outline),
                    ),
                    includeOther: true,
                    otherValue: _other,
                    otherLabel: l10n.other,
                    searchHint: l10n.searchJob,
                    onChanged: (v) => setState(() => _selectedJob = v),
                    validator: (v) {
                      if (v == null || v.isEmpty) return l10n.pickJob;
                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  _ConsentRow(
                    value: _acceptedTerms,
                    onChanged: (v) => setState(() => _acceptedTerms = v ?? false),
                    isEl: Localizations.localeOf(context).languageCode == 'el',
                    onTapTerms: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TermsOfServiceScreen()),
                    ),
                    onTapPrivacy: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (_error != null) ...[
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                    const SizedBox(height: 10),
                  ],

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accentGreen,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: _loading ? null : _save,
                      child: _loading
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Text(l10n.save, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Sign out link
                  Center(
                    child: TextButton(
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                      },
                      child: Text(l10n.logout, style: TextStyle(color: Colors.black45, fontSize: 13)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConsentRow extends StatelessWidget {
  const _ConsentRow({
    required this.value,
    required this.onChanged,
    required this.isEl,
    required this.onTapTerms,
    required this.onTapPrivacy,
  });

  final bool value;
  final ValueChanged<bool?> onChanged;
  final bool isEl;
  final VoidCallback onTapTerms;
  final VoidCallback onTapPrivacy;

  @override
  Widget build(BuildContext context) {
    final linkStyle = TextStyle(
      color: Theme.of(context).colorScheme.primary,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
    );
    const base = TextStyle(fontSize: 13.5, height: 1.35);

    final intro = isEl ? 'Συμφωνώ με τους ' : 'I agree to the ';
    final mid = isEl ? ' και την ' : ' and the ';
    final terms = isEl ? 'Όρους Χρήσης' : 'Terms of Service';
    final privacy = isEl ? 'Πολιτική Απορρήτου' : 'Privacy Policy';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(value: value, onChanged: onChanged),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text.rich(
              TextSpan(
                style: base,
                children: [
                  TextSpan(text: intro),
                  TextSpan(
                    text: terms,
                    style: linkStyle,
                    recognizer: TapGestureRecognizer()..onTap = onTapTerms,
                  ),
                  TextSpan(text: mid),
                  TextSpan(
                    text: privacy,
                    style: linkStyle,
                    recognizer: TapGestureRecognizer()..onTap = onTapPrivacy,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
