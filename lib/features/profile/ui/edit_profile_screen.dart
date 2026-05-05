import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mixalis_app/features/profile/data/user_repo.dart';
import 'package:mixalis_app/l10n/app_localizations.dart';
import 'package:mixalis_app/core/widgets/job_search_picker.dart';
import 'package:mixalis_app/core/utils/locale_utils.dart';
import 'package:mixalis_app/core/constants/cities.dart';
import 'package:mixalis_app/core/constants/job_specialties.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const EditProfileScreen({super.key, required this.userData});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _LanguageTile extends StatelessWidget {
  final String flag;
  final String name;
  final bool checked;
  final bool disabled;
  final ValueChanged<bool?> onChanged;

  const _LanguageTile({
    required this.flag,
    required this.name,
    required this.checked,
    required this.disabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return CheckboxListTile(
      value: checked,
      onChanged: disabled ? null : onChanged,
      title: Row(
        children: [
          Text(flag, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          if (disabled && !checked)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(
                l10n.maxShort,
                style: const TextStyle(fontSize: 11, color: Colors.black45),
              ),
            ),
        ],
      ),
    );
  }
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _repo = UserRepo();
  final _formKey = GlobalKey<FormState>();

  // ---- controllers ----
  late final TextEditingController _nickname;
  late final TextEditingController _age;

  late final TextEditingController _customJob;
  late final TextEditingController _customCountry;

  String? _workCityVal;
  String? _workCountry;

  late final TextEditingController _companyCtrl;
  bool _works = false;

  // ---- selections ----
  String? _selectedJob; // null | one of kJobs | _other
  String? _selectedSpecialty;
  final _customSpecialtyC = TextEditingController();
  String? _selectedCountry; // null | one of kCountries | _other
  String? _selectedResidence; // null | one of kCountries | _other
  String? _selectedCity;     // null | one of kCities
  String? _gender; // 'male' | 'female' | 'other'
  List<String> _languages = [];

  // ---- status mode (ONLY ONE) ----
  // none | private | openToWork | newInCityJobMarket | hiring
  String _statusMode = 'none';

  // ---- business owner ----
  bool _isBusinessOwner = false;

  // ✅ Past Jobs: max 3
  final List<Map<String, dynamic>> _pastJobs = [];

  static const String _other = '__other__';

  // ✅ Greek translations for countries
  static const Map<String, String> kCountriesEl = {
    'Greece': 'Ελλάδα',
    'Germany': 'Γερμανία',
    'United Kingdom': 'Ηνωμένο Βασίλειο',
    'United States': 'ΗΠΑ',
    'France': 'Γαλλία',
    'Italy': 'Ιταλία',
    'Spain': 'Ισπανία',
    'Portugal': 'Πορτογαλία',
    'Netherlands': 'Ολλανδία',
    'Belgium': 'Βέλγιο',
    'Switzerland': 'Ελβετία',
    'Austria': 'Αυστρία',
    'Sweden': 'Σουηδία',
    'Norway': 'Νορβηγία',
    'Denmark': 'Δανία',
    'Finland': 'Φινλανδία',
    'Ireland': 'Ιρλανδία',
    'Poland': 'Πολωνία',
    'Czechia': 'Τσεχία',
    'Slovakia': 'Σλοβακία',
    'Hungary': 'Ουγγαρία',
    'Romania': 'Ρουμανία',
    'Bulgaria': 'Βουλγαρία',
    'Serbia': 'Σερβία',
    'Croatia': 'Κροατία',
    'Slovenia': 'Σλοβενία',
    'Bosnia & Herzegovina': 'Βοσνία & Ερζεγοβίνη',
    'North Macedonia': 'Βόρεια Μακεδονία',
    'Albania': 'Αλβανία',
    'Turkey': 'Τουρκία',
    'Cyprus': 'Κύπρος',
    'Ukraine': 'Ουκρανία',
    'Georgia': 'Γεωργία',
    'Israel': 'Ισραήλ',
    'United Arab Emirates': 'Ηνωμένα Αραβικά Εμιράτα',
    'Saudi Arabia': 'Σαουδική Αραβία',
    'Qatar': 'Κατάρ',
    'Egypt': 'Αίγυπτος',
    'Morocco': 'Μαρόκο',
    'South Africa': 'Νότια Αφρική',
    'India': 'Ινδία',
    'China': 'Κίνα',
    'Japan': 'Ιαπωνία',
    'South Korea': 'Νότια Κορέα',
    'Thailand': 'Ταϊλάνδη',
    'Vietnam': 'Βιετνάμ',
    'Philippines': 'Φιλιππίνες',
    'Indonesia': 'Ινδονησία',
    'Malaysia': 'Μαλαισία',
    'Singapore': 'Σιγκαπούρη',
    'Australia': 'Αυστραλία',
    'New Zealand': 'Νέα Ζηλανδία',
    'Canada': 'Καναδάς',
    'Mexico': 'Μεξικό',
    'Brazil': 'Βραζιλία',
    'Argentina': 'Αργεντινή',
    'Chile': 'Χιλή',
  };

  // ✅ Countries
  static const List<String> kCountries = [
    'Greece',
    'Germany',
    'United Kingdom',
    'United States',
    'France',
    'Italy',
    'Spain',
    'Portugal',
    'Netherlands',
    'Belgium',
    'Switzerland',
    'Austria',
    'Sweden',
    'Norway',
    'Denmark',
    'Finland',
    'Ireland',
    'Poland',
    'Czechia',
    'Slovakia',
    'Hungary',
    'Romania',
    'Bulgaria',
    'Serbia',
    'Croatia',
    'Slovenia',
    'Bosnia & Herzegovina',
    'North Macedonia',
    'Albania',
    'Turkey',
    'Cyprus',
    'Ukraine',
    'Georgia',
    'Israel',
    'United Arab Emirates',
    'Saudi Arabia',
    'Qatar',
    'Egypt',
    'Morocco',
    'South Africa',
    'India',
    'China',
    'Japan',
    'South Korea',
    'Thailand',
    'Vietnam',
    'Philippines',
    'Indonesia',
    'Malaysia',
    'Singapore',
    'Australia',
    'New Zealand',
    'Canada',
    'Mexico',
    'Brazil',
    'Argentina',
    'Chile',
  ];

  // ✅ Jobs
  static const List<String> kJobs = [
    'Accountant',
    'Actor',
    'Architect',
    'Athlete',
    'Banker',
    'Barista',
    'Bartender',
    'Bus Driver',
    'Carpenter',
    'Chef',
    'Civil Engineer',
    'Cloud Engineer',
    'Construction Worker',
    'Consultant',
    'Cook',
    'Customer Support',
    'Cybersecurity Specialist',
    'Data Analyst',
    'Data Scientist',
    'Delivery Rider',
    'Dentist',
    'DevOps Engineer',
    'Doctor',
    'Drone Operator',
    'Electrician',
    'Entrepreneur',
    'Financial Analyst',
    'Fitness Coach',
    'Freelancer',
    'Gardener',
    'Graphic Designer',
    'HR Specialist',
    'Hotel Receptionist',
    'IT Support',
    'Journalist',
    'Lawyer',
    'Logistics Coordinator',
    'Marketing Specialist',
    'Mechanic',
    'Mobile Developer',
    'Musician',
    'Network Engineer',
    'Nurse',
    'Painter',
    'Personal Trainer',
    'Pharmacist',
    'Photographer',
    'Physiotherapist',
    'Plumber',
    'Product Manager',
    'Professor',
    'Project Manager',
    'Psychologist',
    'QA Tester',
    'Real Estate Agent',
    'Recruiter',
    'Sales Representative',
    'Social Media Manager',
    'Software Engineer',
    'Security',
    'Taxi Driver',
    'Teacher',
    'Tour Guide',
    'Train Driver',
    'Translator',
    'Truck Driver',
    'Tutor',
    'UI/UX Designer',
    'Veterinarian',
    'Videographer',
    'Waiter',
    'Warehouse Worker',
    'Web Developer',
    'Welder',
    'Writer',
  ];

  // ✅ Languages with flag
  static const List<Map<String, String>> kLanguages = [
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

  static const int kMaxLanguages = 5;

  // -------------------- helpers --------------------
  String s(dynamic v) => (v ?? '').toString().trim();

  String normKey(String v) =>
      v.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  Map<String, dynamic> asMap(dynamic v) {
    if (v is Map) return Map<String, dynamic>.from(v);
    return <String, dynamic>{};
  }

  List<Map<String, dynamic>> asListOfMap(dynamic v) {
    if (v is List) {
      return v
          .map(
            (e) =>
                e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{},
          )
          .where((m) => m.isNotEmpty)
          .toList();
    }
    return <Map<String, dynamic>>[];
  }

  String flagForLanguage(String langName) {
    final m = kLanguages.firstWhere(
      (x) => (x['name'] ?? '') == langName,
      orElse: () => const {'flag': ''},
    );
    return m['flag'] ?? '';
  }

  String _jobValueToSave() {
    final base = _selectedJob == _other
        ? _customJob.text
        : (_selectedJob ?? '');
    return base.trim();
  }

  String _countryValueToSave() {
    final base = _selectedCountry == _other
        ? _customCountry.text
        : (_selectedCountry ?? '');
    return base.trim();
  }

  String _specialtyToSave() {
    if (_selectedSpecialty == null) return '';
    if (_selectedSpecialty == _other) return _customSpecialtyC.text.trim();
    return _selectedSpecialty!;
  }

  String _residenceValueToSave() {
    return (_selectedResidence == _other ? '' : (_selectedResidence ?? ''))
        .trim();
  }

  String? _validateNickname(String? v) {
    final l10n = AppLocalizations.of(context)!;
    final t = (v ?? '').trim();
    if (t.isEmpty) return l10n.errNicknameRequired;
    if (t.length < 2) return l10n.errNicknameMin2;
    return null;
  }

  String? _validateAge(String? v) {
    final l10n = AppLocalizations.of(context)!;
    final t = (v ?? '').trim();
    if (t.isEmpty) return l10n.errAgeRequired;
    final n = int.tryParse(t);
    if (n == null) return l10n.errAgeMustBeNumber;
    if (n < 18) return l10n.errAge18plus;
    if (n > 99) return l10n.errAgeInvalid;
    return null;
  }

  void _loadStatusModeFrom(Map<String, dynamic> st) {
    final privacy = (st['privacy'] ?? 'open').toString();
    final openToWork = st['openToWork'] == true;
    final newInCity = st['newInCityJobMarket'] == true;
    final hiring = st['hiring'] == true;
    final openToopportunities = st['openToOpportunities'] == true;

    if (privacy == 'private') {
      _statusMode = 'private';
      return;
    }

    if (openToWork) {
      _statusMode = 'openToWork';
      return;
    }
    if (openToopportunities) {
      _statusMode = 'openToOpportunities';
      return;
    }
    if (newInCity) {
      _statusMode = 'newInCityJobMarket';
      return;
    }
    if (hiring) {
      _statusMode = 'hiring';
      return;
    }
    _statusMode = 'none';
  }

  Map<String, dynamic> _statusMapToSave() {
    final privacy = (_statusMode == 'private') ? 'private' : 'open';
    return {
      'privacy': privacy,
      'openToWork': _statusMode == 'openToWork',
      'newInCityJobMarket': _statusMode == 'newInCityJobMarket',
      'hiring': _statusMode == 'hiring',
      'openToOpportunities': _statusMode == 'openToOpportunities',
    };
  }

  InputDecoration _niceField(String label, {String? hint, IconData? icon}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon),
      filled: true,
      fillColor: Colors.white.withOpacity(0.95),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      labelStyle: TextStyle(
        color: Colors.black.withOpacity(0.65),
        fontWeight: FontWeight.w700,
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.black.withOpacity(0.12)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: Colors.blue.withOpacity(0.45),
          width: 1.6,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  // -------------------- Past jobs dialogs --------------------
  Future<void> _addOrEditPastJob({int? index}) async {
    final l10n = AppLocalizations.of(context)!;

    final existing = index == null
        ? <String, dynamic>{}
        : Map<String, dynamic>.from(_pastJobs[index]);

    final titleCtrl = TextEditingController(text: s(existing['title']));
    final sectorCtrl = TextEditingController(text: s(existing['sector']));
    final cityCtrl = TextEditingController(text: s(existing['city']));
    String? countryVal = s(existing['country']).isEmpty
        ? null
        : s(existing['country']);

    final isElDialog = Localizations.localeOf(context).languageCode == 'el';
    String cLabel(String c) => isElDialog ? (kCountriesEl[c] ?? c) : c;
    final countriesSorted = [...kCountries]
      ..sort((a, b) => cLabel(a).compareTo(cLabel(b)));

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          index == null ? l10n.pastJobAddTitle : l10n.pastJobEditTitle,
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: _niceField(
                  l10n.pastJobFieldTitle,
                  hint: l10n.pastJobHintTitle,
                  icon: Icons.badge_outlined,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: sectorCtrl,
                decoration: _niceField(
                  l10n.pastJobFieldSector,
                  hint: l10n.pastJobHintSector,
                  icon: Icons.category_outlined,
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String?>(
                initialValue: countryVal,
                isExpanded: true,
                decoration: _niceField(
                  l10n.pastJobFieldCountry,
                  icon: Icons.public,
                ).copyWith(isDense: true),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(l10n.selectCountry),
                  ),
                  ...countriesSorted.map(
                    (c) => DropdownMenuItem(value: c, child: Text(cLabel(c))),
                  ),
                ],
                onChanged: (v) => countryVal = v,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: cityCtrl,
                decoration: _niceField(
                  l10n.pastJobFieldCity,
                  hint: l10n.pastJobHintCity,
                  icon: Icons.location_city,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );

    if (ok != true) return;

    final item = <String, dynamic>{
      'title': titleCtrl.text.trim(),
      'sector': sectorCtrl.text.trim(),
      'country': (countryVal ?? '').trim(),
      'city': cityCtrl.text.trim(),
    };

    if ((item['title'] as String).isEmpty &&
        (item['sector'] as String).isEmpty) {
      return;
    }

    setState(() {
      if (index == null) {
        if (_pastJobs.length >= 3) return;
        _pastJobs.add(item);
      } else {
        _pastJobs[index] = item;
      }
    });
  }

  // -------------------- lifecycle --------------------
  @override
  void initState() {
    super.initState();

    // status
    final st = asMap(widget.userData['status']);
    _loadStatusModeFrom(st);

    // business owner
    _isBusinessOwner = widget.userData['isBusinessOwner'] == true;

    // controllers
    _nickname = TextEditingController(text: s(widget.userData['nickname']));
    _age = TextEditingController(
      text: widget.userData['age']?.toString() ?? '',
    );

    _customJob = TextEditingController();
    _customCountry = TextEditingController();

    // job/country selections
    final currentSpecialty = s(widget.userData['jobSpecialty']);
    final currentJob = s(widget.userData['job']);
    final currentCountry = s(widget.userData['country']);
    final currentResidence = s(widget.userData['residence']);

    if (currentJob.isEmpty) {
      _selectedJob = null;
    } else if (kJobs.contains(currentJob)) {
      _selectedJob = currentJob;
    } else {
      _selectedJob = _other;
      _customJob.text = currentJob;
    }

    // specialty init
    if (currentSpecialty.isNotEmpty) {
      final specs = kJobSpecialties[currentJob] ?? [];
      if (specs.contains(currentSpecialty)) {
        _selectedSpecialty = currentSpecialty;
      } else if (currentSpecialty.isNotEmpty) {
        _selectedSpecialty = _other;
        _customSpecialtyC.text = currentSpecialty;
      }
    }

    if (currentCountry.isEmpty) {
      _selectedCountry = null;
    } else if (kCountries.contains(currentCountry)) {
      _selectedCountry = currentCountry;
    } else {
      _selectedCountry = _other;
      _customCountry.text = currentCountry;
    }

    if (currentResidence.isEmpty) {
      _selectedResidence = null;
    } else if (kCountries.contains(currentResidence)) {
      _selectedResidence = currentResidence;
    } else {
      _selectedResidence = currentResidence;
    }

    final currentCity = s(widget.userData['city']);
    _selectedCity = currentCity.isEmpty ? null : currentCity;

    // gender / languages
    _gender = s(widget.userData['gender']).isEmpty
        ? null
        : s(widget.userData['gender']);

    final langs = widget.userData['languages'];
    if (langs is List) {
      _languages = langs
          .map((e) => s(e))
          .where((x) => x.isNotEmpty)
          .toSet()
          .toList();
    }

    // work
    final workMap = asMap(widget.userData['work']);
    final wc = s(workMap['country']);
    final workCity = s(workMap['city']);
    final company = s(workMap['company']);

    _workCountry = wc.isEmpty ? null : wc;
    _workCityVal = workCity.isEmpty ? null : workCity;

    _companyCtrl = TextEditingController(text: company);
    _works = company.isNotEmpty;

    // past jobs
    final pj = asListOfMap(widget.userData['pastJobs']);
    _pastJobs.addAll(pj.take(3));
  }

  @override
  void dispose() {
    _nickname.dispose();
    _age.dispose();
    _customJob.dispose();
    _customSpecialtyC.dispose();
    _customCountry.dispose();
    _companyCtrl.dispose();
    super.dispose();
  }

  // -------------------- languages picker --------------------
  Future<void> _pickLanguages() async {
    final l10n = AppLocalizations.of(context)!;
    final selected = _languages.toSet();

    final screenH = MediaQuery.of(context).size.height;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      constraints: BoxConstraints(maxHeight: screenH * 0.85),
      builder: (ctx) {
        final locale = Localizations.localeOf(context).languageCode;
        final langsSorted = [...kLanguages]
          ..sort((a, b) => LocaleUtils.language(a['name'] ?? '', locale)
              .compareTo(LocaleUtils.language(b['name'] ?? '', locale)));

        return SafeArea(
          top: false,
          child: StatefulBuilder(
            builder: (ctx, setLocal) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.languagesPickerTitle(
                              selected.length,
                              kMaxLanguages,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(
                              () => _languages = selected.toList()..sort(),
                            );
                            Navigator.pop(ctx);
                          },
                          child: Text(l10n.ok),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Flexible(
                      child: ListView(
                        shrinkWrap: true,
                        children: [
                          for (final lang in langsSorted)
                            _LanguageTile(
                              flag: lang['flag'] ?? '',
                              name: LocaleUtils.language(lang['name'] ?? '', locale),
                              checked: selected.contains(lang['name']),
                              disabled:
                                  !selected.contains(lang['name']) &&
                                  selected.length >= kMaxLanguages,
                              onChanged: (v) {
                                final name = lang['name'] ?? '';
                                setLocal(() {
                                  if (v == true) {
                                    if (selected.length >= kMaxLanguages) {
                                      return;
                                    }
                                    selected.add(name);
                                  } else {
                                    selected.remove(name);
                                  }
                                });
                              },
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  // -------------------- save --------------------
  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;

    if (!(_formKey.currentState?.validate() ?? false)) return;

    final nickname = _nickname.text.trim();
    final age = int.tryParse(_age.text.trim());

    final jobToSave = _jobValueToSave();
    final countryToSave = _countryValueToSave();

    if (jobToSave.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.errPickJob)));
      return;
    }
    if (countryToSave.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.errPickCountry)));
      return;
    }
    if (_selectedResidence == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.errPickResidence)));
      return;
    }
    if (_selectedCity == null || _selectedCity!.trim().isEmpty) {
      final _isElSave = Localizations.localeOf(context).languageCode == 'el';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_isElSave ? 'Επιλέξτε πόλη διαμονής' : 'Select city of residence'),
      ));
      return;
    }
    if (_gender == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.errPickGender)));
      return;
    }
    if (_languages.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.errPickLanguages)));
      return;
    }
    if (_works && _workCountry == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.errPickWorkCountry)));
      return;
    }

    // ✅ save work only if works==true
    final company = _works ? _companyCtrl.text.trim() : '';
    final workCountry = _works ? (_workCountry ?? '').trim() : '';
    final workCity = _works ? (_workCityVal ?? '') : '';

    await _repo.updateMyProfileEverywhere(nickname: nickname);

    await _repo.updateUser({
      'status': _statusMapToSave(),
      'isBusinessOwner': _isBusinessOwner,
      'nickname': nickname,
      'age': age,
      'job': jobToSave,
      'jobKey': normKey(jobToSave),
      'jobSpecialty': _specialtyToSave(),
      'country': countryToSave,
      'countryKey': normKey(countryToSave),
      'residence': _residenceValueToSave(),
      'city': _selectedCity ?? '',
      'gender': _gender,
      'languages': _languages,

      // 🧹 cleanup if old field exists
      'spokenLanguages': FieldValue.delete(),

      'work': {'country': workCountry, 'city': workCity, 'company': company},

      'pastJobs': _pastJobs.take(3).toList(),
    });

    if (!mounted) return;
    Navigator.pop(context);
  }

  // -------------------- UI --------------------
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final isEl = locale == 'el';
    String countryLabel(String c) => isEl ? (kCountriesEl[c] ?? c) : c;
    String cityLabel(String c) => LocaleUtils.city(c, locale);

    final countriesSorted = [...kCountries]
      ..sort((a, b) => countryLabel(a).compareTo(countryLabel(b)));
    String jobLabel(String j) => isEl ? (LocaleUtils.job(j, 'el')) : j;
    final jobsSorted = [...kJobs]
      ..sort((a, b) => jobLabel(a).compareTo(jobLabel(b)));

    final genderItems = <(String, String)>[
      ('male', l10n.genderMale),
      ('female', l10n.genderFemale),
      ('other', l10n.genderOther),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.editProfileTitle),
        actions: [TextButton(onPressed: _save, child: Text(l10n.saveUpper))],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const SizedBox(height: 8),
              TextFormField(
                controller: _nickname,
                validator: _validateNickname,
                style: const TextStyle(
                  color: Colors.black87,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
                decoration: _niceField(
                  'Όνομα / Όνομα χρήστη *',
                  icon: Icons.person,
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _age,
                keyboardType: TextInputType.number,
                validator: _validateAge,
                style: const TextStyle(fontWeight: FontWeight.w700),
                decoration: _niceField(
                  '${l10n.age} *',
                  icon: Icons.cake_outlined,
                ),
              ),

              const SizedBox(height: 16),
              const Divider(),

              JobSearchFormField(
                initialValue: _selectedJob,
                items: jobsSorted,
                labelBuilder: jobLabel,
                decoration: _niceField(
                  '${l10n.filterJob} *',
                  icon: Icons.work_outline,
                ).copyWith(isDense: true),
                includeOther: true,
                otherValue: _other,
                otherLabel: l10n.customJob,
                searchHint: isEl ? 'Αναζήτηση επαγγέλματος…' : 'Search job…',
                onChanged: (v) => setState(() {
                  _selectedJob = v;
                  _selectedSpecialty = null;
                  _customSpecialtyC.clear();
                }),
              ),
              if (_selectedJob == _other) ...[
                const SizedBox(height: 10),
                TextFormField(
                  controller: _customJob,
                  decoration: _niceField(
                    l10n.customJobHint,
                    hint: l10n.customJobHint,
                    icon: Icons.edit,
                  ),
                  validator: (v) {
                    if (_selectedJob != _other) return null;
                    if ((v ?? '').trim().isEmpty) return l10n.customJobRequired;
                    return null;
                  },
                ),
              ],

              // ── Specialty picker (only for jobs that have specialties) ──
              if (_selectedJob != null && _selectedJob != _other && jobHasSpecialties(_selectedJob!)) ...[
                const SizedBox(height: 10),
                JobSearchFormField(
                  key: ValueKey('specialty_$_selectedJob'),
                  initialValue: _selectedSpecialty,
                  items: kJobSpecialties[_selectedJob!]!,
                  labelBuilder: (s) => LocaleUtils.specialty(s, locale),
                  decoration: _niceField(
                    isEl ? 'Ειδικότητα' : 'Specialty',
                    icon: Icons.medical_services_outlined,
                  ).copyWith(isDense: true),
                  includeOther: true,
                  otherValue: _other,
                  otherLabel: isEl ? 'Άλλη ειδικότητα…' : 'Other specialty…',
                  searchHint: isEl ? 'Αναζήτηση ειδικότητας…' : 'Search specialty…',
                  onChanged: (v) => setState(() {
                    _selectedSpecialty = v;
                    _customSpecialtyC.clear();
                  }),
                ),
                if (_selectedSpecialty == _other) ...[
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _customSpecialtyC,
                    decoration: _niceField(
                      isEl ? 'Γράψε την ειδικότητά σου' : 'Enter your specialty',
                      icon: Icons.edit,
                    ),
                  ),
                ],
              ],

              const SizedBox(height: 12),

              JobSearchFormField(
                initialValue: _selectedCountry,
                items: countriesSorted,
                labelBuilder: countryLabel,
                decoration: _niceField(
                  '${l10n.country} *',
                  icon: Icons.public,
                ).copyWith(isDense: true),
                includeOther: true,
                otherValue: _other,
                otherLabel: l10n.otherDots,
                searchHint: isEl ? 'Αναζήτηση χώρας…' : 'Search country…',
                onChanged: (v) => setState(() => _selectedCountry = v),
              ),
              if (_selectedCountry == _other) ...[
                const SizedBox(height: 10),
                TextFormField(
                  controller: _customCountry,
                  decoration: _niceField(
                    l10n.customCountry,
                    hint: l10n.customCountryHint,
                    icon: Icons.edit,
                  ),
                  validator: (v) {
                    if (_selectedCountry != _other) return null;
                    if ((v ?? '').trim().isEmpty) {
                      return l10n.customCountryRequired;
                    }
                    return null;
                  },
                ),
              ],

              const SizedBox(height: 12),

              JobSearchFormField(
                initialValue: _selectedResidence,
                items: countriesSorted,
                labelBuilder: countryLabel,
                decoration: _niceField(
                  isEl ? 'Χώρα διαμονής *' : 'Country of residence *',
                  icon: Icons.home_outlined,
                ).copyWith(isDense: true),
                searchHint: isEl ? 'Αναζήτηση χώρας…' : 'Search country…',
                onChanged: (v) => setState(() {
                  _selectedResidence = v;
                  _selectedCity = null;
                }),
              ),

              const SizedBox(height: 12),

              // ── City picker (υποχρεωτική, φιλτραρισμένη από χώρα) ──
              Builder(builder: (ctx) {
                final citiesForCountry = _selectedResidence != null
                    ? (kCitiesByCountry[_selectedResidence] ?? kCities)
                    : kCities;
                final sorted = [...citiesForCountry]..sort();
                return JobSearchFormField(
                  key: ValueKey('res_city_$_selectedResidence'),
                  initialValue: _selectedCity,
                  items: sorted,
                  labelBuilder: cityLabel,
                  decoration: _niceField(
                    isEl ? 'Πόλη διαμονής *' : 'City of residence *',
                    icon: Icons.location_city_outlined,
                  ).copyWith(isDense: true),
                  searchHint: isEl ? 'Αναζήτηση πόλης…' : 'Search city…',
                  onChanged: (v) => setState(() => _selectedCity = v),
                  validator: (v) => v == null
                      ? (isEl ? 'Επιλέξτε πόλη' : 'Select city')
                      : null,
                );
              }),

              const SizedBox(height: 16),
              const Divider(),

              Text(
                '${l10n.statusPickOne} *',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),

              RadioListTile<String>(
                value: 'private',
                groupValue: _statusMode,
                onChanged: (v) => setState(() => _statusMode = v!),
                title: Text(l10n.statusPrivate),
                subtitle: Text(l10n.statusPrivateSubtitle),
              ),
              RadioListTile<String>(
                value: 'openToWork',
                groupValue: _statusMode,
                onChanged: (v) => setState(() => _statusMode = v!),
                title: Text(l10n.statusOpenToWork),
              ),
              RadioListTile<String>(
                value: 'openToOpportunities',
                groupValue: _statusMode,
                onChanged: (v) => setState(() => _statusMode = v!),
                title: Text(l10n.statusOpenToOpportunities),
              ),
              RadioListTile<String>(
                value: 'newInCityJobMarket',
                groupValue: _statusMode,
                onChanged: (v) => setState(() => _statusMode = v!),
                title: Text(l10n.statusNewInMarket),
              ),
              RadioListTile<String>(
                value: 'hiring',
                groupValue: _statusMode,
                onChanged: (v) => setState(() => _statusMode = v!),
                title: Text(l10n.statusHiring),
              ),

              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: _isBusinessOwner
                      ? const Color(0xFFFFF8E1)
                      : Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _isBusinessOwner
                        ? const Color(0xFFFFB300)
                        : Colors.black.withOpacity(0.12),
                    width: _isBusinessOwner ? 1.8 : 1.0,
                  ),
                ),
                child: SwitchListTile(
                  value: _isBusinessOwner,
                  onChanged: (v) => setState(() => _isBusinessOwner = v),
                  title: const Text(
                    '👑 Έχω επιχείρηση',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Εμφανίζεται ως badge στο προφίλ σου',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ),

              const SizedBox(height: 16),
              const Divider(),

              DropdownButtonFormField<String?>(
                initialValue: _gender,
                isExpanded: true,
                decoration: _niceField(
                  '${l10n.gender} *',
                  icon: Icons.wc,
                ).copyWith(isDense: true),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(l10n.selectGender),
                  ),
                  ...genderItems.map(
                    (g) => DropdownMenuItem<String?>(
                      value: g.$1,
                      child: Text(g.$2),
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => _gender = v),
              ),
              const SizedBox(height: 10),

              InkWell(
                onTap: _pickLanguages,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: _niceField(
                    '${l10n.spokenLanguages} *',
                    icon: Icons.language,
                  ).copyWith(isDense: true),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _languages.isEmpty
                              ? l10n.selectLanguages
                              : (_languages..sort())
                                    .map((l) {
                                      final f = flagForLanguage(l);
                                      final n = LocaleUtils.language(l, isEl ? 'el' : 'en');
                                      return f.isNotEmpty ? '$f $n' : n;
                                    })
                                    .join(', '),
                          maxLines: 5,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),
              const Divider(),

              Text(
                l10n.workSection,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),

              Text(
                isEl ? 'Εργάζεστε αυτή τη στιγμή;' : 'Are you currently working?',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  OutlinedButton(
                    onPressed: () => setState(() => _works = true),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: _works ? Colors.green : null,
                      foregroundColor: _works ? Colors.white : Colors.green,
                      side: const BorderSide(color: Colors.green),
                      minimumSize: const Size(80, 36),
                    ),
                    child: Text(isEl ? '✔ Ναι' : '✔ Yes'),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton(
                    onPressed: () => setState(() {
                      _works = false;
                      _companyCtrl.clear();
                      _workCityVal = null;
                      _workCountry = null;
                    }),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: !_works ? Colors.red : null,
                      foregroundColor: !_works ? Colors.white : Colors.red,
                      side: const BorderSide(color: Colors.red),
                      minimumSize: const Size(80, 36),
                    ),
                    child: Text(isEl ? '✖ Όχι' : '✖ No'),
                  ),
                ],
              ),
              if (!_works) ...[
                const SizedBox(height: 8),
                Text(
                  isEl ? '— Δεν εργάζεστε αυτή τη στιγμή' : '— Not currently working',
                  style: const TextStyle(color: Colors.black54, fontSize: 13),
                ),
              ],

              // ✅ SHOW WORK FIELDS ONLY IF WORKS == TRUE
              if (_works) ...[
                TextFormField(
                  controller: _companyCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: _niceField(
                    isEl ? 'Εταιρία' : 'Company',
                    hint: 'π.χ. Google, IKEA…',
                    icon: Icons.business,
                  ),
                  validator: (v) {
                    if (!_works) return null;
                    if ((v ?? '').trim().isEmpty) {
                      return l10n.errCompanyRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),

                JobSearchFormField(
                  initialValue: _workCountry,
                  items: countriesSorted,
                  labelBuilder: countryLabel,
                  decoration: _niceField(
                    l10n.workCountryOptional,
                    icon: Icons.public,
                  ).copyWith(isDense: true),
                  searchHint: isEl ? 'Αναζήτηση χώρας…' : 'Search country…',
                  onChanged: (v) => setState(() {
                    _workCountry = v;
                    _workCityVal = null;
                  }),
                ),
                const SizedBox(height: 10),

                Builder(builder: (ctx) {
                  final workCities = _workCountry != null
                      ? (kCitiesByCountry[_workCountry] ?? kCities)
                      : kCities;
                  return JobSearchFormField(
                    key: ValueKey('work_city_$_workCountry'),
                    initialValue: _workCityVal,
                    items: [...workCities]..sort(),
                    labelBuilder: (c) => c,
                    decoration: _niceField(
                      l10n.workCityOptional,
                      icon: Icons.location_city,
                    ).copyWith(isDense: true),
                    searchHint: isEl ? 'Αναζήτηση πόλης…' : 'Search city…',
                    onChanged: (v) => setState(() => _workCityVal = v),
                    validator: (v) {
                      if (!_works) return null;
                      if ((v ?? '').trim().isEmpty) {
                        return l10n.errWorkCityRequired;
                      }
                      return null;
                    },
                  );
                }),
                const SizedBox(height: 10),
              ],

              const SizedBox(height: 16),
              const Divider(),

              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.pastJobsTitle,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _pastJobs.length >= 3
                        ? null
                        : () => _addOrEditPastJob(),
                    child: Text(l10n.pastJobsAddCount(_pastJobs.length)),
                  ),
                ],
              ),

              if (_pastJobs.isEmpty)
                Text(
                  l10n.pastJobsEmpty,
                  style: TextStyle(color: Colors.black.withOpacity(0.6)),
                )
              else
                Column(
                  children: [
                    for (int i = 0; i < _pastJobs.length; i++)
                      Container(
                        margin: const EdgeInsets.only(top: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.black.withOpacity(0.12),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                [
                                  if (s(_pastJobs[i]['title']).isNotEmpty)
                                    s(_pastJobs[i]['title']),
                                  if (s(_pastJobs[i]['sector']).isNotEmpty)
                                    '(${s(_pastJobs[i]['sector'])})',
                                  if (s(_pastJobs[i]['city']).isNotEmpty)
                                    '• ${s(_pastJobs[i]['city'])}',
                                  if (s(_pastJobs[i]['country']).isNotEmpty)
                                    '• ${s(_pastJobs[i]['country'])}',
                                ].join(' '),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _addOrEditPastJob(index: i),
                              tooltip: l10n.edit,
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () =>
                                  setState(() => _pastJobs.removeAt(i)),
                              tooltip: l10n.delete,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),

              const SizedBox(height: 20),
              ElevatedButton(onPressed: _save, child: Text(l10n.save)),
            ],
          ),
        ),
      ),
    );
  }
}
