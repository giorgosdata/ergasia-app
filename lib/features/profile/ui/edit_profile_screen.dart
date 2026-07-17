import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ergasiagr/core/constants/work_data.dart';
import 'package:ergasiagr/features/profile/data/user_repo.dart';

// ---------------------------------------------------------------------------
// kLanguages list (kept from original)
// ---------------------------------------------------------------------------
const List<Map<String, String>> kLanguages = [
  {'code': 'el', 'name': 'Greek', 'flag': '🇬🇷'},
  {'code': 'en', 'name': 'English', 'flag': '🇬🇧'},
  {'code': 'sq', 'name': 'Albanian', 'flag': '🇦🇱'},
  {'code': 'ar', 'name': 'Arabic', 'flag': '🇸🇦'},
  {'code': 'bg', 'name': 'Bulgarian', 'flag': '🇧🇬'},
  {'code': 'fr', 'name': 'French', 'flag': '🇫🇷'},
  {'code': 'de', 'name': 'German', 'flag': '🇩🇪'},
  {'code': 'it', 'name': 'Italian', 'flag': '🇮🇹'},
  {'code': 'ro', 'name': 'Romanian', 'flag': '🇷🇴'},
  {'code': 'ru', 'name': 'Russian', 'flag': '🇷🇺'},
  {'code': 'es', 'name': 'Spanish', 'flag': '🇪🇸'},
  {'code': 'tr', 'name': 'Turkish', 'flag': '🇹🇷'},
  {'code': 'uk', 'name': 'Ukrainian', 'flag': '🇺🇦'},
  {'code': 'sy', 'name': 'Syrian Arabic', 'flag': '🇸🇾'},
  {'code': 'fa', 'name': 'Persian', 'flag': '🇮🇷'},
  {'code': 'ur', 'name': 'Urdu', 'flag': '🇵🇰'},
];

// ---------------------------------------------------------------------------
// Colors
// ---------------------------------------------------------------------------
const _orange = Color(0xFFC8524A);
const _purple = Color(0xFF7C3AED);
const _bg = Color(0xFFFDF7F6);
const _surface = Color(0xFFFFFFFF);
const _textPrimary = Color(0xFF1C1917);
const _textSecondary = Color(0xFF78716C);
const _green = Color(0xFF16A34A);
const _red = Color(0xFFDC2626);
const _border = Color(0xFFE7E5E4);

// ---------------------------------------------------------------------------
// Months / years
// ---------------------------------------------------------------------------
const _months = [
  'Ιανουάριος', 'Φεβρουάριος', 'Μάρτιος', 'Απρίλιος',
  'Μάιος', 'Ιούνιος', 'Ιούλιος', 'Αύγουστος',
  'Σεπτέμβριος', 'Οκτώβριος', 'Νοέμβριος', 'Δεκέμβριος',
];

List<int> get _years {
  final list = <int>[];
  for (int y = 2026; y >= 2000; y--) list.add(y);
  return list;
}

// ---------------------------------------------------------------------------
// Link types for portfolio
// ---------------------------------------------------------------------------
const _linkTypes = ['Website', 'GitHub', 'LinkedIn', 'Behance', 'Other'];

// ---------------------------------------------------------------------------
// Company size options
// ---------------------------------------------------------------------------
const _companySizes = ['1-10', '11-50', '51-200', '200+'];

// ===========================================================================
// EditProfileScreen
// ===========================================================================
class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const EditProfileScreen({super.key, required this.userData});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen>
    with SingleTickerProviderStateMixin {
  final _repo = UserRepo();

  late final TabController _tabController;
  late final bool _isEmployer;

  // ── Tab A state ──────────────────────────────────────────────────────────
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _jobCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _countryCtrl = TextEditingController();
  String? _gender;
  List<String> _selectedLanguages = [];
  List<String> _skills = [];
  final _skillInputCtrl = TextEditingController();

  // ── Autocomplete focus nodes ─────────────────────────────────────────────
  final _jobFn = FocusNode();
  final _cityFn = FocusNode();
  final _countryFn = FocusNode();
  final _companyCityFn = FocusNode();
  final _companyCountryFn = FocusNode();

  // ── Tab B state ──────────────────────────────────────────────────────────
  final _expTitleCtrl = TextEditingController();
  final _expCompanyCtrl = TextEditingController();
  final _expLocationCtrl = TextEditingController();
  final _expDescCtrl = TextEditingController();
  String _workMode = 'Δια Ζώσης';
  bool _isCurrent = false;
  String? _fromMonth;
  int? _fromYear;
  String? _toMonth;
  int? _toYear;
  List<Map<String, dynamic>> _experienceList = [];

  // ── Tab C state ──────────────────────────────────────────────────────────
  List<Map<String, dynamic>> _portfolioLinks = [];

  // ── Tab D state (employer only) ──────────────────────────────────────────
  final _companyNameCtrl = TextEditingController();
  final _companyIndustryCtrl = TextEditingController();
  final _companyCityCtrl = TextEditingController();
  final _companyCountryCtrl = TextEditingController();
  final _companyWebsiteCtrl = TextEditingController();
  final _companyPhoneCtrl = TextEditingController();
  final _companyDescCtrl = TextEditingController();
  String? _companySize;

  // ── helpers ─────────────────────────────────────────────────────────────
  static String _s(dynamic v) => (v ?? '').toString().trim();

  static List<Map<String, dynamic>> _asList(dynamic v) {
    if (v is List) {
      return v
          .map((e) => e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{})
          .where((m) => m.isNotEmpty)
          .toList();
    }
    return [];
  }

  // ── Avatar builder ───────────────────────────────────────────────────────
  Widget _buildAvatar(String name, {double size = 44, Color? forceColor}) {
    final colors = [
      const Color(0xFFC8524A),
      const Color(0xFF7C3AED),
      const Color(0xFF16A34A),
      const Color(0xFF2563EB),
      const Color(0xFFDB2777),
      const Color(0xFF0891B2),
    ];
    final color =
        forceColor ?? colors[name.isEmpty ? 0 : name.codeUnitAt(0) % colors.length];
    final letter = name.isEmpty ? '?' : name[0].toUpperCase();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Center(
        child: Text(
          letter,
          style: GoogleFonts.sora(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: size * 0.38,
          ),
        ),
      ),
    );
  }

  // ── InputDecoration ──────────────────────────────────────────────────────
  InputDecoration _field(String label, {IconData? icon, String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon != null ? Icon(icon, size: 20, color: _textSecondary) : null,
      filled: true,
      fillColor: _surface,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      labelStyle: GoogleFonts.sora(
        color: _textSecondary,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
      hintStyle: GoogleFonts.sora(color: _textSecondary, fontSize: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _orange, width: 1.8),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  // ── Section title ────────────────────────────────────────────────────────
  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Text(
          text,
          style: GoogleFonts.sora(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: _textSecondary,
            letterSpacing: 0.5,
          ),
        ),
      );

  // ── Snackbar ─────────────────────────────────────────────────────────────
  void _snack(String msg, {bool green = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.sora(color: Colors.white)),
        backgroundColor: green ? _green : _red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ── Save button ───────────────────────────────────────────────────────────
  Widget _saveButton(String label, VoidCallback onPressed, {Color color = _orange}) =>
      SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 0,
          ),
          child: Text(
            label,
            style: GoogleFonts.sora(fontWeight: FontWeight.w700, fontSize: 15),
          ),
        ),
      );

  // ── Autocomplete field ───────────────────────────────────────────────────
  Widget _autoField({
    required TextEditingController ctrl,
    required FocusNode fn,
    required String label,
    required IconData icon,
    required List<String> options,
    bool bold = false,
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
            constraints: const BoxConstraints(maxHeight: 220),
            child: ListView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: opts.length,
              itemBuilder: (_, i) {
                final o = opts.elementAt(i);
                return ListTile(
                  dense: true,
                  title: Text(o, style: GoogleFonts.sora(fontSize: 14, color: _textPrimary)),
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
        style: GoogleFonts.sora(
          color: _textPrimary,
          fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
        ),
        decoration: _field(label, icon: icon).copyWith(
          suffixIcon: const Icon(Icons.arrow_drop_down, color: _textSecondary),
        ),
      ),
    );
  }

  // =========================================================================
  // initState
  // =========================================================================
  @override
  void initState() {
    super.initState();

    final d = widget.userData;
    final role = _s(d['role']);
    _isEmployer = role == 'employer';

    _tabController = TabController(
      length: _isEmployer ? 4 : 3,
      vsync: this,
    );

    // Tab A
    final firstName = _s(d['firstName']);
    final nickname = _s(d['nickname']);
    _firstNameCtrl.text = firstName.isNotEmpty ? firstName : nickname;
    _lastNameCtrl.text = _s(d['surname'] ?? d['lastName']);
    _jobCtrl.text = _s(d['job']);
    _cityCtrl.text = _s(d['city']);
    _ageCtrl.text = d['age']?.toString() ?? '';
    _countryCtrl.text = _s(d['country']);
    final gv = _s(d['gender']);
    _gender = gv.isEmpty ? null : gv;
    final langs = d['languages'];
    if (langs is List) {
      _selectedLanguages = langs.map((e) => _s(e)).where((x) => x.isNotEmpty).toList();
    }
    final rawSkills = d['skills'];
    if (rawSkills is List) {
      _skills = rawSkills.map((e) => _s(e)).where((x) => x.isNotEmpty).toList();
    }

    // Tab B
    _experienceList = _asList(d['experience']);

    // Tab C
    _portfolioLinks = _asList(d['portfolioLinks']);

    // Tab D
    _companyNameCtrl.text = _s(d['companyName']);
    final companyData = d['company'];
    if (companyData is Map) {
      _companyIndustryCtrl.text = _s(companyData['industry']);
      _companyCityCtrl.text = _s(companyData['city']);
      _companyCountryCtrl.text = _s(companyData['country']);
      _companyWebsiteCtrl.text = _s(companyData['website']);
      _companyPhoneCtrl.text = _s(companyData['phone']);
      _companyDescCtrl.text = _s(companyData['description']);
      final sz = _s(companyData['size']);
      _companySize = sz.isEmpty ? null : sz;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _jobCtrl.dispose();
    _cityCtrl.dispose();
    _ageCtrl.dispose();
    _countryCtrl.dispose();
    _skillInputCtrl.dispose();
    _jobFn.dispose();
    _cityFn.dispose();
    _countryFn.dispose();
    _companyCityFn.dispose();
    _companyCountryFn.dispose();
    _expTitleCtrl.dispose();
    _expCompanyCtrl.dispose();
    _expLocationCtrl.dispose();
    _expDescCtrl.dispose();
    _companyNameCtrl.dispose();
    _companyIndustryCtrl.dispose();
    _companyCityCtrl.dispose();
    _companyCountryCtrl.dispose();
    _companyWebsiteCtrl.dispose();
    _companyPhoneCtrl.dispose();
    _companyDescCtrl.dispose();
    super.dispose();
  }

  // =========================================================================
  // Tab A – Βασικά Στοιχεία
  // =========================================================================
  Future<void> _saveBasic() async {
    await _repo.updateUser({
      'firstName': _firstNameCtrl.text.trim(),
      'nickname': _firstNameCtrl.text.trim(),
      'surname': _lastNameCtrl.text.trim(),
      'job': _jobCtrl.text.trim(),
      'city': _cityCtrl.text.trim(),
      'age': int.tryParse(_ageCtrl.text.trim()),
      'gender': _gender,
      'country': _countryCtrl.text.trim(),
      'languages': _selectedLanguages,
      'skills': _skills,
    });
    _snack('Αποθηκεύτηκε ✓');
  }

  void _showLanguagePicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final selected = _selectedLanguages.toSet();
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: _border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Επιλογή Γλωσσών',
                    style: GoogleFonts.sora(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: _textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: kLanguages.map((lang) {
                        final name = lang['name'] ?? '';
                        final flag = lang['flag'] ?? '';
                        final isChecked = selected.contains(name);
                        return CheckboxListTile(
                          value: isChecked,
                          activeColor: _orange,
                          onChanged: (v) {
                            setLocal(() {
                              if (v == true) {
                                selected.add(name);
                              } else {
                                selected.remove(name);
                              }
                            });
                          },
                          title: Row(
                            children: [
                              Text(flag, style: const TextStyle(fontSize: 18)),
                              const SizedBox(width: 8),
                              Text(
                                name,
                                style: GoogleFonts.sora(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() => _selectedLanguages = selected.toList());
                        Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _orange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text('OK', style: GoogleFonts.sora(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTabA() {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).padding.bottom + 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile photo placeholder
          Center(
            child: GestureDetector(
              onTap: () => _snack('Σύντομα διαθέσιμο', green: false),
              child: Stack(
                children: [
                  _buildAvatar(
                    _firstNameCtrl.text.isEmpty ? '?' : _firstNameCtrl.text,
                    size: 88,
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: _orange,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          _sectionTitle('ΒΑΣΙΚΑ ΣΤΟΙΧΕΙΑ'),
          TextFormField(
            controller: _firstNameCtrl,
            decoration: _field('Όνομα *', icon: Icons.person_outline),
            style: GoogleFonts.sora(fontWeight: FontWeight.w600, color: _textPrimary),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _lastNameCtrl,
            decoration: _field('Επώνυμο *', icon: Icons.person_outline),
            style: GoogleFonts.sora(fontWeight: FontWeight.w600, color: _textPrimary),
          ),
          const SizedBox(height: 12),
          _autoField(
            ctrl: _jobCtrl,
            fn: _jobFn,
            label: 'Επάγγελμα / Κλάδος *',
            icon: Icons.work_outline,
            options: kJobs,
            bold: true,
          ),
          const SizedBox(height: 12),
          _autoField(
            ctrl: _cityCtrl,
            fn: _cityFn,
            label: 'Πόλη',
            icon: Icons.location_city_outlined,
            options: kCitiesFlat,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _ageCtrl,
            keyboardType: TextInputType.number,
            decoration: _field('Ηλικία', icon: Icons.cake_outlined),
            style: GoogleFonts.sora(color: _textPrimary),
          ),
          const SizedBox(height: 12),

          // Gender dropdown
          DropdownButtonFormField<String>(
            value: _gender,
            isExpanded: true,
            decoration: _field('Φύλο', icon: Icons.wc),
            style: GoogleFonts.sora(color: _textPrimary, fontSize: 14),
            dropdownColor: _surface,
            items: const [
              DropdownMenuItem(value: 'male', child: Text('Άνδρας')),
              DropdownMenuItem(value: 'female', child: Text('Γυναίκα')),
              DropdownMenuItem(value: 'other', child: Text('Άλλο')),
            ],
            onChanged: (v) => setState(() => _gender = v),
          ),
          const SizedBox(height: 12),

          _autoField(
            ctrl: _countryCtrl,
            fn: _countryFn,
            label: 'Χώρα',
            icon: Icons.public,
            options: kCountries,
          ),

          // Languages
          _sectionTitle('ΓΛΩΣΣΕΣ'),
          if (_selectedLanguages.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _selectedLanguages.map((lang) {
                final entry = kLanguages.firstWhere(
                  (x) => x['name'] == lang,
                  orElse: () => {'name': lang, 'flag': ''},
                );
                final flag = entry['flag'] ?? '';
                return Chip(
                  label: Text(
                    '$flag $lang',
                    style: GoogleFonts.sora(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  backgroundColor: _orange.withOpacity(0.1),
                  side: const BorderSide(color: _orange),
                  deleteIcon: const Icon(Icons.close, size: 16, color: _orange),
                  onDeleted: () => setState(() => _selectedLanguages.remove(lang)),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
          ],
          OutlinedButton.icon(
            onPressed: _showLanguagePicker,
            icon: const Icon(Icons.add, size: 18, color: _orange),
            label: Text(
              'Προσθήκη γλώσσας',
              style: GoogleFonts.sora(color: _orange, fontWeight: FontWeight.w600),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: _orange),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),

          // Skills
          _sectionTitle('ΔΕΞΙΟΤΗΤΕΣ'),
          if (_skills.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _skills.map((skill) {
                return Chip(
                  label: Text(
                    skill,
                    style: GoogleFonts.sora(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  backgroundColor: _purple.withOpacity(0.08),
                  side: const BorderSide(color: _purple),
                  deleteIcon: const Icon(Icons.close, size: 16, color: _purple),
                  onDeleted: () => setState(() => _skills.remove(skill)),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
          ],
          TextFormField(
            controller: _skillInputCtrl,
            decoration: _field(
              'Προσθήκη δεξιότητας',
              icon: Icons.add_circle_outline,
              hint: 'π.χ. Figma, Excel… και πατήστε Enter',
            ),
            style: GoogleFonts.sora(color: _textPrimary),
            onFieldSubmitted: (v) {
              final trimmed = v.trim();
              if (trimmed.isNotEmpty && !_skills.contains(trimmed)) {
                setState(() => _skills.add(trimmed));
              }
              _skillInputCtrl.clear();
            },
          ),

          const SizedBox(height: 28),
          _saveButton('Αποθήκευση', _saveBasic),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // =========================================================================
  // Tab B – Προϋπηρεσία
  // =========================================================================
  Future<void> _saveExperience() async {
    if (_expTitleCtrl.text.trim().isEmpty || _expCompanyCtrl.text.trim().isEmpty) {
      _snack('Συμπλήρωσε Τίτλο και Εταιρεία', green: false);
      return;
    }
    final entry = {
      'title': _expTitleCtrl.text.trim(),
      'company': _expCompanyCtrl.text.trim(),
      'location': _expLocationCtrl.text.trim(),
      'workMode': _workMode,
      'isCurrent': _isCurrent,
      'fromMonth': _fromMonth,
      'fromYear': _fromYear,
      'toMonth': _isCurrent ? null : _toMonth,
      'toYear': _isCurrent ? null : _toYear,
      'description': _expDescCtrl.text.trim(),
    };

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'experience': FieldValue.arrayUnion([entry]),
    });
    setState(() {
      _experienceList.add(Map<String, dynamic>.from(entry));
      _expTitleCtrl.clear();
      _expCompanyCtrl.clear();
      _expLocationCtrl.clear();
      _expDescCtrl.clear();
      _workMode = 'Δια Ζώσης';
      _isCurrent = false;
      _fromMonth = null;
      _fromYear = null;
      _toMonth = null;
      _toYear = null;
    });
    _snack('Αποθηκεύτηκε ✓');
  }

  Future<void> _deleteExperience(int index) async {
    final entry = _experienceList[index];
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'experience': FieldValue.arrayRemove([entry]),
    });
    setState(() => _experienceList.removeAt(index));
  }

  Widget _buildTabB() {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).padding.bottom + 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('ΝΕΑ ΕΓΓΡΑΦΗ'),

          TextFormField(
            controller: _expTitleCtrl,
            decoration: _field('Τίτλος Επαγγέλματος *', icon: Icons.badge_outlined),
            style: GoogleFonts.sora(color: _textPrimary),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _expCompanyCtrl,
            decoration: _field('Εταιρεία *', icon: Icons.business_outlined),
            style: GoogleFonts.sora(color: _textPrimary),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _expLocationCtrl,
            decoration: _field('Τοποθεσία', icon: Icons.location_on_outlined),
            style: GoogleFonts.sora(color: _textPrimary),
          ),
          const SizedBox(height: 16),

          // Work mode chips
          Text(
            'Τρόπος εργασίας',
            style: GoogleFonts.sora(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ['Δια Ζώσης', 'Υβριδική', 'Εξ Αποστάσεως'].map((mode) {
              final selected = _workMode == mode;
              return ChoiceChip(
                label: Text(
                  mode,
                  style: GoogleFonts.sora(
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : _textPrimary,
                    fontSize: 13,
                  ),
                ),
                selected: selected,
                selectedColor: _orange,
                backgroundColor: _surface,
                side: BorderSide(color: selected ? _orange : _border),
                onSelected: (_) => setState(() => _workMode = mode),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),

          // Currently working switch
          Container(
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _border),
            ),
            child: SwitchListTile(
              value: _isCurrent,
              activeColor: _orange,
              onChanged: (v) => setState(() => _isCurrent = v),
              title: Text(
                'Εργάζομαι εδώ ακόμα',
                style: GoogleFonts.sora(fontWeight: FontWeight.w600, color: _textPrimary),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // From date
          Text(
            'Από',
            style: GoogleFonts.sora(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<String>(
                  value: _fromMonth,
                  isExpanded: true,
                  decoration: _field('Μήνας'),
                  style: GoogleFonts.sora(color: _textPrimary, fontSize: 14),
                  dropdownColor: _surface,
                  items: _months
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) => setState(() => _fromMonth = v),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<int>(
                  value: _fromYear,
                  isExpanded: true,
                  decoration: _field('Έτος'),
                  style: GoogleFonts.sora(color: _textPrimary, fontSize: 14),
                  dropdownColor: _surface,
                  items: _years
                      .map((y) => DropdownMenuItem(value: y, child: Text(y.toString())))
                      .toList(),
                  onChanged: (v) => setState(() => _fromYear = v),
                ),
              ),
            ],
          ),

          // To date (hidden if current)
          if (!_isCurrent) ...[
            const SizedBox(height: 16),
            Text(
              'Έως',
              style: GoogleFonts.sora(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    value: _toMonth,
                    isExpanded: true,
                    decoration: _field('Μήνας'),
                    style: GoogleFonts.sora(color: _textPrimary, fontSize: 14),
                    dropdownColor: _surface,
                    items: _months
                        .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                        .toList(),
                    onChanged: (v) => setState(() => _toMonth = v),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _toYear,
                    isExpanded: true,
                    decoration: _field('Έτος'),
                    style: GoogleFonts.sora(color: _textPrimary, fontSize: 14),
                    dropdownColor: _surface,
                    items: _years
                        .map((y) => DropdownMenuItem(value: y, child: Text(y.toString())))
                        .toList(),
                    onChanged: (v) => setState(() => _toYear = v),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 12),
          TextFormField(
            controller: _expDescCtrl,
            maxLines: 4,
            decoration: _field('Περιγραφή', icon: Icons.description_outlined),
            style: GoogleFonts.sora(color: _textPrimary),
          ),

          const SizedBox(height: 20),
          _saveButton('Αποθήκευση Εργασίας →', _saveExperience),

          // Existing experience list
          if (_experienceList.isNotEmpty) ...[
            _sectionTitle('ΕΜΠΕΙΡΙΑ'),
            ..._experienceList.asMap().entries.map((entry) {
              final i = entry.key;
              final exp = entry.value;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _s(exp['title']),
                            style: GoogleFonts.sora(
                              fontWeight: FontWeight.w700,
                              color: _textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _s(exp['company']),
                            style: GoogleFonts.sora(
                              fontSize: 13,
                              color: _textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: _red, size: 20),
                      onPressed: () => _deleteExperience(i),
                      tooltip: 'Διαγραφή',
                    ),
                  ],
                ),
              );
            }),
          ],

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // =========================================================================
  // Tab C – Βιογραφικό & Portfolio
  // =========================================================================
  Future<void> _addPortfolioLink(String type, String url) async {
    if (url.trim().isEmpty) return;
    final entry = {'type': type, 'url': url.trim()};
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'portfolioLinks': FieldValue.arrayUnion([entry]),
    });
    setState(() => _portfolioLinks.add(Map<String, dynamic>.from(entry)));
    _snack('Αποθηκεύτηκε ✓');
  }

  Future<void> _deletePortfolioLink(int index) async {
    final entry = _portfolioLinks[index];
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'portfolioLinks': FieldValue.arrayRemove([entry]),
    });
    setState(() => _portfolioLinks.removeAt(index));
  }

  void _showAddLinkDialog() {
    String selectedType = _linkTypes.first;
    final urlCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return AlertDialog(
              backgroundColor: _bg,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text(
                'Προσθήκη Link',
                style: GoogleFonts.sora(fontWeight: FontWeight.w700, color: _textPrimary),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: selectedType,
                    isExpanded: true,
                    decoration: _field('Τύπος'),
                    style: GoogleFonts.sora(color: _textPrimary, fontSize: 14),
                    dropdownColor: _surface,
                    items: _linkTypes
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (v) => setLocal(() => selectedType = v ?? selectedType),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: urlCtrl,
                    decoration: _field('URL', icon: Icons.link, hint: 'https://…'),
                    style: GoogleFonts.sora(color: _textPrimary),
                    keyboardType: TextInputType.url,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    'Ακύρωση',
                    style: GoogleFonts.sora(color: _textSecondary),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _addPortfolioLink(selectedType, urlCtrl.text);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(
                    'Αποθήκευση',
                    style: GoogleFonts.sora(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildTabC() {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).padding.bottom + 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // CV upload card
          GestureDetector(
            onTap: () => _snack('Σύντομα διαθέσιμο', green: false),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _border, width: 2),
              ),
              child: Column(
                children: [
                  const Icon(Icons.cloud_upload_outlined, size: 48, color: _orange),
                  const SizedBox(height: 12),
                  Text(
                    'Ανέβασε το CV σου',
                    style: GoogleFonts.sora(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: _textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'PDF/DOC έως 5MB',
                    style: GoogleFonts.sora(fontSize: 13, color: _textSecondary),
                  ),
                ],
              ),
            ),
          ),

          // Portfolio links
          _sectionTitle('PORTFOLIO LINKS'),
          if (_portfolioLinks.isEmpty) ...[
            Text(
              'Δεν έχεις προσθέσει links ακόμα.',
              style: GoogleFonts.sora(fontSize: 14, color: _textSecondary),
            ),
            const SizedBox(height: 12),
          ] else ...[
            ..._portfolioLinks.asMap().entries.map((entry) {
              final i = entry.key;
              final link = entry.value;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.language, color: _orange, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _s(link['type']),
                            style: GoogleFonts.sora(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: _textPrimary,
                            ),
                          ),
                          Text(
                            _s(link['url']),
                            style: GoogleFonts.sora(fontSize: 12, color: _textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: _red, size: 20),
                      onPressed: () => _deletePortfolioLink(i),
                      tooltip: 'Διαγραφή',
                    ),
                  ],
                ),
              );
            }),
          ],

          TextButton.icon(
            onPressed: _showAddLinkDialog,
            icon: const Icon(Icons.add, color: _orange),
            label: Text(
              'Προσθήκη link +',
              style: GoogleFonts.sora(color: _orange, fontWeight: FontWeight.w700),
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // =========================================================================
  // Tab D – Στοιχεία Εταιρίας (employer only)
  // =========================================================================
  Future<void> _saveCompany() async {
    await _repo.updateUser({
      'companyName': _companyNameCtrl.text.trim(),
      'company': {
        'industry': _companyIndustryCtrl.text.trim(),
        'city': _companyCityCtrl.text.trim(),
        'country': _companyCountryCtrl.text.trim(),
        'website': _companyWebsiteCtrl.text.trim(),
        'phone': _companyPhoneCtrl.text.trim(),
        'size': _companySize,
        'description': _companyDescCtrl.text.trim(),
      },
    });
    _snack('Αποθηκεύτηκε ✓');
  }

  Widget _buildTabD() {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).padding.bottom + 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo placeholder
          Center(
            child: GestureDetector(
              onTap: () => _snack('Σύντομα διαθέσιμο', green: false),
              child: Stack(
                children: [
                  _buildAvatar(
                    _companyNameCtrl.text.isEmpty ? '?' : _companyNameCtrl.text,
                    size: 88,
                    forceColor: _purple,
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: _purple,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          _sectionTitle('ΣΤΟΙΧΕΙΑ ΕΤΑΙΡΙΑΣ'),
          TextFormField(
            controller: _companyNameCtrl,
            decoration: _field('Επωνυμία *', icon: Icons.business_outlined),
            style: GoogleFonts.sora(fontWeight: FontWeight.w600, color: _textPrimary),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _companyIndustryCtrl,
            decoration: _field('Κλάδος', icon: Icons.category_outlined),
            style: GoogleFonts.sora(color: _textPrimary),
          ),
          const SizedBox(height: 12),
          _autoField(
            ctrl: _companyCityCtrl,
            fn: _companyCityFn,
            label: 'Πόλη',
            icon: Icons.location_city_outlined,
            options: kCitiesFlat,
          ),
          const SizedBox(height: 12),
          _autoField(
            ctrl: _companyCountryCtrl,
            fn: _companyCountryFn,
            label: 'Χώρα',
            icon: Icons.public,
            options: kCountries,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _companyWebsiteCtrl,
            decoration: _field('Website', icon: Icons.language, hint: 'https://…'),
            style: GoogleFonts.sora(color: _textPrimary),
            keyboardType: TextInputType.url,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _companyPhoneCtrl,
            decoration: _field('Τηλέφωνο', icon: Icons.phone_outlined),
            style: GoogleFonts.sora(color: _textPrimary),
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            value: _companySize,
            isExpanded: true,
            decoration: _field('Μέγεθος εταιρίας', icon: Icons.people_outline),
            style: GoogleFonts.sora(color: _textPrimary, fontSize: 14),
            dropdownColor: _surface,
            items: _companySizes
                .map((s) => DropdownMenuItem(value: s, child: Text('$s εργαζόμενοι')))
                .toList(),
            onChanged: (v) => setState(() => _companySize = v),
          ),
          const SizedBox(height: 12),

          TextFormField(
            controller: _companyDescCtrl,
            maxLines: 4,
            decoration: _field('Περιγραφή', icon: Icons.description_outlined),
            style: GoogleFonts.sora(color: _textPrimary),
          ),

          const SizedBox(height: 28),
          _saveButton('Αποθήκευση', _saveCompany, color: _purple),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // =========================================================================
  // build
  // =========================================================================
  @override
  Widget build(BuildContext context) {
    final tabs = <Tab>[
      const Tab(text: 'Βασικά'),
      const Tab(text: 'Προϋπηρεσία'),
      const Tab(text: 'Portfolio'),
      if (_isEmployer) const Tab(text: 'Εταιρία'),
    ];

    final tabViews = <Widget>[
      _buildTabA(),
      _buildTabB(),
      _buildTabC(),
      if (_isEmployer) _buildTabD(),
    ];

    return DefaultTabController(
      length: _isEmployer ? 4 : 3,
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _surface,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: _textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Επεξεργασία Προφίλ',
            style: GoogleFonts.sora(
              fontWeight: FontWeight.w700,
              fontSize: 17,
              color: _textPrimary,
            ),
          ),
          bottom: TabBar(
            controller: _tabController,
            tabs: tabs,
            labelColor: _orange,
            unselectedLabelColor: _textSecondary,
            indicatorColor: _orange,
            indicatorWeight: 2.5,
            labelStyle: GoogleFonts.sora(fontWeight: FontWeight.w700, fontSize: 13),
            unselectedLabelStyle:
                GoogleFonts.sora(fontWeight: FontWeight.w500, fontSize: 13),
            isScrollable: _isEmployer,
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: tabViews,
        ),
      ),
    );
  }
}
