import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ergasiagr/app/theme.dart';
import 'package:ergasiagr/features/job/ui/create_job_post_screen.dart';
import 'package:ergasiagr/features/applications/ui/job_applicants_screen.dart';
import 'package:ergasiagr/features/profile/ui/user_profile_screen.dart';

class EmployerDashboardScreen extends StatelessWidget {
  const EmployerDashboardScreen({super.key, this.onGoToJobs});

  final VoidCallback? onGoToJobs;

  String _s(dynamic v) => (v ?? '').toString().trim();

  Widget _avatar(String name, {double size = 44}) {
    const colors = [
      Color(0xFFC8524A),
      Color(0xFF7C3AED),
      Color(0xFF16A34A),
      Color(0xFF2563EB),
      Color(0xFFDB2777),
    ];
    final color =
        colors[name.isEmpty ? 0 : name.codeUnitAt(0) % colors.length];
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
            fontSize: size * 0.4,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Center(child: Text('Δεν είσαι συνδεδεμένος'));
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream:
          FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, userSnap) {
        if (userSnap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = userSnap.data?.data() ?? {};
        final companyName =
            _s(data['companyName'] ?? data['nickname'] ?? '');
        final rating = (data['rating'] ?? 0.0).toDouble();
        final ratingDist = <int, double>{
          5: 0.60,
          4: 0.25,
          3: 0.10,
          2: 0.03,
          1: 0.02,
        };

        return Scaffold(
          backgroundColor: AppColors.bg,
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Purple gradient header
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF7C3AED), Color(0xFF9F67EA)],
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.business,
                                  color: Colors.white, size: 28),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  companyName.isNotEmpty
                                      ? companyName
                                      : 'Εταιρεία',
                                  style: GoogleFonts.sora(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 22,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Εργοδότης',
                              style: GoogleFonts.dmSans(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              ...List.generate(
                                5,
                                (i) => Icon(
                                  i < rating.floor()
                                      ? Icons.star
                                      : (i < rating
                                          ? Icons.star_half
                                          : Icons.star_border),
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                rating.toStringAsFixed(1),
                                style: GoogleFonts.sora(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                '  Βαθμολογία',
                                style: GoogleFonts.dmSans(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          // Mini rating bars
                          Column(
                            children: [5, 4, 3].map((star) {
                              final pct = ratingDist[star] ?? 0.0;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  children: [
                                    Text(
                                      '$star★',
                                      style: GoogleFonts.sora(
                                        color: Colors.white70,
                                        fontSize: 10,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        child: LinearProgressIndicator(
                                          value: pct,
                                          minHeight: 5,
                                          backgroundColor:
                                              Colors.white.withOpacity(0.2),
                                          valueColor:
                                              const AlwaysStoppedAnimation<
                                                  Color>(Colors.white),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${(pct * 100).round()}%',
                                      style: GoogleFonts.dmSans(
                                        color: Colors.white70,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Quick stats
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection('job_posts')
                      .where('createdBy', isEqualTo: uid)
                      .snapshots(),
                  builder: (context, jobSnap) {
                    final jobCount = jobSnap.data?.docs.length ?? 0;

                    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: FirebaseFirestore.instance
                          .collection('applications')
                          .where('employerUid', isEqualTo: uid)
                          .snapshots(),
                      builder: (context, appSnap) {
                        final appCount = appSnap.data?.docs.length ?? 0;

                        return Container(
                          color: AppColors.surface,
                          child: Column(
                            children: [
                              IntrinsicHeight(
                                child: Row(
                                  children: [
                                    _statCell(Icons.list_alt,
                                        jobCount.toString(), 'Αγγελίες'),
                                    _vDivider(),
                                    _statCell(Icons.send_outlined,
                                        appCount.toString(), 'Αιτήσεις'),
                                    _vDivider(),
                                    _statCell(Icons.chat_bubble_outline,
                                        '94%', 'Απόκριση'),
                                  ],
                                ),
                              ),
                              const Divider(
                                  height: 1, color: AppColors.border),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),

                // Recent applications
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ΝΕΕΣ ΑΙΤΗΣΕΙΣ',
                        style: GoogleFonts.dmSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.sub,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                        stream: FirebaseFirestore.instance
                            .collection('applications')
                            .where('employerUid', isEqualTo: uid)
                            .where('status', isEqualTo: 'pending')
                            .limit(3)
                            .snapshots(),
                        builder: (context, snap) {
                          if (snap.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                                child: CircularProgressIndicator());
                          }
                          final apps = snap.data?.docs ?? [];
                          if (apps.isEmpty) {
                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: const Border.fromBorderSide(
                                    BorderSide(color: AppColors.border)),
                              ),
                              child: Center(
                                child: Text(
                                  'Δεν υπάρχουν νέες αιτήσεις',
                                  style: GoogleFonts.dmSans(
                                    color: AppColors.sub,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            );
                          }
                          return Column(
                            children: apps
                                .map((appDoc) =>
                                    _applicationCard(context, appDoc))
                                .toList(),
                          );
                        },
                      ),

                      const SizedBox(height: 12),

                      // See all applications button
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const JobApplicantsScreen(
                                jobId: '',
                                jobTitle: 'Όλες οι Αιτήσεις',
                              ),
                            ),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: const Border.fromBorderSide(
                              BorderSide(color: AppColors.border),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'Δες Όλες Αιτήσεις →',
                              style: GoogleFonts.dmSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.employerPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // New job post button
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CreateJobPostScreen(),
                            ),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF7C3AED),
                                Color(0xFF9F67EA),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.add_circle_outline,
                                  color: Colors.white, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Νέα Αγγελία',
                                style: GoogleFonts.sora(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _applicationCard(
    BuildContext context,
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final app = doc.data();
    final applicantUid = _s(app['applicantUid']);
    final jobTitle = _s(app['jobTitle']);

    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(applicantUid)
          .get(),
      builder: (context, userSnap) {
        final u = userSnap.data?.data() ?? {};
        final name = _s(u['nickname']);
        final job = _s(u['job']);
        final city = _s(u['city']);
        final rating = (u['rating'] ?? 0.0).toDouble();

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: const Border.fromBorderSide(
                  BorderSide(color: AppColors.border, width: 1.5)),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    if (applicantUid.isNotEmpty) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              UserProfileScreen(userId: applicantUid),
                        ),
                      );
                    }
                  },
                  child: _avatar(name, size: 44),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isEmpty ? 'Υποψήφιος' : name,
                        style: GoogleFonts.sora(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        [if (job.isNotEmpty) job, if (city.isNotEmpty) city]
                            .join(' · '),
                        style: GoogleFonts.dmSans(
                          fontSize: 11,
                          color: AppColors.sub,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (jobTitle.isNotEmpty)
                        Text(
                          'για: $jobTitle',
                          style: GoogleFonts.dmSans(
                            fontSize: 11,
                            color: AppColors.primary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      if (rating > 0)
                        Text(
                          '★ ${rating.toStringAsFixed(1)}',
                          style: GoogleFonts.sora(
                            fontSize: 11,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    // Accept
                    SizedBox(
                      height: 30,
                      child: ElevatedButton(
                        onPressed: () async {
                          await doc.reference
                              .update({'status': 'accepted'});
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Αίτηση εγκρίθηκε'),
                                backgroundColor: AppColors.green,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.green,
                          foregroundColor: Colors.white,
                          padding:
                              const EdgeInsets.symmetric(horizontal: 10),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          textStyle: GoogleFonts.dmSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: const Text('✓ Αποδοχή'),
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Reject
                    SizedBox(
                      height: 30,
                      child: OutlinedButton(
                        onPressed: () async {
                          await doc.reference
                              .update({'status': 'rejected'});
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Αίτηση απορρίφθηκε'),
                                backgroundColor: AppColors.red,
                              ),
                            );
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.red,
                          side: const BorderSide(color: AppColors.red),
                          padding:
                              const EdgeInsets.symmetric(horizontal: 10),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          textStyle: GoogleFonts.dmSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: const Text('✗ Απόρριψη'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _statCell(IconData icon, String value, String label) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Icon(icon, size: 22, color: AppColors.employerPrimary),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.sora(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.dmSans(
                fontSize: 10,
                color: AppColors.sub,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _vDivider() {
    return Container(
      width: 1,
      height: 50,
      color: AppColors.border,
      margin: const EdgeInsets.symmetric(vertical: 8),
    );
  }
}
