import 'package:flutter/material.dart';
import 'package:ergasiagr/core/constants/work_data.dart';
import 'package:ergasiagr/l10n/app_localizations.dart';
import 'package:ergasiagr/services/local/local_auth_service.dart';
import 'package:ergasiagr/services/local/local_store.dart';

class CreateJobPostScreen extends StatefulWidget {
  /// Αν περαστεί [doc], είμαστε σε λειτουργία επεξεργασίας.
  final LocalDocSnapshot? doc;

  const CreateJobPostScreen({super.key, this.doc});

  @override
  State<CreateJobPostScreen> createState() => _CreateJobPostScreenState();
}

class _CreateJobPostScreenState extends State<CreateJobPostScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _countryCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _jobTitleCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _salaryCtrl = TextEditingController();
  final _customSectorCtrl = TextEditingController();
  final _countryFn = FocusNode();
  final _cityFn = FocusNode();
  final _jobTitleFn = FocusNode();

  String _category = 'job'; // job | collaboration | task
  String _type = 'hiring'; // hiring | job_seek
  String? _sector; // sector (IT, Τουρισμός, etc.)
  String? _workMode; // null (optional) | remote | hybrid | onsite
  bool _loading = false;

  bool get _isEditing => widget.doc != null;

  String s(dynamic v) => (v ?? '').toString().trim();

  @override
  void initState() {
    super.initState();
    final d = widget.doc?.data();
    if (d != null) {
      _titleCtrl.text = s(d['title']);
      _descCtrl.text = s(d['description']);
      _countryCtrl.text = s(d['country']);
      _cityCtrl.text = s(d['city']);
      _jobTitleCtrl.text = s(d['jobTitle']);
      _companyCtrl.text = s(d['company']);
      _salaryCtrl.text = s(d['salary']);
      _category = s(d['category']).isNotEmpty ? s(d['category']) : 'job';
      _type = s(d['type']).isNotEmpty ? s(d['type']) : 'hiring';
      final sec = s(d['sector']);
      _sector = sec.isNotEmpty ? sec : null;
      final wm = s(d['workMode']);
      _workMode = wm.isNotEmpty ? wm : null;
    }
  }

  Future<String> _myNickname() async {
    final uid = LocalAuthService.instance.currentUser?.uid ?? '';
    final doc = await LocalStore.instance.get('users', uid);
    final data = doc.data() ?? {};
    final nick = s(data['nickname']);
    final name = s(data['name']);
    return nick.isNotEmpty ? nick : (name.isNotEmpty ? name : 'User');
  }

  static const List<String> kPostCategories = ['job', 'collaboration', 'task', 'mini_job'];

  String categoryLabel(String c) {
    switch (c) {
      case 'job':
        return '💼 Jobs';
      case 'collaboration':
        return '🤝 Συνεργασία';
      case 'task':
        return '✅ Tasks';
      case 'mini_job':
        return '⚡ Mini Jobs';
      default:
        return '—';
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);

    try {
      final uid = LocalAuthService.instance.currentUser?.uid ?? '';
      final company = _companyCtrl.text.trim();

      final effectiveSector = _sector == 'Άλλο'
          ? (_customSectorCtrl.text.trim().isNotEmpty ? _customSectorCtrl.text.trim() : 'Άλλο')
          : _sector;

      if (_isEditing) {
        // ---- EDIT mode ----
        final updates = <String, dynamic>{
          'type': _type,
          'title': _titleCtrl.text.trim(),
          'description': _descCtrl.text.trim(),
          if (_countryCtrl.text.trim().isNotEmpty) 'country': _countryCtrl.text.trim(),
          'city': _cityCtrl.text.trim(),
          'category': _category,
          if (effectiveSector != null) 'sector': effectiveSector,
          if (_jobTitleCtrl.text.trim().isNotEmpty) 'jobTitle': _jobTitleCtrl.text.trim(),
          if (_type == 'hiring') 'company': company,
          if (_salaryCtrl.text.trim().isNotEmpty) 'salary': _salaryCtrl.text.trim(),
        };
        await LocalStore.instance.update('job_posts', widget.doc!.id, updates);
      } else {
        // ---- CREATE mode ----
        final nickname = await _myNickname();

        final userDoc = await LocalStore.instance.get('users', uid);
        final userData = userDoc.data() ?? {};
        final loc = (userData['loc'] is Map) ? Map<String, dynamic>.from(userData['loc'] as Map) : null;

        final enteredCountry = _countryCtrl.text.trim();
        final fallbackCountry = s(userData['country']);
        final country = enteredCountry.isNotEmpty ? enteredCountry : fallbackCountry;

        final payload = <String, dynamic>{
          'createdBy': uid,
          'authorName': nickname,
          'type': _type,
          'title': _titleCtrl.text.trim(),
          'description': _descCtrl.text.trim(),
          'city': _cityCtrl.text.trim(),
          if (country.isNotEmpty) 'country': country,
          if (_jobTitleCtrl.text.trim().isNotEmpty) 'jobTitle': _jobTitleCtrl.text.trim(),
          'createdAt': DateTime.now().toIso8601String(),
          'expiresAt': DateTime.now().add(const Duration(days: 30)).toIso8601String(),
          'isActive': true,
          'category': _category,
          if (effectiveSector != null) 'sector': effectiveSector,
          if (_workMode != null) 'workMode': _workMode,
          if (_salaryCtrl.text.trim().isNotEmpty) 'salary': _salaryCtrl.text.trim(),
        };

        if (loc != null &&
            loc['lat'] is num &&
            loc['lng'] is num &&
            loc['geohash'] is String) {
          payload['loc'] = {
            'lat': (loc['lat'] as num).toDouble(),
            'lng': (loc['lng'] as num).toDouble(),
            'geohash': loc['geohash'],
          };
        }

        if (_type == 'hiring') {
          payload['company'] = company;
          payload['timerEnabled'] = true;
        }

        await LocalStore.instance.add('job_posts', payload);
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Σφάλμα: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _countryCtrl.dispose();
    _cityCtrl.dispose();
    _jobTitleCtrl.dispose();
    _companyCtrl.dispose();
    _salaryCtrl.dispose();
    _customSectorCtrl.dispose();
    _countryFn.dispose();
    _cityFn.dispose();
    _jobTitleFn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isHiring = _type == 'hiring';

    String categoryLabelL10n(String c) {
      switch (c) {
        case 'job': return l10n.jobCategoryJobs;
        case 'collaboration': return l10n.jobCategoryCollaboration;
        case 'task': return l10n.jobCategoryTasks;
        case 'mini_job': return l10n.jobCategoryMiniJobs;
        default: return l10n.dash;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Επεξεργασία Αγγελίας' : 'Νέα Αγγελία'),
        actions: [
          TextButton(
            onPressed: _loading ? null : _submit,
            child: Text(_isEditing ? l10n.saveUpper : 'ΔΗΜΟΣΙΕΥΣΗ'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
            padding: EdgeInsets.fromLTRB(
              16, 16, 16,
              MediaQuery.of(context).padding.bottom + 24,
            ),
            children: [
              DropdownButtonFormField<String>(
                initialValue: _category,
                items: kPostCategories
                    .map((c) => DropdownMenuItem(value: c, child: Text(categoryLabelL10n(c))))
                    .toList(),
                onChanged: (v) => setState(() => _category = v ?? 'job'),
                decoration: InputDecoration(
                  labelText: l10n.jobs,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                initialValue: _type,
                items: [
                  DropdownMenuItem(
                    value: 'hiring',
                    child: Text(l10n.jobTypeHiring),
                  ),
                  DropdownMenuItem(
                    value: 'job_seek',
                    child: Text(l10n.jobTypeJobSeeking),
                  ),
                ],
                onChanged: (v) {
                  final next = v ?? 'hiring';
                  setState(() => _type = next);
                  if (next != 'hiring') _companyCtrl.clear();
                },
                decoration: InputDecoration(
                  labelText: l10n.job,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _sector,
                items: [
                  const DropdownMenuItem(value: null, child: Text('— Χωρίς κατηγορία —')),
                  ...kSectors.map((s) => DropdownMenuItem(value: s, child: Text(s))),
                ],
                onChanged: (v) => setState(() {
                  _sector = v;
                  if (v != 'Άλλο') _customSectorCtrl.clear();
                }),
                decoration: const InputDecoration(
                  labelText: 'Κλάδος / Τομέας',
                  border: OutlineInputBorder(),
                ),
              ),
              if (_sector == 'Άλλο') ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _customSectorCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Προσαρμοσμένος κλάδος',
                    hintText: 'π.χ. Ναυτιλία, Βιοτεχνολογία...',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
              const SizedBox(height: 12),

              if (isHiring) ...[
                TextFormField(
                  controller: _companyCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: l10n.company,
                    hintText: l10n.companyHint,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.business),
                  ),
                  validator: (v) {
                    if (_type != 'hiring') return null;
                    if ((v ?? '').trim().isEmpty) return l10n.errCompanyRequired;
                    return null;
                  },
                ),
                const SizedBox(height: 12),
              ],

              TextFormField(
                controller: _titleCtrl,
                decoration: InputDecoration(
                  labelText: l10n.pastJobFieldTitle,
                  hintText: l10n.pastJobHintTitle,
                  border: const OutlineInputBorder(),
                ),
                validator: (v) {
                  if ((v ?? '').trim().isEmpty) return l10n.errNicknameRequired;
                  if (v!.trim().length < 3) return l10n.errNicknameMin2;
                  return null;
                },
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _descCtrl,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: l10n.pastJobFieldSector,
                  border: const OutlineInputBorder(),
                ),
                validator: (v) {
                  if ((v ?? '').trim().isEmpty) return l10n.errNicknameRequired;
                  if (v!.trim().length < 10) return 'Τουλάχιστον 10 χαρακτήρες';
                  return null;
                },
              ),
              const SizedBox(height: 12),

              _autoField(
                ctrl: _countryCtrl,
                fn: _countryFn,
                label: 'Χώρα',
                icon: Icons.public,
                options: kCountries,
              ),
              const SizedBox(height: 12),

              _autoField(
                ctrl: _cityCtrl,
                fn: _cityFn,
                label: 'Πόλη',
                icon: Icons.location_city_outlined,
                options: kCitiesFlat,
                validator: (v) => (v ?? '').trim().isEmpty ? l10n.errWorkCityRequired : null,
              ),
              const SizedBox(height: 12),

              _autoField(
                ctrl: _jobTitleCtrl,
                fn: _jobTitleFn,
                label: 'Επάγγελμα / Ειδικότητα',
                icon: Icons.work_outline,
                options: kJobs,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _salaryCtrl,
                decoration: InputDecoration(
                  labelText: 'Μισθός / Αμοιβή',
                  hintText: 'π.χ. €800/μήνα, €10/ώρα',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.euro_outlined),
                ),
              ),
              const SizedBox(height: 12),

              // Work mode (optional)
              DropdownButtonFormField<String?>(
                initialValue: _workMode,
                items: [
                  DropdownMenuItem(value: null, child: Text('— ${l10n.allNeut} —')),
                  DropdownMenuItem(value: 'remote', child: Text(l10n.workModeRemote)),
                  DropdownMenuItem(value: 'hybrid', child: Text(l10n.workModeHybrid)),
                  DropdownMenuItem(value: 'onsite', child: Text(l10n.workModeOnsite)),
                ],
                onChanged: (v) => setState(() => _workMode = v),
                decoration: InputDecoration(
                  labelText: l10n.workModeLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 18),

              ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: Text(_loading
                    ? l10n.saveUpper
                    : (_isEditing ? l10n.save : l10n.saveUpper)),
              ),
            ],
          ),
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
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}