import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CreateJobPostScreen extends StatefulWidget {
  const CreateJobPostScreen({super.key});

  @override
  State<CreateJobPostScreen> createState() => _CreateJobPostScreenState();
}

class _CreateJobPostScreenState extends State<CreateJobPostScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _companyCtrl = TextEditingController(); // ✅ NEW

  String _type = 'hiring'; // hiring | job_seek
  bool _loading = false;

  String s(dynamic v) => (v ?? '').toString().trim();

  Future<String> _myNickname() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return 'User';
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    final data = doc.data() ?? {};
    final nick = s(data['nickname']);
    return nick.isEmpty ? 'User' : nick;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      final nickname = await _myNickname();

      final company = _companyCtrl.text.trim();

      final payload = <String, dynamic>{
        'createdBy': uid,
        'authorName': nickname,
        'type': _type, // ✅ always lowercase

        'title': _titleCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'city': _cityCtrl.text.trim(),

        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
      };

      // ✅ μόνο αν είναι hiring αποθηκεύουμε εταιρία
      if (_type == 'hiring') {
        payload['company'] = company;
      }

      await FirebaseFirestore.instance.collection('job_posts').add(payload);

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _cityCtrl.dispose();
    _companyCtrl.dispose(); // ✅ NEW
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isHiring = _type == 'hiring';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Νέα αγγελία'),
        actions: [
          TextButton(
            onPressed: _loading ? null : _submit,
            child: const Text('POST'),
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
                initialValue: _type,
                items: const [
                  DropdownMenuItem(
                    value: 'hiring',
                    child: Text('📢 Hiring (ψάχνω προσωπικό)'),
                  ),
                  DropdownMenuItem(
                    value: 'job_seek',
                    child: Text('🔍 Job Seek (ψάχνω δουλειά)'),
                  ),
                ],
                onChanged: (v) {
                  final next = v ?? 'hiring';
                  setState(() => _type = next);

                  // ✅ αν αλλάξει σε job_seek, καθάρισε εταιρία
                  if (next != 'hiring') {
                    _companyCtrl.clear();
                  }
                },
                decoration: const InputDecoration(
                  labelText: 'Τύπος αγγελίας',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              // ✅ Εταιρία (μόνο στο hiring)
              if (isHiring) ...[
                TextFormField(
                  controller: _companyCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Εταιρία (π.χ. IKEA)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.business),
                  ),
                  validator: (v) {
                    if (_type != 'hiring') return null;
                    if ((v ?? '').trim().isEmpty) return 'Βάλε εταιρία';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
              ],

              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Τίτλος (π.χ. Barista)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Βάλε τίτλο' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _descCtrl,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Περιγραφή',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v ?? '').trim().length < 10 ? 'Γράψε πιο αναλυτικά' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _cityCtrl,
                decoration: const InputDecoration(
                  labelText: 'Πόλη (π.χ. Athens)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v ?? '').trim().isEmpty ? 'Βάλε πόλη' : null,
              ),
              const SizedBox(height: 18),

              ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: Text(_loading ? 'Ανεβαίνει...' : 'Δημοσίευση'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
