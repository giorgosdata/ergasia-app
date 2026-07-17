import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ergasiagr/app/theme.dart';
import 'package:ergasiagr/services/local/local_auth_service.dart';
import 'package:ergasiagr/services/local/local_store.dart';

// ── Data model ────────────────────────────────────────────────────────────────

class _Stats {
  final int appsSent;
  final int appsAccepted;
  final int appsReceived;
  final int postsMade;
  final int savedJobs;
  final int score;
  final String badge;
  final List<double> weeklyActivity; // last 4 weeks, newest last

  const _Stats({
    required this.appsSent,
    required this.appsAccepted,
    required this.appsReceived,
    required this.postsMade,
    required this.savedJobs,
    required this.score,
    required this.badge,
    required this.weeklyActivity,
  });

  static _Stats empty() => const _Stats(
        appsSent: 0,
        appsAccepted: 0,
        appsReceived: 0,
        postsMade: 0,
        savedJobs: 0,
        score: 0,
        badge: 'Inactive',
        weeklyActivity: [0, 0, 0, 0],
      );
}

// ── Screen ────────────────────────────────────────────────────────────────────

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  late Future<_Stats> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_Stats> _load() async {
    final uid = LocalAuthService.instance.currentUser?.uid;
    if (uid == null) return _Stats.empty();

    final results = await Future.wait([
      LocalStore.instance.query('applications',
          whereField: 'applicantUid', whereValue: uid),
      LocalStore.instance.query('applications',
          whereField: 'employerUid', whereValue: uid),
      LocalStore.instance.query('job_posts',
          whereField: 'createdBy', whereValue: uid),
      LocalStore.instance.query('saved_jobs_$uid'),
      LocalStore.instance.get('users', uid),
    ]);

    final sentDocs = (results[0] as LocalQuerySnapshot).docs;
    final receivedDocs = (results[1] as LocalQuerySnapshot).docs;
    final postsDocs = (results[2] as LocalQuerySnapshot).docs;
    final savedDocs = (results[3] as LocalQuerySnapshot).docs;
    final userDoc = results[4] as LocalDocSnapshot;

    final accepted =
        sentDocs.where((d) => (d.data()?['status'] ?? '') == 'accepted').length;

    final userData = userDoc.data() ?? {};
    final p = userData['participation'];
    final pMap =
        p is Map ? Map<String, dynamic>.from(p) : <String, dynamic>{};
    final score = ((pMap['score100'] as num?)?.toInt() ?? 0).clamp(0, 100);
    final badge = (pMap['badge'] as String?) ?? 'Inactive';

    // Weekly activity for last 4 weeks
    final now = DateTime.now();
    final weekly = [0.0, 0.0, 0.0, 0.0];
    for (final doc in [...sentDocs, ...postsDocs]) {
      final data = doc.data() ?? {};
      final dateStr = ((data['appliedAt'] ?? data['createdAt']) as String?);
      if (dateStr == null) continue;
      final dt = DateTime.tryParse(dateStr);
      if (dt == null) continue;
      final weeksAgo = now.difference(dt).inDays ~/ 7;
      if (weeksAgo >= 0 && weeksAgo < 4) {
        weekly[3 - weeksAgo]++;
      }
    }

    return _Stats(
      appsSent: sentDocs.length,
      appsAccepted: accepted,
      appsReceived: receivedDocs.length,
      postsMade: postsDocs.length,
      savedJobs: savedDocs.length,
      score: score,
      badge: badge,
      weeklyActivity: weekly,
    );
  }

  Color _badgeColor(String badge) {
    switch (badge.toLowerCase()) {
      case 'elite':
        return AppColors.ratingElite;
      case 'active':
        return AppColors.ratingActive;
      case 'regular':
        return AppColors.ratingRegular;
      case 'rookie':
        return AppColors.ratingRookie;
      default:
        return AppColors.ratingInactive;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(
          'Στατιστικά',
          style: GoogleFonts.sora(fontWeight: FontWeight.w800),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Ανανέωση',
            onPressed: () => setState(() => _future = _load()),
          ),
        ],
      ),
      body: FutureBuilder<_Stats>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (snap.hasError) {
            return Center(
              child: Text('Σφάλμα φόρτωσης',
                  style: GoogleFonts.dmSans(color: AppColors.sub)),
            );
          }
          final s = snap.data ?? _Stats.empty();
          return _Body(stats: s, badgeColor: _badgeColor(s.badge));
        },
      ),
    );
  }
}

// ── Body ──────────────────────────────────────────────────────────────────────

class _Body extends StatelessWidget {
  const _Body({required this.stats, required this.badgeColor});

  final _Stats stats;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Αιτήσεις (ως υποψήφιος) ──────────────────────────────────────
          _label('ΑΙΤΗΣΕΙΣ ΕΡΓΑΣΙΑΣ'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _statCard(
                  icon: Icons.send_outlined,
                  value: '${stats.appsSent}',
                  label: 'Στάλθηκαν',
                  color: AppColors.blue,
                  bg: AppColors.blueBg,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _statCard(
                  icon: Icons.check_circle_outline,
                  value: '${stats.appsAccepted}',
                  label: 'Έγιναν δεκτές',
                  color: AppColors.green,
                  bg: AppColors.greenBg,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // ── Αγγελίες (ως εργοδότης) ──────────────────────────────────────
          _label('ΩΣ ΕΡΓΟΔΟΤΗΣ'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _statCard(
                  icon: Icons.work_outline,
                  value: '${stats.postsMade}',
                  label: 'Αγγελίες',
                  color: AppColors.primary,
                  bg: AppColors.accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _statCard(
                  icon: Icons.people_outline,
                  value: '${stats.appsReceived}',
                  label: 'Αιτήσεις λήφθηκαν',
                  color: AppColors.employerPrimary,
                  bg: const Color(0xFFF5F3FF),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // ── Αποθηκευμένες ─────────────────────────────────────────────────
          _label('ΑΠΟΘΗΚΕΥΜΕΝΑ'),
          const SizedBox(height: 10),
          _wideCard(
            icon: Icons.bookmark_outline,
            value: '${stats.savedJobs}',
            label: 'Αποθηκευμένες Αγγελίες',
            color: AppColors.sub,
          ),

          const SizedBox(height: 24),

          // ── Participation score ───────────────────────────────────────────
          _label('ΣΥΜΜΕΤΟΧΗ'),
          const SizedBox(height: 10),
          _ParticipationCard(stats: stats, badgeColor: badgeColor),

          const SizedBox(height: 24),

          // ── Δραστηριότητα (last 4 weeks) ──────────────────────────────────
          _label('ΔΡΑΣΤΗΡΙΟΤΗΤΑ — ΤΕΛΕΥΤΑΙΕΣ 4 ΕΒΔΟΜΑΔΕΣ'),
          const SizedBox(height: 10),
          _ActivityChart(weekly: stats.weeklyActivity),
        ],
      ),
    );
  }

  static Widget _label(String text) => Text(
        text,
        style: GoogleFonts.dmSans(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.sub,
          letterSpacing: 1.2,
        ),
      );

  static Widget _statCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    required Color bg,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(height: 10),
          Text(
            value,
            style: GoogleFonts.sora(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _wideCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: const Border.fromBorderSide(BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: color),
          const SizedBox(width: 14),
          Expanded(
            child: Text(label,
                style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.text)),
          ),
          Text(
            value,
            style: GoogleFonts.sora(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Participation card ─────────────────────────────────────────────────────────

class _ParticipationCard extends StatelessWidget {
  const _ParticipationCard({required this.stats, required this.badgeColor});

  final _Stats stats;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: const Border.fromBorderSide(BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border:
                      Border.all(color: badgeColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  stats.badge,
                  style: GoogleFonts.sora(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: badgeColor,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${stats.score}/100',
                style: GoogleFonts.sora(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: badgeColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: stats.score / 100.0,
              minHeight: 10,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation(badgeColor),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Το score αυξάνεται με κάθε αγγελία, αίτηση και μήνυμα που στέλνεις.',
            style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.sub),
          ),
        ],
      ),
    );
  }
}

// ── Activity chart ─────────────────────────────────────────────────────────────

class _ActivityChart extends StatelessWidget {
  const _ActivityChart({required this.weekly});

  final List<double> weekly;

  @override
  Widget build(BuildContext context) {
    final maxVal = weekly.reduce((a, b) => a > b ? a : b);
    const maxBarH = 90.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border:
            const Border.fromBorderSide(BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Αιτήσεις + αγγελίες ανά εβδομάδα',
            style: GoogleFonts.dmSans(
                fontSize: 12, color: AppColors.sub, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 16),
          if (maxVal == 0)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'Δεν υπάρχει δραστηριότητα ακόμα',
                  style: GoogleFonts.dmSans(
                      fontSize: 13, color: AppColors.sub),
                ),
              ),
            )
          else
            SizedBox(
              height: maxBarH + 30,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(weekly.length, (i) {
                  final h = maxVal > 0
                      ? (weekly[i] / maxVal) * maxBarH
                      : 0.0;
                  final isLast = i == weekly.length - 1;
                  final weeksAgo = weekly.length - 1 - i;
                  final label = weeksAgo == 0 ? 'Αυτή' : '-${weeksAgo}εβδ';
                  return _Bar(
                    height: h.clamp(4.0, maxBarH),
                    label: label,
                    value: weekly[i].toInt(),
                    isEmpty: weekly[i] == 0,
                    isLast: isLast,
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.height,
    required this.label,
    required this.value,
    required this.isEmpty,
    required this.isLast,
  });

  final double height;
  final String label;
  final int value;
  final bool isEmpty;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (!isEmpty)
          Text(
            '$value',
            style: GoogleFonts.sora(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isLast ? AppColors.primary : AppColors.sub,
            ),
          ),
        const SizedBox(height: 4),
        Container(
          width: 44,
          height: isEmpty ? 4 : height,
          decoration: BoxDecoration(
            color: isEmpty
                ? AppColors.border
                : isLast
                    ? AppColors.primary
                    : AppColors.primary.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: GoogleFonts.dmSans(fontSize: 10, color: AppColors.sub),
        ),
      ],
    );
  }
}
