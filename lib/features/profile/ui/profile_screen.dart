import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mixalis_app/features/auth/data/auth_repo.dart';
import 'package:mixalis_app/features/profile/ui/avatar_picker_screen.dart';
import 'package:mixalis_app/features/profile/ui/edit_profile_screen.dart';
import 'package:mixalis_app/l10n/app_localizations.dart';
import 'package:mixalis_app/features/profile/ui/settings_screen.dart';
import 'package:mixalis_app/core/widgets/job_timer_widget.dart';
import 'package:mixalis_app/app/theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // ✅ λίγο μεγαλύτερα icons
  static const double _iconSize = 28;

  // -------------------- HOW IT WORKS DIALOG (with X) --------------------
  void _showHowItWorksDialog(BuildContext context, AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).languageCode;
    final isGreek = locale == 'el';

    final welcomeText = isGreek
        ? 'Καλώς ήρθες στο RePose!\n\n'
          'Κανείς δεν πρέπει να πηγαίνει "στα τυφλά" σε μια δουλειά. Στο RePose, ό,τι σε απασχολεί για μια εταιρεία — συνθήκες, ωράρια, περιβάλλον, απολαβές — κάποιος άλλος το έχει ήδη ζήσει και μπορεί να σε καθοδηγήσει. Είναι ένα ανώνυμο εργαλείο πρόληψης, που σε βοηθά να παίρνεις ασφαλείς αποφάσεις για την εργασία σου.\n\n'
          'Αν ήδη εργάζεσαι, μπορείς να μοιραστείς την εμπειρία σου και να βοηθήσεις άλλους — όπως άλλοι έχουν βοηθήσει εσένα. Μπορείς επίσης να δημιουργήσεις ευκαιρίες:\n'
          '• Αν η εταιρεία που εργάζεσαι ζητάει προσωπικό, μπορείς να ενημερώσεις την κοινότητα και να επωφεληθείς από αυτό.\n'
          '• Αν δεν ξέρεις κανέναν, μπορείς να βρεις κόσμο που μιλάει την ίδια γλώσσα με εσένα στην πόλη που είσαι.\n'
          '• Αν σταματήσεις ξαφνικά τη δουλειά σου, μπες στο RePose και βρες άμεσα νέες ευκαιρίες από τις τόσες διαθέσιμες.\n\n'
          'Η κοινότητα βασίζεται στην αμοιβαία βοήθεια, χωρίς να κρίνει εργοδότες ή να στοχοποιεί εταιρείες. Με σεβασμό, υπευθυνότητα και αντικειμενικότητα, το RePose αυξάνει τη διαφάνεια στην αγορά εργασίας και επιτρέπει σε κάθε χρήστη να κινηθεί με ασφάλεια.\n\n'
          'Μίλα με ομοεθνείς σου στην γλώσσα σου, ακόμα και αν δεν ξέρεις την τοπική γλώσσα. Το RePose φέρνει ανθρώπους μαζί, ώστε να μοιράζεστε εμπειρίες, πληροφορίες και ευκαιρίες, δημιουργώντας ένα ζωντανό δίκτυο εργασίας που λειτουργεί για όλους.'
        : 'Welcome to RePose!\n\n'
          'No one should go into a job "blind." On RePose, whatever you want to know about a company — working conditions, hours, environment, pay — someone else has already experienced it and can guide you. It\'s an anonymous prevention tool that helps you make safe decisions about your career.\n\n'
          'If you\'re already working, you can share your experience and help others — just as others have helped you. You can also create opportunities:\n'
          '• If the company you work for is hiring, you can inform the community and benefit from it.\n'
          '• If you don\'t know anyone, you can find people who speak your language in the city where you are.\n'
          '• If you suddenly lose your job, log into RePose and instantly find new opportunities from the many available.\n\n'
          'The community is built on mutual support, without judging employers or targeting companies. With respect, responsibility, and objectivity, RePose increases transparency in the job market and allows every user to move forward with confidence.\n\n'
          'Talk to fellow nationals in your own language, even if you don\'t speak the local language. RePose brings people together to share experiences, information, and opportunities — building a living job network that works for everyone.';

    final messages = isGreek
        ? <(String, bool, String)>[
            ('Αλέξης', false, 'Γεια! Είδα ότι έχεις την ελληνική σημαία, κι εγώ από Ελλάδα είμαι. Μόλις ήρθα στη χώρα και ψάχνω δουλειά στον τομέα σου. Μου είπαν για το RePose, ευτυχώς γιατί δεν μιλάω καλά τη γλώσσα. Μέσα από το RePose μπορώ να βρω και άλλους από Ελλάδα να μιλήσω και να μάθω πληροφορίες. Βλέπω ότι η εταιρεία που δουλεύεις ζητάει προσωπικό. Πώς είναι εκεί;'),
            ('Ελένη', true, 'Γεια σου! Είναι καλή δουλειά, η ομάδα είναι φιλική και τα ωράρια σταθερά. Χαίρομαι που σε βλέπω εδώ! Μπορούμε να μιλήσουμε κι αν θέλεις, να σε φέρω σε επαφή για τη θέση. Θα σου πω και ό,τι χρειάζεσαι για να προσαρμοστείς.'),
            ('Αλέξης', false, 'Σούπερ, ευχαριστώ πολύ!'),
            ('Ελένη', true, 'Άλλο ένα πράγμα — αν θέλεις, μπορείς να φτιάξεις ένα βιογραφικό και να βάλεις και το όνομά μου επάνω. Έτσι, αν φέρουμε υποψήφιους σε συγκεκριμένες θέσεις στην εταιρεία, θα έχω όφελος μπόνους που δίνει η εταιρεία στους εργαζομένους.'),
            ('Αλέξης', false, 'Πολύ καλό! Ναι φυσικά. Δηλαδή, και εγώ αν εργαστώ στην εταιρεία και βρω κάποιον, παίρνω και εγώ μπόνους;'),
            ('Ελένη', true, 'Ναι, μα βέβαια!'),
            ('Αλέξης', false, 'Τέλεια! Ευχαριστώ πολύ για όλες τις πληροφορίες.'),
            ('Ελένη', true, 'Χαίρομαι! Και μιας και είσαι καινούριος εδώ, βρήκες σπίτι; Σε βολεύει η περιοχή;'),
            ('Αλέξης', false, 'Κάπως ναι, ακόμα ψάχνω μικρά πράγματα. Η περιοχή είναι κοντά στη δουλειά, οπότε εντάξει.'),
            ('Ελένη', true, 'Ωραία, χαίρομαι! Αν χρειαστείς κάτι άλλο για την προσαρμογή σου ή για δουλειά, στείλε μου μήνυμα όποτε θες.'),
            ('Αλέξης', false, 'Σίγουρα, ευχαριστώ πολύ!'),
          ]
        : <(String, bool, String)>[
            ('Alex', false, 'Hey! I saw you have the Greek flag — I\'m from Greece too. I just arrived in this country and I\'m looking for work in your field. Someone told me about RePose, which is great because I don\'t speak the local language well. Through RePose I can also find other Greeks to talk to and learn useful info. I can see that the company you work for is hiring. What\'s it like there?'),
            ('Elena', true, 'Hi! It\'s a good job — the team is friendly and the hours are stable. So glad to see you here! We can chat and if you\'d like, I can connect you about the position. I\'ll also tell you everything you need to know to settle in.'),
            ('Alex', false, 'That\'s awesome, thanks a lot!'),
            ('Elena', true, 'One more thing — if you want, you can put together a CV and include my name on it. That way, if we bring in candidates for specific roles at the company, I\'ll earn a referral bonus that the company gives to employees.'),
            ('Alex', false, 'Nice! Yeah of course. So if I get hired and refer someone too, I\'d get a bonus as well?'),
            ('Elena', true, 'Yes, of course!'),
            ('Alex', false, 'Perfect! Thanks so much for all the info.'),
            ('Elena', true, 'Happy to help! And since you\'re new here — have you found a place to stay? Is the area working out for you?'),
            ('Alex', false, 'Kind of, still sorting out a few things. The area is close to work, so it\'s fine.'),
            ('Elena', true, 'Great to hear! If you ever need anything else about settling in or finding work, message me anytime.'),
            ('Alex', false, 'Definitely, thanks so much!'),
          ];

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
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
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 10),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              welcomeText,
                              style: const TextStyle(fontSize: 14.5, height: 1.35),
                            ),
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 12),
                            Text(
                              l10n.demoChatTitle,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 10),
                            for (final msg in messages) ...[
                              Align(
                                alignment: msg.$2 ? Alignment.centerRight : Alignment.centerLeft,
                                child: Column(
                                  crossAxisAlignment: msg.$2
                                      ? CrossAxisAlignment.end
                                      : CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 3, left: 4, right: 4),
                                      child: Text(
                                        msg.$1,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      constraints: const BoxConstraints(maxWidth: 260),
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: msg.$2
                                            ? const Color(0xFF2E7D32)
                                            : Colors.grey.shade200,
                                        borderRadius: BorderRadius.only(
                                          topLeft: const Radius.circular(16),
                                          topRight: const Radius.circular(16),
                                          bottomLeft: Radius.circular(msg.$2 ? 16 : 4),
                                          bottomRight: Radius.circular(msg.$2 ? 4 : 16),
                                        ),
                                      ),
                                      child: Text(
                                        msg.$3,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          height: 1.4,
                                          color: msg.$2 ? Colors.white : Colors.black87,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                            const SizedBox(height: 6),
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
                        child: Text(l10n.closeBtn),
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
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // -------------------- participation helpers --------------------
  Map<String, dynamic> _pMap(Map<String, dynamic>? u) {
    final p = u?['participation'];
    if (p is Map) return Map<String, dynamic>.from(p);
    return <String, dynamic>{};
  }

  Map<String, dynamic> _asMap(dynamic v) {
    if (v is Map) return Map<String, dynamic>.from(v);
    return <String, dynamic>{};
  }

  String _s(dynamic v) => (v ?? '').toString().trim();
  int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return 0;
  }

  Color _badgeColor(String badge) {
    switch (badge.toLowerCase()) {
      case 'elite':    return AppColors.ratingElite;
      case 'active':   return AppColors.ratingActive;
      case 'regular':  return AppColors.ratingRegular;
      case 'rookie':   return AppColors.ratingRookie;
      default:         return AppColors.ratingInactive;
    }
  }

  void _showRatingInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.star_outline, size: 20),
            SizedBox(width: 8),
            Text(
              'Τι είναι το Rating;',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
            ),
          ],
        ),
        content: const Text(
          'Το Rating αντικατοπτρίζει πόσο ενεργός και αξιόπιστος είναι ένας χρήστης στην κοινότητα του RePose.\n\n'
          'Όσο υψηλότερο το Rating, τόσο πιο αξιόπιστες οι πληροφορίες και οι συστάσεις που δίνει.\n\n'
          'Αυξάνεται όταν ο χρήστης:\n'
          '• Μοιράζεται πληροφορίες και εμπειρίες\n'
          '• Βοηθά άλλους μέσω chat\n'
          '• Δημοσιεύει αγγελίες ή ενημερώνει το προφίλ του\n\n'
          'Επίπεδα:\n'
          '🔴 Inactive — Νέος ή ανενεργός\n'
          '🟠 Rookie — Αρχίζει να συμμετέχει\n'
          '🔵 Regular — Τακτικό μέλος\n'
          '🟢 Active — Ενεργό μέλος\n'
          '🟣 Elite — Κορυφαία συμμετοχή',
          style: TextStyle(fontSize: 13.5, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _participationMiniCard({
    required Map<String, dynamic>? data,
    required Widget Function({required Widget child}) glassCard,
    required BuildContext context,
  }) {
    final p = _pMap(data);
    final badge = (p['badge'] ?? 'Inactive').toString();
    final score = _toInt(p['score100']);
    final color = _badgeColor(badge);

    return glassCard(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Rating',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => _showRatingInfo(context),
                  child: const Icon(
                    Icons.info_outline,
                    size: 15,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$score/100',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // -------------------- completion --------------------
  double _completion(Map<String, dynamic>? data) {
    if (data == null) return 0;

    bool ok(dynamic v) => (v ?? '').toString().trim().isNotEmpty;

    final checks = <bool>[
      ok(data['nickname']),
      ok(data['age']),
      ok(data['job']),
      ok(data['country']),
    ];

    final done = checks.where((x) => x).length;
    return done / checks.length;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final authRepo = AuthRepo();
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Center(child: Text(l10n.notLoggedIn));
    }

    final uid = user.uid;
    final safeTop = MediaQuery.of(context).padding.top;

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snap.data?.data();
        final work = _asMap(data?['work']);
        final company = _s(work['company']);
        final workCity = _s(work['city']);
        final workCountry = _s(work['country']);

        final workLine = [
          if (company.isNotEmpty) company,
          if (workCity.isNotEmpty) workCity,
          if (workCountry.isNotEmpty) workCountry,
        ].join(' • ');

        final completion = _completion(data);
        final percent = (completion * 100).round();

        final email = (data?['email'] ?? user.email ?? '').toString();
        final nickname = (data?['nickname'] ?? '').toString();
        final age = (data?['age'] ?? '').toString();
        final job = (data?['job'] ?? '').toString();
        final country = (data?['country'] ?? '').toString();
        final avatar = (data?['avatar'] ?? '').toString();

        Widget avatarWidget() {
          if (avatar.startsWith('assets/')) {
            return CircleAvatar(radius: 34, backgroundImage: AssetImage(avatar));
          }
          if (avatar.startsWith('http')) {
            return CircleAvatar(radius: 34, backgroundImage: NetworkImage(avatar));
          }
          return const CircleAvatar(radius: 34, child: Icon(Icons.person));
        }

        Widget glassCard({required Widget child}) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            ),
            child: child,
          );
        }

        TextStyle labelStyle() => TextStyle(
          color: Colors.white.withValues(alpha: 0.80),
          fontWeight: FontWeight.w700,
          fontSize: 12.5,
        );

        TextStyle valueStyle() => const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 14.5,
        );

        Widget rowField(String label, String value) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                SizedBox(width: 92, child: Text(label, style: labelStyle())),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    value.isEmpty ? l10n.dash : value,
                    style: valueStyle(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(14, safeTop + 6, 14, 120),
            child: Column(
              children: [
                glassCard(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Stack(
                      children: [
                        Row(
                          children: [
                            avatarWidget(),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    nickname.isEmpty ? l10n.userGeneric : nickname,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 18,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: LinearProgressIndicator(
                                      value: completion.clamp(0.0, 1.0),
                                      minHeight: 10,
                                      backgroundColor: Colors.white.withValues(alpha: 0.20),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    l10n.profileCompletion(percent),
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.85),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        Positioned(
                          top: -6,
                          right: -6,
                          child: IconButton(
                            icon: const Icon(Icons.settings, color: Colors.white, size: _iconSize),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const SettingsScreen()),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                _participationMiniCard(data: data, glassCard: glassCard, context: context),

                const SizedBox(height: 12),

                // -------- Timer αγγελίας --------
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection('job_posts')
                      .where('createdBy', isEqualTo: uid)
                      .where('type', isEqualTo: 'hiring')
                      .orderBy('createdAt', descending: true)
                      .limit(1)
                      .snapshots(),
                  builder: (context, jobSnap) {
                    if (!jobSnap.hasData || jobSnap.data!.docs.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    final jobDoc = jobSnap.data!.docs.first;
                    final jobData = jobDoc.data();
                    final timerEnabled = jobData['timerEnabled'] == true;
                    final createdAt = jobData['createdAt'] is Timestamp
                        ? jobData['createdAt'] as Timestamp
                        : null;
                    final title = (jobData['title'] ?? '').toString().trim();

                    if (createdAt == null) return const SizedBox.shrink();

                    return Column(
                      children: [
                        glassCard(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.timer_outlined,
                                        color: Colors.white, size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Timer αγγελίας',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const Spacer(),
                                    Switch(
                                      value: timerEnabled,
                                      activeThumbColor: Colors.greenAccent,
                                      onChanged: (val) async {
                                        await FirebaseFirestore.instance
                                            .collection('job_posts')
                                            .doc(jobDoc.id)
                                            .update({'timerEnabled': val});
                                      },
                                    ),
                                  ],
                                ),
                                if (title.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.75),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                                if (timerEnabled) ...[
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      const Icon(Icons.access_time,
                                          color: Colors.white70, size: 16),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Επόμενη ανανέωση σε ',
                                        style: TextStyle(
                                          color: Colors.white.withValues(alpha: 0.75),
                                          fontSize: 13,
                                        ),
                                      ),
                                      JobTimerWidget(
                                        createdAt: createdAt,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                ] else ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    'Timer απενεργοποιημένος',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.55),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    );
                  },
                ),

                glassCard(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        rowField(l10n.email, email),
                        rowField(l10n.nickname, nickname),
                        rowField(l10n.age, age),
                        rowField(l10n.jobs, job),
                        rowField(l10n.country, country),
                        if (workLine.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          rowField(l10n.work, workLine),
                        ]
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                glassCard(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AvatarPickerScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.image_outlined, size: 24),
                            label: Text(l10n.changeAvatar),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EditProfileScreen(userData: data ?? {}),
                                ),
                              );
                            },
                            icon: const Icon(Icons.edit_outlined, size: 24),
                            label: Text(l10n.editProfile),
                          ),
                        ),

                        // ✅ Notification toggle for job posts
                        const SizedBox(height: 10),
                        StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                          stream: FirebaseFirestore.instance
                              .collection('users')
                              .doc(FirebaseAuth.instance.currentUser?.uid ?? '')
                              .snapshots(),
                          builder: (context, snap) {
                            final notifyJobs = snap.data?.data()?['notifyJobPosts'] != false;
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.work_outline, color: Colors.white, size: 22),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      l10n.notifyJobPosts,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  Switch(
                                    value: notifyJobs,
                                    activeThumbColor: Colors.greenAccent,
                                    onChanged: (val) async {
                                      final uid = FirebaseAuth.instance.currentUser?.uid;
                                      if (uid == null) return;
                                      await FirebaseFirestore.instance
                                          .collection('users')
                                          .doc(uid)
                                          .set({'notifyJobPosts': val}, SetOptions(merge: true));
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                        // ✅ NEW: how it works button under profile
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: OutlinedButton.icon(
                            onPressed: () => _showHowItWorksDialog(context, l10n),
                            icon: const Icon(Icons.info_outline, size: 24),
                            label: Text(l10n.howItWorksBtn),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton.icon(
                            onPressed: authRepo.signOut,
                            icon: const Icon(Icons.logout, size: 24),
                            label: Text(l10n.logout),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}