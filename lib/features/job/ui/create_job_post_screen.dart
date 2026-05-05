import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mixalis_app/l10n/app_localizations.dart';
import 'package:mixalis_app/services/participation_service.dart';

class CreateJobPostScreen extends StatefulWidget {
  /// Αν περαστεί [doc], είμαστε σε λειτουργία επεξεργασίας.
  final DocumentSnapshot<Map<String, dynamic>>? doc;

  const CreateJobPostScreen({super.key, this.doc});

  @override
  State<CreateJobPostScreen> createState() => _CreateJobPostScreenState();
}

class _CreateJobPostScreenState extends State<CreateJobPostScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();

  String _category = 'job'; // job | collaboration | task
  String _type = 'hiring'; // hiring | job_seek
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
      _cityCtrl.text = s(d['city']);
      _companyCtrl.text = s(d['company']);
      _category = s(d['category']).isNotEmpty ? s(d['category']) : 'job';
      _type = s(d['type']).isNotEmpty ? s(d['type']) : 'hiring';
      final wm = s(d['workMode']);
      _workMode = wm.isNotEmpty ? wm : null;
    }
  }

  Future<String> _myNickname() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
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
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final company = _companyCtrl.text.trim();

      if (_isEditing) {
        // ---- EDIT mode ----
        final updates = <String, dynamic>{
          'type': _type,
          'title': _titleCtrl.text.trim(),
          'description': _descCtrl.text.trim(),
          'city': _cityCtrl.text.trim(),
          'category': _category,
          if (_type == 'hiring') 'company': company,
        };
        await widget.doc!.reference.update(updates);
      } else {
        // ---- CREATE mode ----
        final nickname = await _myNickname();

        final userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
        final userData = userDoc.data() ?? {};
        final country = s(userData['country']);
        final loc = (userData['loc'] is Map) ? Map<String, dynamic>.from(userData['loc']) : null;

        final payload = <String, dynamic>{
          'createdBy': uid,
          'authorName': nickname,
          'type': _type,
          'title': _titleCtrl.text.trim(),
          'description': _descCtrl.text.trim(),
          'city': _cityCtrl.text.trim(),
          if (country.isNotEmpty) 'country': country,
          'createdAt': FieldValue.serverTimestamp(),
          'isActive': true,
          'category': _category,
          if (_workMode != null) 'workMode': _workMode,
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

        await FirebaseFirestore.instance.collection('job_posts').add(payload);
        await ParticipationService.onJobPostCreated(uid);
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _cityCtrl.dispose();
    _companyCtrl.dispose();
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
        title: Text(_isEditing ? l10n.saveUpper : l10n.newGeneric),
        actions: [
          TextButton(
            onPressed: _loading ? null : _submit,
            child: Text(_isEditing ? l10n.saveUpper : 'POST'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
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
                validator: (v) => (v ?? '').trim().isEmpty ? l10n.errNicknameRequired : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _descCtrl,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: l10n.pastJobFieldSector,
                  border: const OutlineInputBorder(),
                ),
                validator: (v) => (v ?? '').trim().length < 10 ? l10n.errNicknameMin2 : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _cityCtrl,
                decoration: InputDecoration(
                  labelText: l10n.pastJobFieldCity,
                  hintText: l10n.pastJobHintCity,
                  border: const OutlineInputBorder(),
                ),
                validator: (v) => (v ?? '').trim().isEmpty ? l10n.errWorkCityRequired : null,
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
      ),
    );
  }
}