import 'package:flutter/material.dart';
import 'package:ergasiagr/services/local/local_auth_service.dart';
import 'package:ergasiagr/services/local/local_store.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ergasiagr/app/theme.dart';

class CvScreen extends StatefulWidget {
  const CvScreen({super.key, required this.initialData});
  final Map<String, dynamic> initialData;

  @override
  State<CvScreen> createState() => _CvScreenState();
}

class _CvScreenState extends State<CvScreen> {
  late final TextEditingController _bioCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _linkedinCtrl;
  late final TextEditingController _portfolioCtrl;
  late final TextEditingController _skillCtrl;
  late List<String> _skills;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Top-level fields take priority; fall back to the legacy 'cv' sub-map
    // for data that was written by an older version of this screen.
    final rawCv = widget.initialData['cv'];
    final cv = (rawCv is Map) ? Map<String, dynamic>.from(rawCv) : <String, dynamic>{};
    final data = widget.initialData;
    final rawBio = data['bio'];
    final cvRawBio = cv['bio'];
    _bioCtrl = TextEditingController(
        text: rawBio is String ? rawBio : (cvRawBio is String ? cvRawBio : ''));
    final rawPhone = data['phone'];
    final cvRawPhone = cv['phone'];
    _phoneCtrl = TextEditingController(
        text: rawPhone is String ? rawPhone : (cvRawPhone is String ? cvRawPhone : ''));
    final rawLinkedin = data['linkedin'];
    final cvRawLinkedin = cv['linkedin'];
    _linkedinCtrl = TextEditingController(
        text: rawLinkedin is String ? rawLinkedin : (cvRawLinkedin is String ? cvRawLinkedin : ''));
    final rawPortfolio = data['portfolio'];
    final portfolioStr = rawPortfolio is String ? rawPortfolio : '';
    final rawCvPortfolio = cv['portfolio'];
    final cvPortfolioStr = rawCvPortfolio is String ? rawCvPortfolio : '';
    _portfolioCtrl = TextEditingController(
        text: portfolioStr.isNotEmpty ? portfolioStr : cvPortfolioStr);
    _skillCtrl = TextEditingController();
    _skills = List<String>.from(
        ((data['skills'] ?? cv['skills']) as List?)?.cast<String>() ?? []);
  }

  @override
  void dispose() {
    _bioCtrl.dispose();
    _phoneCtrl.dispose();
    _linkedinCtrl.dispose();
    _portfolioCtrl.dispose();
    _skillCtrl.dispose();
    super.dispose();
  }

  void _addSkill() {
    final s = _skillCtrl.text.trim();
    if (s.isEmpty || _skills.contains(s)) return;
    setState(() {
      _skills.add(s);
      _skillCtrl.clear();
    });
  }

  Future<void> _save() async {
    final uid = LocalAuthService.instance.currentUser?.uid;
    if (uid == null) return;
    setState(() => _saving = true);
    // Save fields at the top level of the user document so that profile_screen
    // (which reads bio, phone, linkedin, portfolio, skills directly) always
    // sees the latest values.
    await LocalStore.instance.set('users', uid, {
      'bio': _bioCtrl.text.trim(),
      'phone': _phoneCtrl.text.trim(),
      'linkedin': _linkedinCtrl.text.trim(),
      'portfolio': _portfolioCtrl.text.trim(),
      'skills': _skills,
    }, merge: true);
    if (mounted) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Το βιογραφικό αποθηκεύτηκε!')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Βιογραφικό',
          style: GoogleFonts.sora(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.text),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Text('Αποθήκευση',
                      style: GoogleFonts.dmSans(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          _sectionTitle('Σχετικά με εμένα'),
          const SizedBox(height: 8),
          _textField(
            ctrl: _bioCtrl,
            hint: 'Γράψε 2-3 προτάσεις για τον εαυτό σου...',
            maxLines: 4,
          ),

          const SizedBox(height: 20),
          _sectionTitle('Δεξιότητες'),
          const SizedBox(height: 8),
          // Skill chips
          if (_skills.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _skills
                  .map((s) => Chip(
                        label: Text(s,
                            style: GoogleFonts.dmSans(
                                fontSize: 12,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500)),
                        backgroundColor: AppColors.accent2,
                        side: BorderSide.none,
                        deleteIcon: const Icon(Icons.close, size: 14),
                        deleteIconColor: AppColors.sub,
                        onDeleted: () =>
                            setState(() => _skills.remove(s)),
                        materialTapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 0),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 10),
          ],
          // Add skill row
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _skillCtrl,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _addSkill(),
                  decoration: InputDecoration(
                    hintText: 'π.χ. Flutter, Excel, Λογιστική...',
                    hintStyle: GoogleFonts.dmSans(
                        fontSize: 13, color: AppColors.sub),
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide:
                          const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide:
                          const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide:
                          const BorderSide(color: AppColors.primary),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _addSkill,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.add,
                      color: Colors.white, size: 20),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),
          _sectionTitle('Στοιχεία επικοινωνίας'),
          const SizedBox(height: 8),
          _textField(
            ctrl: _phoneCtrl,
            hint: 'Τηλέφωνο (π.χ. +30 6900 000000)',
            keyboardType: TextInputType.phone,
            prefixIcon: Icons.phone_outlined,
          ),
          const SizedBox(height: 10),
          _textField(
            ctrl: _linkedinCtrl,
            hint: 'LinkedIn URL',
            keyboardType: TextInputType.url,
            prefixIcon: Icons.link,
          ),
          const SizedBox(height: 10),
          _textField(
            ctrl: _portfolioCtrl,
            hint: 'Portfolio / Website URL',
            keyboardType: TextInputType.url,
            prefixIcon: Icons.language_outlined,
          ),

          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: _saving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text('Αποθήκευση',
                      style: GoogleFonts.dmSans(
                          fontSize: 15, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) => Text(
        text,
        style: GoogleFonts.sora(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.text),
      );

  Widget _textField({
    required TextEditingController ctrl,
    required String hint,
    int maxLines = 1,
    TextInputType? keyboardType,
    IconData? prefixIcon,
  }) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle:
            GoogleFonts.dmSans(fontSize: 13, color: AppColors.sub),
        filled: true,
        fillColor: AppColors.surface,
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, size: 18, color: AppColors.sub)
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }
}
