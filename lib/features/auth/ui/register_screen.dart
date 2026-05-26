import 'dart:io';
import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../auth/data/auth_repo.dart';
import '../../../core/utils/validators.dart';
import '../../../services/locale/locale_controller.dart';
import '../../../core/widgets/job_search_picker.dart';
import '../../../app/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/constants/avatars.dart';
import '../../../core/constants/cities.dart';
import '../../../core/constants/job_specialties.dart';
import '../../../core/utils/locale_utils.dart';
import '../../profile/ui/privacy_policy_screen.dart';
import '../../profile/ui/terms_of_service_screen.dart';
import '../../../services/iubenda/iubenda_config.dart';
import 'verify_email_otp_screen.dart';

// ✅ πρέπει να είναι ΕΞΩ από το State class
class _DemoMsg {
  final String name;
  final String text;
  final bool me; // true = δεξιά bubble
  const _DemoMsg(this.name, this.text, this.me);
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _repo = AuthRepo();
  final _formKey = GlobalKey<FormState>();

  final _emailC = TextEditingController();
  final _passC = TextEditingController();
  final _pass2C = TextEditingController();
  final _nicknameC = TextEditingController();
  final _ageC = TextEditingController();

  final _customCountryC = TextEditingController();
  final _customJobC = TextEditingController();
  String? _selectedSpecialty;
  final _customSpecialtyC = TextEditingController();

  // Residence city (mandatory)
  String? _selectedResidenceCity;

  // Work section (optional)
  bool _works = false;
  String? _workCityVal;
  String? _workCountry;
  final _companyC = TextEditingController();

  // Avatar (mandatory)
  String? _selectedAvatar;

  bool _loading = false;
  String? _error;

  // GDPR consent — must be true before account creation is allowed.
  bool _acceptedTerms = false;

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

  static const String _other = '__other__';

  String? _selectedCountry;
  String? _selectedJob;
  String? _selectedResidence;
  String? _gender;
  List<String> _selectedLanguages = [];
  String _statusMode = 'openToWork';

  // ✅ Language selection (only on register)
  String _selectedLangCode = 'el';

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

  Map<String, dynamic> _statusMapToSave() {
    return {
      'privacy': _statusMode == 'private' ? 'private' : 'open',
      'openToWork': _statusMode == 'openToWork',
      'newInCityJobMarket': _statusMode == 'newInCityJobMarket',
      'hiring': _statusMode == 'hiring',
      'openToOpportunities': _statusMode == 'openToOpportunities',
    };
  }

  Future<void> _pickLanguages(AppLocalizations l10n) async {
    final selected = _selectedLanguages.toSet();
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
        final sorted = [...kLanguages]
          ..sort((a, b) => (a['name'] ?? '').compareTo(b['name'] ?? ''));
        return SafeArea(
          top: false,
          child: StatefulBuilder(
            builder: (ctx, setLocal) => Padding(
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
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(
                            () =>
                                _selectedLanguages = selected.toList()..sort(),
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
                        for (final lang in sorted)
                          CheckboxListTile(
                            value: selected.contains(lang['name']),
                            onChanged:
                                !selected.contains(lang['name']) &&
                                    selected.length >= kMaxLanguages
                                ? null
                                : (v) {
                                    setLocal(() {
                                      if (v == true) {
                                        if (selected.length < kMaxLanguages) {
                                          selected.add(lang['name']!);
                                        }
                                      } else {
                                        selected.remove(lang['name']);
                                      }
                                    });
                                  },
                            title: Row(
                              children: [
                                Text(
                                  lang['flag'] ?? '',
                                  style: const TextStyle(fontSize: 18),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  lang['name'] ?? '',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ---------- BIG ICONS ----------
  static const double _iconSize = 28;

  // ---------- TEXT HELPERS ----------
  bool get _isEl => _selectedLangCode == 'el';
  String t(String el, String en) => _isEl ? el : en;
  // ---------- WELCOME TEXT (EL/EN) ----------
  static const String _welcomeEl =
      'Καλώς ήρθες στο RePose!\n\n'
      'Κανείς δεν πρέπει να πηγαίνει “στα τυφλά” σε μια δουλειά. Στο RePose, ό,τι σε απασχολεί για μια εταιρεία — συνθήκες, ωράρια, περιβάλλον, απολαβές — κάποιος άλλος το έχει ήδη ζήσει και μπορεί να σε καθοδηγήσει. Είναι ένα ανώνυμο εργαλείο πρόληψης, που σε βοηθά να παίρνεις ασφαλείς αποφάσεις για την εργασία σου.\n\n'
      'Αν ήδη εργάζεσαι, μπορείς να μοιραστείς την εμπειρία σου και να βοηθήσεις άλλους — όπως άλλοι έχουν βοηθήσει εσένα. Μπορείς επίσης να δημιουργήσεις ευκαιρίες:\n'
      '• Αν η εταιρεία που εργάζεσαι ζητάει προσωπικό, μπορείς να ενημερώσεις την κοινότητα και να επωφεληθείς από αυτό.\n'
      '• Αν δεν ξέρεις κανέναν, μπορείς να βρεις κόσμο που μιλάει την ίδια γλώσσα με εσένα στην πόλη που είσαι.\n'
      '• Αν σταματήσεις ξαφνικά τη δουλειά σου, μπες στο RePose και βρες άμεσα νέες ευκαιρίες από τις τόσες διαθέσιμες.\n\n'
      'Η κοινότητα βασίζεται στην αμοιβαία βοήθεια, χωρίς να κρίνει εργοδότες ή να στοχοποιεί εταιρείες. Με σεβασμό, υπευθυνότητα και αντικειμενικότητα, το RePose αυξάνει τη διαφάνεια στην αγορά εργασίας και επιτρέπει σε κάθε χρήστη να κινηθεί με ασφάλεια.\n\n'
      'Μίλα με ομοεθνείς σου στην γλώσσα σου, ακόμα και αν δεν ξέρεις την τοπική γλώσσα. Το RePose φέρνει ανθρώπους μαζί, ώστε να μοιράζεστε εμπειρίες, πληροφορίες και ευκαιρίες, δημιουργώντας ένα ζωντανό δίκτυο εργασίας που λειτουργεί για όλους.';

  static const String _welcomeEn =
      'Welcome to RePose!\n\n'
      'No one should go “blind” into a job. In RePose, whatever concerns you about a company — working conditions, schedule, environment, pay — someone else has already experienced it and can guide you. It’s an anonymous prevention tool that helps you make safer decisions about your work.\n\n'
      'If you are already working, you can share your experience and help others — just like others helped you. You can also create opportunities:\n'
      '• If your company is hiring, you can inform the community and benefit from it.\n'
      '• If you don’t know anyone, you can find people who speak your language in the city you are in.\n'
      '• If you suddenly stop your job, open RePose and quickly find new opportunities from the many available.\n\n'
      'The community is based on mutual help, without judging employers or targeting companies. With respect, responsibility, and objectivity, RePose increases transparency in the job market and helps every user move forward safely.\n\n'
      'Talk with people from your country in your language, even if you don’t know the local language. RePose brings people together to share experiences, information, and opportunities, creating a living work network that works for everyone.';

  // ---------- DEMO CHAT (EL/EN) ----------
  static final List<_DemoMsg> _demoChatEl = [
    _DemoMsg(
      'Αλέξης',
      'Γεια! Είδα ότι έχεις την ελληνική σημαία, κι εγώ από Ελλάδα είμαι. Μόλις ήρθα στη χώρα και ψάχνω δουλειά στον τομέα σου. Μου είπαν για το RePose, ευτυχώς γιατί δεν μιλάω καλά τη γλώσσα. Μέσα από το RePose μπορώ να βρω και άλλους από Ελλάδα να μιλήσω και να μάθω πληροφορίες. Βλέπω ότι η εταιρεία που δουλεύεις ζητάει προσωπικό. Πώς είναι εκεί;',
      false,
    ),
    _DemoMsg(
      'Ελένη',
      'Γεια σου! Είναι καλή δουλειά, η ομάδα είναι φιλική και τα ωράρια σταθερά. Χαίρομαι που σε βλέπω εδώ! Μπορούμε να μιλήσουμε κι αν θέλεις, να σε φέρω σε επαφή για τη θέση. Θα σου πω και ό,τι χρειάζεσαι για να προσαρμοστείς.',
      true,
    ),
    _DemoMsg('Αλέξης', 'Σούπερ, ευχαριστώ πολύ!', false),
    _DemoMsg(
      'Ελένη',
      'Άλλο ένα πράγμα — αν θέλεις, μπορείς να φτιάξεις ένα βιογραφικό και να βάλεις και το όνομά μου επάνω. Έτσι, αν φέρουμε υποψήφιους σε συγκεκριμένες θέσεις στην εταιρεία, θα έχω όφελος μπόνους που δίνει η εταιρεία στους εργαζομένους.',
      true,
    ),
    _DemoMsg(
      'Αλέξης',
      'Πολύ καλό! Ναι φυσικά. Δηλαδή, και εγώ αν εργαστώ στην εταιρεία και βρω κάποιον, παίρνω και εγώ μπόνους;',
      false,
    ),
    _DemoMsg('Ελένη', 'Ναι, μα βέβαια!', true),
    _DemoMsg(
      'Αλέξης',
      'Τέλεια! Ευχαριστώ πολύ για όλες τις πληροφορίες.',
      false,
    ),
    _DemoMsg(
      'Ελένη',
      'Χαίρομαι! Και μιας και είσαι καινούριος εδώ, βρήκες σπίτι; Σε βολεύει η περιοχή;',
      true,
    ),
    _DemoMsg(
      'Αλέξης',
      'Κάπως ναι, ακόμα ψάχνω μικρά πράγματα. Η περιοχή είναι κοντά στη δουλειά, οπότε εντάξει.',
      false,
    ),
    _DemoMsg(
      'Ελένη',
      'Ωραία, χαίρομαι! Αν χρειαστείς κάτι άλλο για την προσαρμογή σου ή για δουλειά, στείλε μου μήνυμα όποτε θες.',
      true,
    ),
    _DemoMsg('Αλέξης', 'Σίγουρα, ευχαριστώ πολύ!', false),
  ];

  static final List<_DemoMsg> _demoChatEn = [
    _DemoMsg(
      'Alex',
      'Hi! I saw the Greek flag on your profile — I’m from Greece too. I just arrived in this country and I’m looking for a job in your field. Someone told me about RePose, and honestly it’s a relief because I don’t speak the language well. Through RePose I can find other Greeks to talk to and learn useful info. I also see your company is hiring. What’s it like there?',
      false,
    ),
    _DemoMsg(
      'Eleni',
      'Hi! It’s a good job — the team is friendly and the schedule is stable. I’m happy to see you here! We can talk, and if you want, I can connect you for the position. I’ll also help with anything you need to adjust.',
      true,
    ),
    _DemoMsg('Alex', 'Awesome, thank you so much!', false),
    _DemoMsg(
      'Eleni',
      'One more thing — if you want, you can create a CV and put my name on it. That way, if we bring candidates into specific roles at the company, I can receive the referral bonus the company gives employees.',
      true,
    ),
    _DemoMsg(
      'Alex',
      'That’s great! Sure. So if I start working there and later refer someone, I can get a bonus too?',
      false,
    ),
    _DemoMsg('Eleni', 'Yes, absolutely!', true),
    _DemoMsg('Alex', 'Perfect. Thanks a lot for all the information.', false),
    _DemoMsg(
      'Eleni',
      'Happy to help! And since you’re new here — have you found a place to live? Is the area convenient?',
      true,
    ),
    _DemoMsg(
      'Alex',
      'Kind of — I’m still sorting out some things. But the area is close to work, so it’s okay.',
      false,
    ),
    _DemoMsg(
      'Eleni',
      'Great! If you need anything else for settling in or for work, message me anytime.',
      true,
    ),
    _DemoMsg('Alex', 'Will do — thank you!', false),
  ];
  // ---------- DEMO CHAT (BUBBLES) ----------
  static final List<_DemoMsg> _demoChat = [
    _DemoMsg(
      'Αλέξης',
      'Γεια! Είδα ότι έχεις την ελληνική σημαία, κι εγώ από Ελλάδα είμαι. Μόλις ήρθα στη χώρα και ψάχνω δουλειά στον τομέα σου. Μου είπαν για το RePose, ευτυχώς γιατί δεν μιλάω καλά τη γλώσσα. Μέσα από το RePose μπορώ να βρω και άλλους από Ελλάδα να μιλήσω και να μάθω πληροφορίες. Βλέπω ότι η εταιρεία που δουλεύεις ζητάει προσωπικό. Πώς είναι εκεί;',
      false,
    ),
    _DemoMsg(
      'Ελένη',
      'Γεια σου! Είναι καλή δουλειά, η ομάδα είναι φιλική και τα ωράρια σταθερά. Χαίρομαι που σε βλέπω εδώ! Μπορούμε να μιλήσουμε κι αν θέλεις, να σε φέρω σε επαφή για τη θέση. Θα σου πω και ό,τι χρειάζεσαι για να προσαρμοστείς.',
      true,
    ),
    _DemoMsg('Αλέξης', 'Σούπερ, ευχαριστώ πολύ!', false),
    _DemoMsg(
      'Ελένη',
      'Άλλο ένα πράγμα — αν θέλεις, μπορείς να φτιάξεις ένα βιογραφικό και να βάλεις και το όνομά μου επάνω. Έτσι, αν φέρουμε υποψήφιους σε συγκεκριμένες θέσεις στην εταιρεία, θα έχω όφελος μπόνους που δίνει η εταιρεία στους εργαζομένους.',
      true,
    ),
    _DemoMsg(
      'Αλέξης',
      'Πολύ καλό! Ναι φυσικά. Δηλαδή, και εγώ αν εργαστώ στην εταιρεία και βρω κάποιον, παίρνω και εγώ μπόνους;',
      false,
    ),
    _DemoMsg('Ελένη', 'Ναι, μα βέβαια!', true),
    _DemoMsg(
      'Αλέξης',
      'Τέλεια! Ευχαριστώ πολύ για όλες τις πληροφορίες.',
      false,
    ),
    _DemoMsg(
      'Ελένη',
      'Χαίρομαι! Και μιας και είσαι καινούριος εδώ, βρήκες σπίτι; Σε βολεύει η περιοχή;',
      true,
    ),
    _DemoMsg(
      'Αλέξης',
      'Κάπως ναι, ακόμα ψάχνω μικρά πράγματα. Η περιοχή είναι κοντά στη δουλειά, οπότε εντάξει.',
      false,
    ),
    _DemoMsg(
      'Ελένη',
      'Ωραία, χαίρομαι! Αν χρειαστείς κάτι άλλο για την προσαρμογή σου ή για δουλειά, στείλε μου μήνυμα όποτε θες.',
      true,
    ),
    _DemoMsg('Αλέξης', 'Σίγουρα, ευχαριστώ πολύ!', false),
  ];

  Widget _chatBubble(_DemoMsg m) {
    final bg = m.me ? const Color(0xFF2E7D32) : const Color(0xFFECEFF1);
    final fg = m.me ? Colors.white : Colors.black87;

    return Align(
      alignment: m.me ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520),
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: m.me ? null : Border.all(color: Colors.black12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              m.name,
              style: TextStyle(
                color: fg.withOpacity(m.me ? 0.9 : 0.75),
                fontWeight: FontWeight.w800,
                fontSize: 12.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              m.text,
              style: TextStyle(color: fg, fontSize: 14.2, height: 1.32),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- INTRO DIALOG ----------
  void _showHowItWorksDialog() {
    final l10n = AppLocalizations.of(context)!;
    final isEl = _selectedLangCode == 'el';
    final welcomeBody = isEl ? _welcomeEl : _welcomeEn;
    final demoMsgs = isEl ? _demoChatEl : _demoChatEn;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.welcomeTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              welcomeBody,
                              style: const TextStyle(
                                fontSize: 14.5,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Divider(
                              color: Colors.black.withValues(alpha: 0.10),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.demoChatTitle,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.03),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: Colors.black12),
                              ),
                              child: Column(
                                children: demoMsgs.map(_chatBubble).toList(),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(l10n.continueBtn),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 6,
                top: 6,
                child: IconButton(
                  icon: const Icon(Icons.close, size: 30),
                  onPressed: () => Navigator.pop(ctx),
                  tooltip: l10n.closeBtn,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  InputDecoration _fieldDeco({
    required String label,
    required IconData icon,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, size: _iconSize),
      border: const OutlineInputBorder(),
      isDense: true,
    );
  }

  @override
  void initState() {
    super.initState();
    _genCaptcha();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Sync the picker's selected language with the locale the user is
      // actually viewing the app in, so the welcome dialog (and downstream
      // signup payload) doesn't fall back to the hardcoded 'el' default.
      final ctxLang = Localizations.localeOf(context).languageCode;
      if (_languages.containsKey(ctxLang) && ctxLang != _selectedLangCode) {
        setState(() => _selectedLangCode = ctxLang);
      }
      _showHowItWorksDialog();
    });
  }

  String _countryToSave() {
    if (_selectedCountry == _other) return _customCountryC.text.trim();
    return (_selectedCountry ?? '').trim();
  }

  String _jobToSave() {
    if (_selectedJob == _other) return _customJobC.text.trim();
    return (_selectedJob ?? '').trim();
  }

  String _specialtyToSave() {
    if (_selectedSpecialty == null) return '';
    if (_selectedSpecialty == _other) return _customSpecialtyC.text.trim();
    return _selectedSpecialty!;
  }

  // -------------------- Social sign-up --------------------
  // Same flow as login: signInWithGoogle/Apple creates the Firebase Auth
  // user (and a stub Firestore doc) on first run; the router then sends
  // them through CompleteProfileScreen to fill the rest of the profile,
  // including the consent checkbox.
  Future<void> _signUpWithGoogle() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final localeController = context.read<LocaleController>();
      await localeController.setLocale(Locale(_selectedLangCode));
      await _repo.signInWithGoogle(localeCode: _selectedLangCode);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signUpWithApple() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final localeController = context.read<LocaleController>();
      await localeController.setLocale(Locale(_selectedLangCode));
      await _repo.signInWithApple(localeCode: _selectedLangCode);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final l10n = AppLocalizations.of(context)!;

    if (_selectedJob == null ||
        (_selectedJob == _other && _customJobC.text.trim().isEmpty)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.errPickJob)));
      return;
    }
    if (_selectedResidence == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.errPickResidence)));
      return;
    }
    if (_selectedResidenceCity == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_isEl ? 'Επιλέξτε πόλη διαμονής' : 'Select city of residence'),
      ));
      return;
    }
    if (_countryToSave().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errPickCountry)),
      );
      return;
    }
    if (_selectedLanguages.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.errPickLanguages)));
      return;
    }
    if (_selectedAvatar == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEl ? 'Επιλέξτε avatar' : 'Please select an avatar'),
        ),
      );
      return;
    }
    if (_works && _workCountry == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.errPickWorkCountry)));
      return;
    }
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(t(
          'Πρέπει να αποδεχτείτε τους Όρους Χρήσης και την Πολιτική Απορρήτου',
          'You must accept the Terms of Service and Privacy Policy',
        )),
      ));
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    setState(() => _genCaptcha());

    bool registered = false;
    try {
      final localeController = context.read<LocaleController>();
      await localeController.setLocale(Locale(_selectedLangCode));

      final age = int.tryParse(_ageC.text.trim());

      await _repo.register(
        _emailC.text.trim(),
        _passC.text.trim(),
        nickname: _nicknameC.text.trim(),
        age: age,
        job: _jobToSave(),
        jobSpecialty: _specialtyToSave(),
        country: _countryToSave(),
        localeCode: _selectedLangCode,
        residence: _selectedResidence!,
        city: _selectedResidenceCity ?? '',
        gender: _gender ?? '',
        languages: _selectedLanguages,
        status: _statusMapToSave(),
        avatar: _selectedAvatar!,
        work: _works
            ? {
                'company': _companyC.text.trim(),
                'country': _workCountry ?? '',
                'city': _workCityVal ?? '',
              }
            : {'company': '', 'country': '', 'city': ''},
        consent: {
          'acceptedTerms': true,
          'acceptedPrivacy': true,
          'tosVersion': IubendaConfig.termsVersion,
          'ppVersion': IubendaConfig.privacyPolicyVersion,
          'tosId': IubendaConfig.termsId,
          'ppId': IubendaConfig.privacyPolicyId,
          'locale': _selectedLangCode,
        },
      );
      registered = true;
    } on FirebaseAuthException catch (e) {
      // If a previous attempt created the Auth account but failed later
      // (e.g. navigation or a transient error), the next submit returns
      // email-already-in-use even though the user has never logged in.
      // When the current session is already signed in as that same email,
      // treat the signup as successful and let the OTP flow continue.
      final current = FirebaseAuth.instance.currentUser;
      final sameEmail = current != null
          && (current.email ?? '').toLowerCase() ==
             _emailC.text.trim().toLowerCase();
      if (e.code == 'email-already-in-use' && sameEmail) {
        registered = true;
      } else {
        setState(() => _error = e.message ?? e.toString());
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }

    if (!registered || !mounted) return;

    // Navigation lives outside the signup try/catch — if the OTP screen
    // throws, we don't want to flash a misleading "signup failed" error.
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const VerifyEmailOTPScreen()),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _emailC.dispose();
    _passC.dispose();
    _pass2C.dispose();
    _nicknameC.dispose();
    _ageC.dispose();
    _customCountryC.dispose();
    _customJobC.dispose();
    _customSpecialtyC.dispose();
    _capCtrl.dispose();
    _companyC.dispose();
    super.dispose();
  }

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
    'Driver',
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
    'Teacher',
    'Tour Guide',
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
    // Sort by the localized label so the picker order matches what the
    // user actually reads on screen.
    final countriesSorted = [...kCountries]..sort(
      (a, b) => LocaleUtils.country(a, _selectedLangCode)
          .compareTo(LocaleUtils.country(b, _selectedLangCode)),
    );
    final jobsSorted = [...kJobs]..sort(
      (a, b) => LocaleUtils.job(a, _selectedLangCode)
          .compareTo(LocaleUtils.job(b, _selectedLangCode)),
    );
    final localeCtrl = context.watch<LocaleController>();
    final currentLang = localeCtrl.locale?.languageCode ?? 'el';
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.registerBtn)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                // ── Language selector ──
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _languages.entries.map((e) {
                      final selected = currentLang == e.key;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: GestureDetector(
                          onTap: () {
                            localeCtrl.setLocale(Locale(e.key));
                            setState(() => _selectedLangCode = e.key);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.primaryBlue
                                  : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: selected
                                    ? AppColors.primaryBlue
                                    : Colors.grey.shade300,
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
                const SizedBox(height: 12),

                Center(
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/logo/RePose.jpeg',
                        height: 86,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.registerTitle,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                TextButton.icon(
                  onPressed: _showHowItWorksDialog,
                  icon: Icon(Icons.info_outline, size: _iconSize),
                  label: Text(l10n.infoDemo),
                ),
                const SizedBox(height: 12),

                // ── Recommended: social sign-up (no password, no email
                // verification needed — Google/Apple already verified). ──
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: _loading ? null : _signUpWithGoogle,
                    icon: const Icon(Icons.account_circle, size: 22),
                    label: Text(
                      t('Συνέχεια με Google', 'Continue with Google'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                if (!kIsWeb && Platform.isIOS) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: _loading ? null : _signUpWithApple,
                      icon: const Icon(Icons.apple, size: 22),
                      label: Text(
                        t('Συνέχεια με Apple', 'Continue with Apple'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 16),
                Row(
                  children: [
                    const Expanded(child: Divider(thickness: 1)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        t('ή με email', 'or with email'),
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Expanded(child: Divider(thickness: 1)),
                  ],
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _emailC,
                  validator: Validators.email(context),
                  decoration: _fieldDeco(
                    label: '${l10n.email} *',
                    icon: Icons.email_outlined,
                  ),
                ),
                const SizedBox(height: 10),

                TextFormField(
                  controller: _passC,
                  validator: Validators.passwordStrong(context),
                  obscureText: true,
                  decoration: _fieldDeco(
                    label: '${l10n.password} *',
                    icon: Icons.lock_outline,
                  ),
                ),
                const SizedBox(height: 10),

                TextFormField(
                  controller: _pass2C,
                  obscureText: true,
                  validator: (v) {
                    if ((v ?? '').isEmpty) return l10n.errPasswordRequired;
                    if (v != _passC.text) {
                      return t(
                        'Οι κωδικοί δεν ταιριάζουν',
                        "Passwords don't match",
                      );
                    }
                    return null;
                  },
                  decoration: _fieldDeco(
                    label: t(
                      'Επιβεβαίωση κωδικού *',
                      'Confirm password *',
                    ),
                    icon: Icons.lock_outline,
                  ),
                ),
                const SizedBox(height: 10),

                TextFormField(
                  controller: _nicknameC,
                  validator: Validators.requiredField(context),
                  decoration: _fieldDeco(
                    label: 'Όνομα / Όνομα χρήστη *',
                    icon: Icons.person_outline,
                  ),
                ),
                const SizedBox(height: 10),

                TextFormField(
                  controller: _ageC,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    final tt = (v ?? '').trim();
                    if (tt.isEmpty) return l10n.errAgeInvalid;
                    final n = int.tryParse(tt);
                    if (n == null) return l10n.errAgeMustBeNumber;
                    if (n < 13 || n > 120) return l10n.errAgeInvalid;
                    return null;
                  },
                  decoration: _fieldDeco(
                    label: '${l10n.age} *',
                    icon: Icons.cake_outlined,
                  ),
                ),
                const SizedBox(height: 10),

                JobSearchFormField(
                  initialValue: _selectedCountry,
                  items: countriesSorted,
                  labelBuilder: (s) => LocaleUtils.country(s, _selectedLangCode),
                  decoration: _fieldDeco(
                    label: '${l10n.country} *',
                    icon: Icons.public,
                  ),
                  includeOther: true,
                  otherValue: _other,
                  otherLabel: l10n.otherDots,
                  searchHint: l10n.searchCountry,
                  onChanged: (v) => setState(() => _selectedCountry = v),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return l10n.errPickCountry;
                    if (v == _other && _customCountryC.text.trim().isEmpty) {
                      return l10n.customCountryRequired;
                    }
                    return null;
                  },
                ),
                if (_selectedCountry == _other) ...[
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _customCountryC,
                    decoration: _fieldDeco(
                      label: l10n.customCountryHint,
                      icon: Icons.edit_outlined,
                    ),
                    validator: (v) {
                      if (_selectedCountry == _other &&
                          (v ?? '').trim().isEmpty) {
                        return l10n.customCountryRequired;
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 10),

                JobSearchFormField(
                  initialValue: _selectedJob,
                  items: jobsSorted,
                  labelBuilder: (s) => LocaleUtils.job(s, _selectedLangCode),
                  decoration: _fieldDeco(
                    label: '${l10n.filterJob} *',
                    icon: Icons.work_outline,
                  ),
                  includeOther: true,
                  otherValue: _other,
                  otherLabel: l10n.customJob,
                  searchHint: l10n.searchJob,
                  onChanged: (v) => setState(() {
                    _selectedJob = v;
                    _selectedSpecialty = null;
                    _customSpecialtyC.clear();
                  }),
                  validator: (v) {
                    if (v == null) return l10n.errPickJob;
                    if (v == _other && _customJobC.text.trim().isEmpty) {
                      return l10n.customJobRequired;
                    }
                    return null;
                  },
                ),
                if (_selectedJob == _other) ...[
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _customJobC,
                    decoration: _fieldDeco(
                      label: l10n.customJobHint,
                      icon: Icons.edit_outlined,
                    ),
                    validator: (v) {
                      if (_selectedJob == _other && (v ?? '').trim().isEmpty) {
                        return l10n.customJobRequired;
                      }
                      return null;
                    },
                  ),
                ],
                if (_selectedJob != null && _selectedJob != _other && jobHasSpecialties(_selectedJob!)) ...[
                  const SizedBox(height: 10),
                  JobSearchFormField(
                    key: ValueKey('specialty_$_selectedJob'),
                    initialValue: _selectedSpecialty,
                    items: kJobSpecialties[_selectedJob!]!,
                    labelBuilder: (s) => LocaleUtils.specialty(s, _selectedLangCode),
                    decoration: _fieldDeco(
                      label: _isEl ? 'Ειδικότητα' : 'Specialty',
                      icon: Icons.medical_services_outlined,
                    ),
                    includeOther: true,
                    otherValue: _other,
                    otherLabel: _isEl ? 'Άλλη ειδικότητα…' : 'Other specialty…',
                    searchHint: _isEl ? 'Αναζήτηση ειδικότητας…' : 'Search specialty…',
                    onChanged: (v) => setState(() {
                      _selectedSpecialty = v;
                      _customSpecialtyC.clear();
                    }),
                  ),
                  if (_selectedSpecialty == _other) ...[
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _customSpecialtyC,
                      decoration: _fieldDeco(
                        label: _isEl ? 'Γράψε την ειδικότητά σου' : 'Enter your specialty',
                        icon: Icons.edit_outlined,
                      ),
                    ),
                  ],
                ],

                const SizedBox(height: 10),

                // ── Χώρα διαμονής ──
                JobSearchFormField(
                  initialValue: _selectedResidence,
                  items: countriesSorted,
                  labelBuilder: (s) => LocaleUtils.country(s, _selectedLangCode),
                  decoration: _fieldDeco(
                    label: _isEl ? 'Χώρα διαμονής *' : 'Country of residence *',
                    icon: Icons.home_outlined,
                  ),
                  searchHint: l10n.searchCountry,
                  onChanged: (v) => setState(() {
                    _selectedResidence = v;
                    _selectedResidenceCity = null;
                  }),
                  validator: (v) => v == null ? l10n.errPickResidence : null,
                ),
                const SizedBox(height: 10),

                // ── Πόλη διαμονής (υποχρεωτική, φιλτραρισμένη από χώρα) ──
                Builder(builder: (ctx) {
                  final citiesForCountry = _selectedResidence != null
                      ? (kCitiesByCountry[_selectedResidence] ?? kCities)
                      : kCities;
                  final sorted = [...citiesForCountry]..sort();
                  return JobSearchFormField(
                    key: ValueKey('residence_city_$_selectedResidence'),
                    initialValue: _selectedResidenceCity,
                    items: sorted,
                    labelBuilder: (c) => c,
                    decoration: _fieldDeco(
                      label: _isEl ? 'Πόλη διαμονής *' : 'City of residence *',
                      icon: Icons.location_city_outlined,
                    ),
                    searchHint: _isEl ? 'Αναζήτηση πόλης…' : 'Search city…',
                    onChanged: (v) => setState(() => _selectedResidenceCity = v),
                    validator: (v) => v == null
                        ? (_isEl ? 'Επιλέξτε πόλη' : 'Select city')
                        : null,
                  );
                }),

                const SizedBox(height: 16),
                const Divider(),

                // ── Φύλο ──
                Text(
                  l10n.selectGender,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children:
                      [
                        ('male', l10n.genderMale),
                        ('female', l10n.genderFemale),
                        ('other', l10n.genderOther),
                      ].map((pair) {
                        final selected = _gender == pair.$1;
                        return ChoiceChip(
                          label: Text(pair.$2),
                          selected: selected,
                          onSelected: (_) => setState(() => _gender = pair.$1),
                          selectedColor: AppColors.primaryBlue,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      }).toList(),
                ),

                const SizedBox(height: 16),
                const Divider(),

                // ── Ομιλούμενες γλώσσες ──
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${t('Ομιλούμενες γλώσσες', 'Spoken languages')} *',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _pickLanguages(l10n),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(l10n.selectLanguages),
                    ),
                  ],
                ),
                if (_selectedLanguages.isNotEmpty)
                  Wrap(
                    spacing: 6,
                    children: _selectedLanguages.map((lang) {
                      final entry = kLanguages.firstWhere(
                        (e) => e['name'] == lang,
                        orElse: () => {'flag': '', 'name': lang},
                      );
                      final flag = entry['flag'] ?? '';
                      return Chip(
                        label: Text(
                          flag.isNotEmpty
                              ? '$flag ${entry['name']}'
                              : '${entry['name']}',
                        ),
                        onDeleted: () =>
                            setState(() => _selectedLanguages.remove(lang)),
                      );
                    }).toList(),
                  )
                else
                  Text(
                    l10n.errPickLanguages,
                    style: const TextStyle(color: Colors.black45, fontSize: 13),
                  ),

                const SizedBox(height: 16),
                const Divider(),

                // ── Avatar (υποχρεωτικό) ──
                Text(
                  _isEl ? 'Avatar *' : 'Avatar *',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isEl
                      ? 'Επιλέξτε avatar για το προφίλ σας'
                      : 'Select an avatar for your profile',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: Avatars.all.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemBuilder: (ctx, i) {
                    final path = Avatars.all[i];
                    final selected = _selectedAvatar == path;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedAvatar = path),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected
                                ? AppColors.primaryBlue
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: CircleAvatar(backgroundImage: AssetImage(path)),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 16),
                const Divider(),

                // ── Κατάσταση ──
                Text(
                  '${l10n.statusPickOne} *',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                ...[
                  ('openToWork', l10n.statusOpenToWork),
                  ('newInCityJobMarket', l10n.statusNewInMarket),
                  ('hiring', l10n.statusHiring),
                  ('openToOpportunities', l10n.statusOpenToOpportunities),
                  ('private', l10n.statusPrivate),
                ].map(
                  (pair) => RadioListTile<String>(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    value: pair.$1,
                    groupValue: _statusMode,
                    onChanged: (v) => setState(() => _statusMode = v!),
                    title: Text(pair.$2, style: const TextStyle(fontSize: 14)),
                  ),
                ),

                const SizedBox(height: 16),
                const Divider(),

                // ── Εργασία (προαιρετικό) ──
                Text(
                  _isEl ? 'Εργάζεστε αυτή τη στιγμή;' : 'Are you currently working?',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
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
                      child: Text(_isEl ? '✔ Ναι' : '✔ Yes'),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: () => setState(() {
                        _works = false;
                        _companyC.clear();
                        _workCityVal = null;
                        _workCountry = null;
                      }),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: !_works ? Colors.red : null,
                        foregroundColor: !_works ? Colors.white : Colors.red,
                        side: const BorderSide(color: Colors.red),
                        minimumSize: const Size(80, 36),
                      ),
                      child: Text(_isEl ? '✖ Όχι' : '✖ No'),
                    ),
                  ],
                ),
                if (!_works) ...[
                  const SizedBox(height: 8),
                  Text(
                    _isEl ? '— Δεν εργάζεστε αυτή τη στιγμή' : '— Not currently working',
                    style: const TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                ],
                if (_works) ...[
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _companyC,
                    textCapitalization: TextCapitalization.words,
                    decoration: _fieldDeco(
                      label: _isEl ? 'Εταιρία' : 'Company',
                      icon: Icons.business,
                      hint: 'π.χ. Google, IKEA…',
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
                    labelBuilder: (s) => LocaleUtils.country(s, _selectedLangCode),
                    decoration: _fieldDeco(
                      label: l10n.workCountryOptional,
                      icon: Icons.public,
                    ),
                    searchHint: l10n.searchCountry,
                    onChanged: (v) => setState(() {
                      _workCountry = v;
                      _workCityVal = null;
                    }),
                    validator: (v) {
                      if (!_works) return null;
                      if (v == null) return l10n.errPickWorkCountry;
                      return null;
                    },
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
                      decoration: _fieldDeco(
                        label: l10n.workCityOptional,
                        icon: Icons.location_city,
                      ),
                      searchHint: _isEl ? 'Αναζήτηση πόλης…' : 'Search city…',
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
                const SizedBox(height: 4),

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

                // GDPR consent — required to register.
                _ConsentCheckbox(
                  value: _acceptedTerms,
                  onChanged: (v) => setState(() => _acceptedTerms = v ?? false),
                  isEl: _isEl,
                  onTapTerms: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TermsOfServiceScreen(),
                    ),
                  ),
                  onTapPrivacy: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PrivacyPolicyScreen(),
                    ),
                  ),
                ),

                const SizedBox(height: 12),
                if (_error != null)
                  Text(_error!, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _loading ? null : _register,
                    icon: const Icon(Icons.person_add_alt_1, size: 24),
                    label: _loading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.registerTitle),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConsentCheckbox extends StatelessWidget {
  const _ConsentCheckbox({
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
    final base = const TextStyle(fontSize: 13.5, height: 1.35);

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
