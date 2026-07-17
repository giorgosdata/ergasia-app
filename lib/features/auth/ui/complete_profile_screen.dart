import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ergasiagr/app/theme.dart';
import 'package:ergasiagr/core/constants/work_data.dart';
import 'package:ergasiagr/features/profile/ui/privacy_policy_screen.dart';
import 'package:ergasiagr/features/profile/ui/terms_of_service_screen.dart';
import 'package:ergasiagr/l10n/app_localizations.dart';
import 'package:ergasiagr/services/local/local_auth_service.dart';
import 'package:ergasiagr/services/local/local_store.dart';

// ── Common skill chips shown to pick from ────────────────────────────────────
const _commonSkills = [
  'Flutter', 'React', 'Python', 'JavaScript', 'Java', 'Swift',
  'Design', 'Marketing', 'Sales', 'Management', 'Accounting',
  'Customer Service', 'Data Analysis', 'Excel', 'SEO', 'Photoshop',
  'Illustrator', 'AutoCAD', 'Welding', 'Driving', 'Cooking',
  'Hospitality', 'Teaching', 'Nursing', 'Logistics',
];

// ── Work modes ────────────────────────────────────────────────────────────────
const _workModes = ['Δια Ζώσης', 'Υβριδική', 'Εξ Αποστάσεως'];

// ── Months ───────────────────────────────────────────────────────────────────
const _months = [
  'Ιανουάριος', 'Φεβρουάριος', 'Μάρτιος', 'Απρίλιος',
  'Μάιος', 'Ιούνιος', 'Ιούλιος', 'Αύγουστος',
  'Σεπτέμβριος', 'Οκτώβριος', 'Νοέμβριος', 'Δεκέμβριος',
];

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  int _step = 0; // 0 = skills, 1 = first job
  bool _loading = false;
  String? _error;

  // Step 0 – Skills
  final Set<String> _selectedSkills = {};
  final TextEditingController _customSkillCtrl = TextEditingController();

  // Step 1 – First job (all optional)
  final TextEditingController _jobTitleCtrl = TextEditingController();
  final TextEditingController _companyCtrl = TextEditingController();
  final FocusNode _jobTitleFn = FocusNode();
  String _workMode = 'Δια Ζώσης';
  bool _isCurrent = true;
  String? _fromMonth;
  int? _fromYear;

  // GDPR consent
  bool _acceptedTerms = false;

  static final List<int> _years = List.generate(
    2026 - 2000 + 1,
    (i) => 2026 - i,
  );

  @override
  void dispose() {
    _customSkillCtrl.dispose();
    _jobTitleCtrl.dispose();
    _companyCtrl.dispose();
    _jobTitleFn.dispose();
    super.dispose();
  }

  // ── Save and navigate to app ─────────────────────────────────────────────
  Future<void> _finalize({bool skip = false}) async {
    if (!_acceptedTerms && !skip) {
      // show consent error only on step 0
    }
    setState(() { _loading = true; _error = null; });
    try {
      final uid = LocalAuthService.instance.currentUser!.uid;
      final locale = Localizations.localeOf(context).languageCode;

      final Map<String, dynamic> data = {
        'skills': _selectedSkills.toList(),
        'profileCompleted': true,
        'consent': {
          'acceptedTerms': _acceptedTerms,
          'acceptedPrivacy': _acceptedTerms,
          'tosVersion': '1.0.0',
          'ppVersion': '1.0.0',
          'locale': locale,
          'acceptedAt': DateTime.now().toIso8601String(),
        },
      };

      if (!skip && _jobTitleCtrl.text.trim().isNotEmpty) {
        data['experience'] = [
          {
            'title': _jobTitleCtrl.text.trim(),
            'company': _companyCtrl.text.trim(),
            'workMode': _workMode,
            'isCurrent': _isCurrent,
            'fromMonth': _fromMonth ?? '',
            'fromYear': _fromYear,
            'addedAt': DateTime.now().toIso8601String(),
          }
        ];
      }

      await LocalStore.instance.set('users', uid, data, merge: true);
    } catch (e) {
      if (mounted) setState(() { _loading = false; _error = e.toString(); });
      return;
    }
    if (mounted) setState(() => _loading = false);
    // AppRouter listens to Firestore — will redirect to AppScaffold automatically
  }

  // ── Step indicator ────────────────────────────────────────────────────────
  Widget _buildProgress() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Βήμα ${_step + 1} από 2',
            style: GoogleFonts.dmSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.sub,
            ),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: (_step + 1) / 2,
              backgroundColor: AppColors.border,
              color: AppColors.primary,
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  // ── Step 0: Skills picker ─────────────────────────────────────────────────
  Widget _buildStep0() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ποιες είναι οι δεξιότητές σου;',
                style: GoogleFonts.sora(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Επίλεξε όσες θέλεις ή πρόσθεσε τις δικές σου.',
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  color: AppColors.sub,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Common skill chips
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _commonSkills.map((skill) {
              final selected = _selectedSkills.contains(skill);
              return GestureDetector(
                onTap: () => setState(() {
                  if (selected) {
                    _selectedSkills.remove(skill);
                  } else {
                    _selectedSkills.add(skill);
                  }
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: selected ? AppColors.primary : AppColors.border,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    skill,
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : AppColors.text,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 16),

        // Custom skill input
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _customSkillCtrl,
                  style: GoogleFonts.dmSans(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Πρόσθεσε custom δεξιότητα...',
                    hintStyle: GoogleFonts.dmSans(fontSize: 13, color: AppColors.sub),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border, width: 1.5),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border, width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
                    ),
                  ),
                  onSubmitted: (v) {
                    final trimmed = v.trim();
                    if (trimmed.isNotEmpty) {
                      setState(() {
                        _selectedSkills.add(trimmed);
                        _customSkillCtrl.clear();
                      });
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  final trimmed = _customSkillCtrl.text.trim();
                  if (trimmed.isNotEmpty) {
                    setState(() {
                      _selectedSkills.add(trimmed);
                      _customSkillCtrl.clear();
                    });
                  }
                },
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 22),
                ),
              ),
            ],
          ),
        ),

        // Show selected custom skills (not in common list)
        if (_selectedSkills.any((s) => !_commonSkills.contains(s))) ...[
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _selectedSkills
                  .where((s) => !_commonSkills.contains(s))
                  .map((s) => Chip(
                        label: Text(s, style: GoogleFonts.dmSans(fontSize: 12)),
                        backgroundColor: AppColors.accent2,
                        deleteIcon: const Icon(Icons.close, size: 14),
                        onDeleted: () => setState(() => _selectedSkills.remove(s)),
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ],

        const SizedBox(height: 24),

        // Consent
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _ConsentRow(
            value: _acceptedTerms,
            onChanged: (v) => setState(() => _acceptedTerms = v ?? false),
            onTapTerms: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TermsOfServiceScreen()),
            ),
            onTapPrivacy: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
            ),
          ),
        ),

        if (_error != null) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(_error!, style: const TextStyle(color: AppColors.red, fontSize: 13)),
          ),
        ],

        const SizedBox(height: 24),
      ],
    );
  }

  // ── Step 1: First job ─────────────────────────────────────────────────────
  Widget _buildStep1() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Πρώτη εργασία (προαιρετικό)',
            style: GoogleFonts.sora(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Πρόσθεσε την πιο πρόσφατη εργασία σου. Μπορείς να το παραλείψεις.',
            style: GoogleFonts.dmSans(fontSize: 14, color: AppColors.sub),
          ),
          const SizedBox(height: 24),

          // Job title
          _autoField(
            ctrl: _jobTitleCtrl,
            fn: _jobTitleFn,
            label: 'Τίτλος Επαγγέλματος',
            icon: Icons.badge_outlined,
          ),
          const SizedBox(height: 12),

          // Company
          _field(
            controller: _companyCtrl,
            label: 'Εταιρεία',
            icon: Icons.business_outlined,
          ),
          const SizedBox(height: 16),

          // Work mode chips
          Text(
            'Τρόπος εργασίας',
            style: GoogleFonts.dmSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: _workModes.map((mode) {
              final selected = _workMode == mode;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _workMode = mode),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: selected ? AppColors.primary : AppColors.border,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      mode,
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : AppColors.text,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // isCurrent toggle
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            child: SwitchListTile(
              value: _isCurrent,
              onChanged: (v) => setState(() => _isCurrent = v),
              title: Text(
                'Εργάζομαι εδώ ακόμα',
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              activeColor: AppColors.primary,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14),
            ),
          ),
          const SizedBox(height: 16),

          // From date
          Text(
            'Από',
            style: GoogleFonts.dmSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _dropdown<String>(
                  value: _fromMonth,
                  hint: 'Μήνας',
                  items: _months,
                  onChanged: (v) => setState(() => _fromMonth = v),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _dropdown<int>(
                  value: _fromYear,
                  hint: 'Έτος',
                  items: _years,
                  onChanged: (v) => setState(() => _fromYear = v),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      style: GoogleFonts.dmSans(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.dmSans(fontSize: 13, color: AppColors.sub),
        prefixIcon: Icon(icon, size: 18, color: AppColors.sub),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
        ),
      ),
    );
  }

  Widget _autoField({
    required TextEditingController ctrl,
    required FocusNode fn,
    required String label,
    required IconData icon,
  }) {
    return RawAutocomplete<String>(
      textEditingController: ctrl,
      focusNode: fn,
      optionsBuilder: (v) {
        if (v.text.length < 2) return const [];
        final q = v.text.toLowerCase();
        return kJobs.where((o) => o.toLowerCase().contains(q)).take(10);
      },
      optionsViewBuilder: (ctx, onSel, opts) => Align(
        alignment: Alignment.topLeft,
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 200),
            child: ListView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: opts.length,
              itemBuilder: (_, i) {
                final o = opts.elementAt(i);
                return ListTile(
                  dense: true,
                  title: Text(o, style: GoogleFonts.dmSans(fontSize: 14)),
                  onTap: () => onSel(o),
                );
              },
            ),
          ),
        ),
      ),
      fieldViewBuilder: (ctx, tc, fn, _) => TextField(
        controller: tc,
        focusNode: fn,
        style: GoogleFonts.dmSans(fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.dmSans(fontSize: 13, color: AppColors.sub),
          prefixIcon: Icon(icon, size: 18, color: AppColors.sub),
          suffixIcon: const Icon(Icons.arrow_drop_down, size: 20, color: AppColors.sub),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border, width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
          ),
        ),
      ),
    );
  }

  Widget _dropdown<T>({
    required T? value,
    required String hint,
    required List<T> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          hint: Text(hint, style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.sub)),
          items: items
              .map((v) => DropdownMenuItem<T>(
                    value: v,
                    child: Text(
                      v.toString(),
                      style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.text),
                    ),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  // ── Main build ────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          child: Column(
            children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Row(
                  children: [
                    if (_step > 0)
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                        onPressed: () => setState(() => _step--),
                      ),
                    Expanded(child: _buildProgress()),
                    TextButton(
                      onPressed: _loading ? null : () => _finalize(skip: true),
                      child: Text(
                        'Παράλειψη',
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.sub,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  child: _step == 0 ? _buildStep0() : _buildStep1(),
                ),
              ),

              // Bottom buttons
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                decoration: const BoxDecoration(
                  color: AppColors.bg,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _loading
                        ? null
                        : () async {
                            if (_step == 0) {
                              if (!_acceptedTerms) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      Localizations.localeOf(context).languageCode == 'el'
                                          ? 'Πρέπει να αποδεχτείτε τους Όρους Χρήσης'
                                          : 'You must accept the Terms of Service',
                                    ),
                                    backgroundColor: AppColors.red,
                                  ),
                                );
                                return;
                              }
                              setState(() => _step = 1);
                            } else {
                              await _finalize();
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: _loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _step == 0 ? 'Συνέχεια →' : 'Ολοκλήρωση',
                            style: GoogleFonts.sora(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Consent row ───────────────────────────────────────────────────────────────
class _ConsentRow extends StatelessWidget {
  const _ConsentRow({
    required this.value,
    required this.onChanged,
    required this.onTapTerms,
    required this.onTapPrivacy,
  });

  final bool value;
  final ValueChanged<bool?> onChanged;
  final VoidCallback onTapTerms;
  final VoidCallback onTapPrivacy;

  @override
  Widget build(BuildContext context) {
    final isEl = Localizations.localeOf(context).languageCode == 'el';
    final linkStyle = TextStyle(
      color: AppColors.primary,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
    );
    const base = TextStyle(fontSize: 13, height: 1.35);

    final intro = isEl ? 'Συμφωνώ με τους ' : 'I agree to the ';
    final mid = isEl ? ' και την ' : ' and the ';
    final terms = isEl ? 'Όρους Χρήσης' : 'Terms of Service';
    final privacy = isEl ? 'Πολιτική Απορρήτου' : 'Privacy Policy';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          value: value,
          onChanged: onChanged,
          activeColor: AppColors.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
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
