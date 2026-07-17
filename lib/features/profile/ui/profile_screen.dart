import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:ergasiagr/app/theme.dart';
import 'package:ergasiagr/features/applications/ui/my_applications_screen.dart';
import 'package:ergasiagr/features/profile/ui/cv_screen.dart';
import 'package:ergasiagr/features/profile/ui/edit_profile_screen.dart';
import 'package:ergasiagr/features/profile/ui/statistics_screen.dart';
import 'package:ergasiagr/features/auth/data/auth_repo.dart';
import 'package:ergasiagr/services/avatar_upload_service.dart';
import 'package:ergasiagr/services/cv_pdf_service.dart';
import 'package:ergasiagr/services/portfolio_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // Section header
  Widget _sectionHeader(String title, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 20, 0, 10),
      child: Row(
        children: [
          Text(
            title,
            style: GoogleFonts.dmSans(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.sub,
              letterSpacing: 1.2,
            ),
          ),
          const Spacer(),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  String _s(dynamic v) => (v ?? '').toString().trim();

  // ── Profile Completion Card ─────────────────────────────────────────────
  Widget _completionCard(
      BuildContext context, Map<String, dynamic> data, String uid) {
    // Only show for the current user
    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    if (currentUid == null || currentUid != uid) return const SizedBox.shrink();

    // Calculate completion percentage
    int pct = 0;
    final List<String> missing = [];

    final nickname = _s(data['nickname']);
    if (nickname.isNotEmpty) {
      pct += 15;
    } else {
      missing.add('👤 Nickname');
    }

    final job = _s(data['job']);
    if (job.isNotEmpty) {
      pct += 15;
    } else {
      missing.add('💼 Εργασία');
    }

    final city = _s(data['city']);
    if (city.isNotEmpty) {
      pct += 10;
    } else {
      missing.add('🏙️ Πόλη');
    }

    // Avatar: check if a real photo URL is stored (not default)
    final avatar = _s(data['photoUrl'] ?? data['avatar'] ?? '');
    if (avatar.isNotEmpty) {
      pct += 10;
    } else {
      missing.add('📷 Φωτογραφία');
    }

    final skills = data['skills'] is List
        ? List<dynamic>.from(data['skills'] as List)
        : <dynamic>[];
    if (skills.isNotEmpty) {
      pct += 20;
    } else {
      missing.add('🛠️ Δεξιότητες');
    }

    final bio = _s(data['bio'] ?? data['about'] ?? data['description'] ?? '');
    if (bio.isNotEmpty) {
      pct += 15;
    } else {
      missing.add('📝 Bio');
    }

    final experience = data['experience'] is List
        ? List<dynamic>.from(data['experience'] as List)
        : <dynamic>[];
    if (experience.isNotEmpty) {
      pct += 15;
    } else {
      missing.add('💼 Εμπειρία');
    }

    // Hide if 100%
    if (pct >= 100) return const SizedBox.shrink();

    // Color based on percentage
    final Color pctColor;
    if (pct < 40) {
      pctColor = const Color(0xFFDC2626); // red
    } else if (pct < 70) {
      pctColor = AppColors.primary; // orange
    } else {
      pctColor = AppColors.green; // green
    }

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EditProfileScreen(userData: data),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: label + percentage
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Προφίλ',
                    style: GoogleFonts.sora(
                      fontSize: 13,
                      color: AppColors.sub,
                    ),
                  ),
                  Text(
                    '$pct%',
                    style: GoogleFonts.sora(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: pctColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Animated progress bar
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: pct / 100.0),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOut,
                builder: (context, value, _) {
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final totalWidth = constraints.maxWidth;
                      return Stack(
                        children: [
                          // Background track
                          Container(
                            height: 8,
                            decoration: BoxDecoration(
                              color: AppColors.border,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          // Fill
                          AnimatedContainer(
                            duration: Duration.zero,
                            height: 8,
                            width: totalWidth * value,
                            decoration: BoxDecoration(
                              color: pctColor,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
              // Missing field chips
              if (missing.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: missing.map((label) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        label,
                        style: GoogleFonts.dmSans(
                          fontSize: 11,
                          color: AppColors.sub,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(child: Text('Δεν είσαι συνδεδεμένος'));
    }
    final uid = user.uid;

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snap.data?.data() ?? {};
        final role = _s(data['role']); // 'employer' or 'employee'
        final isEmployer = role == 'employer';

        if (isEmployer) {
          return _buildEmployerProfile(context, data, uid);
        } else {
          return _buildEmployeeProfile(context, data, uid);
        }
      },
    );
  }

  Widget _buildEmployeeProfile(
      BuildContext context, Map<String, dynamic> data, String uid) {
    final nickname = _s(data['nickname']);
    final job = _s(data['job']);
    final city = _s(data['city']);
    final email = _s(data['email']);
    final country = _s(data['country']);
    final age = _s(data['age']);
    final isOnline = data['isOnline'] == true;
    final rawRating = data['rating'];
    final rating = rawRating is num ? rawRating.toDouble() : 0.0;
    final jobsCount = (data['jobsCount'] as num? ?? 0).toInt();
    final messagesCount = (data['messagesCount'] as num? ?? 0).toInt();
    final hiresCount = (data['hiresCount'] as num? ?? 0).toInt();
    final skills = data['skills'] is List
        ? List<String>.from(data['skills'] as List)
        : <String>[];
    final experience = data['experience'] is List
        ? List<Map<String, dynamic>>.from(
            (data['experience'] as List).map((e) =>
                e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{}))
        : <Map<String, dynamic>>[];
    final cvUrl = _s(data['cvUrl']);
    final portfolioLinks = data['portfolioLinks'] is List
        ? List<Map<String, dynamic>>.from(
            (data['portfolioLinks'] as List).map((e) =>
                e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{}))
        : <Map<String, dynamic>>[];

    String dateRange(Map<String, dynamic> exp) {
      final from = _s(exp['from']);
      final to = _s(exp['to']);
      final isCurrent = exp['isCurrent'] == true;
      if (from.isEmpty) return '';
      final end = isCurrent ? 'Σήμερα' : (to.isEmpty ? '' : to);
      return '$from – $end';
    }

    String duration(Map<String, dynamic> exp) {
      return _s(exp['duration']);
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Orange gradient header
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFC8524A), Color(0xFFFF6B2B)],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _AvatarWidget(
                            name: nickname,
                            avatarUrl: _s(data['avatar'] ?? data['photoUrl'] ?? ''),
                            uid: uid,
                            size: 70,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 6),
                                Text(
                                  nickname.isNotEmpty ? nickname : 'Χρήστης',
                                  style: GoogleFonts.sora(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 20,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  [if (job.isNotEmpty) job, if (city.isNotEmpty) city].join(' · '),
                                  style: GoogleFonts.dmSans(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    // Online badge
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isOnline
                                            ? AppColors.green.withOpacity(0.9)
                                            : Colors.white.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 6,
                                            height: 6,
                                            decoration: BoxDecoration(
                                              color: isOnline
                                                  ? Colors.white
                                                  : Colors.white60,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            isOnline ? 'Online' : 'Offline',
                                            style: GoogleFonts.dmSans(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Spacer(),
                                    // PDF export button
                                    if (uid == FirebaseAuth.instance.currentUser?.uid)
                                      IconButton(
                                        icon: const Icon(
                                          Icons.picture_as_pdf_outlined,
                                          color: Colors.white,
                                          size: 22,
                                        ),
                                        tooltip: 'Εξαγωγή CV',
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        onPressed: () async {
                                          try {
                                            await CvPdfService.exportAndShare(data);
                                          } catch (e) {
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                    content:
                                                        Text('Σφάλμα: $e')),
                                              );
                                            }
                                          }
                                        },
                                      ),
                                    const SizedBox(width: 8),
                                    // Edit button
                                    OutlinedButton.icon(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                EditProfileScreen(userData: data),
                                          ),
                                        );
                                      },
                                      icon: const Icon(Icons.edit_outlined,
                                          size: 14, color: Colors.white),
                                      label: Text(
                                        'Επεξεργασία',
                                        style: GoogleFonts.dmSans(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        side: const BorderSide(
                                            color: Colors.white54),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 6),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Stats bar
            Container(
              color: AppColors.surface,
              child: Column(
                children: [
                  IntrinsicHeight(
                    child: Row(
                      children: [
                        _statCell(rating.toStringAsFixed(1) + '★', 'Βαθμολογία'),
                        _vDivider(),
                        _statCell(jobsCount.toString(), 'Αγγελίες'),
                        _vDivider(),
                        _statCell(messagesCount.toString(), 'Μηνύματα'),
                        _vDivider(),
                        _statCell(hiresCount.toString(), 'Προσλ.'),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                ],
              ),
            ),

            // Body content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile completion card (owner only, hidden at 100%)
                  _completionCard(context, data, uid),

                  // Availability toggle (owner only)
                  if (uid == FirebaseAuth.instance.currentUser?.uid)
                    _availabilityCard(context, data, uid),

                  // ΣΤΟΙΧΕΙΑ
                  _sectionHeader('ΣΤΟΙΧΕΙΑ'),
                  _infoCard([
                    if (email.isNotEmpty)
                      _infoTile(Icons.email_outlined, email),
                    if (city.isNotEmpty || country.isNotEmpty)
                      _infoTile(Icons.location_on_outlined,
                          [city, country].where((s) => s.isNotEmpty).join(', ')),
                    if (job.isNotEmpty)
                      _infoTile(Icons.work_outline, job),
                    if (age.isNotEmpty)
                      _infoTile(Icons.cake_outlined, '$age χρονών'),
                  ]),

                  // SKILLS
                  _sectionHeader(
                    'SKILLS',
                    trailing: TextButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditProfileScreen(userData: data),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add, size: 14, color: AppColors.primary),
                      label: Text(
                        '+ Προσθήκη',
                        style: GoogleFonts.dmSans(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ),
                  if (skills.isEmpty)
                    Text(
                      'Δεν έχεις προσθέσει skills',
                      style: GoogleFonts.dmSans(
                          color: AppColors.sub, fontSize: 13),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: skills.map((skill) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                                color: AppColors.primary.withOpacity(0.3)),
                          ),
                          child: Text(
                            skill,
                            style: GoogleFonts.dmSans(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                  // PORTFOLIO GALLERY
                  const SizedBox(height: 8),
                  _PortfolioSection(data: data, uid: uid),

                  // ΠΡΟΥΠΗΡΕΣΙΑ
                  _sectionHeader(
                    'ΠΡΟΥΠΗΡΕΣΙΑ',
                    trailing: TextButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditProfileScreen(userData: data),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add, size: 14, color: AppColors.primary),
                      label: Text(
                        '+ Προσθήκη',
                        style: GoogleFonts.dmSans(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ),
                  if (experience.isEmpty)
                    Text(
                      'Δεν έχεις προσθέσει εμπειρία',
                      style: GoogleFonts.dmSans(
                          color: AppColors.sub, fontSize: 13),
                    )
                  else
                    Column(
                      children: experience.map((exp) {
                        final title = _s(exp['title']);
                        final company = _s(exp['company']);
                        final location = _s(exp['location']);
                        final isCurrent = exp['isCurrent'] == true;
                        final description = _s(exp['description']);
                        final dr = dateRange(exp);
                        final dur = duration(exp);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Timeline dot
                              Column(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: isCurrent
                                          ? AppColors.green
                                          : AppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            title,
                                            style: GoogleFonts.sora(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.text,
                                            ),
                                          ),
                                        ),
                                        if (isCurrent)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: AppColors.green
                                                  .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                              border: Border.all(
                                                  color: AppColors.green
                                                      .withOpacity(0.3)),
                                            ),
                                            child: Text(
                                              'Τρέχουσα',
                                              style: GoogleFonts.dmSans(
                                                color: AppColors.green,
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      [
                                        if (company.isNotEmpty) company,
                                        if (location.isNotEmpty) location,
                                      ].join(' · '),
                                      style: GoogleFonts.dmSans(
                                        fontSize: 12,
                                        color: AppColors.sub,
                                      ),
                                    ),
                                    if (dr.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        [dr, if (dur.isNotEmpty) dur].join(' · '),
                                        style: GoogleFonts.dmSans(
                                          fontSize: 11,
                                          color: AppColors.sub,
                                        ),
                                      ),
                                    ],
                                    if (description.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        description,
                                        style: GoogleFonts.dmSans(
                                          fontSize: 12,
                                          color: AppColors.sub,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),

                  // ΒΙΟΓΡΑΦΙΚΟ & PORTFOLIO
                  _sectionHeader('ΒΙΟΓΡΑΦΙΚΟ & PORTFOLIO'),
                  if (cvUrl.isNotEmpty)
                    _cvCard(context, cvUrl)
                  else
                    _addCvButton(context, data),
                  const SizedBox(height: 8),
                  if (portfolioLinks.isNotEmpty)
                    Column(
                      children: portfolioLinks.map((link) {
                        final label = _s(link['label']);
                        final url = _s(link['url']);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: const Border.fromBorderSide(
                                  BorderSide(color: AppColors.border)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.link,
                                    size: 18, color: AppColors.sub),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    label.isNotEmpty ? label : url,
                                    style: GoogleFonts.dmSans(
                                        fontSize: 13, color: AppColors.text),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () async {
                                    final uri = Uri.tryParse(url);
                                    if (uri != null) await launchUrl(uri);
                                  },
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text('Άνοιγμα',
                                      style: GoogleFonts.dmSans(
                                          color: AppColors.primary,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600)),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                  const SizedBox(height: 16),

                  // My Applications tile
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border, width: 1.5),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDECEA),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.assignment_outlined, color: Color(0xFFC8524A), size: 20),
                      ),
                      title: Text(
                        'Οι Αιτήσεις μου',
                        style: GoogleFonts.sora(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                      subtitle: Text(
                        'Δες το ιστορικό αιτήσεών σου',
                        style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.sub),
                      ),
                      trailing: const Icon(Icons.chevron_right, color: AppColors.sub),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MyApplicationsScreen()),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Statistics button
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StatisticsScreen(),
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFC8524A), Color(0xFFFF6B2B)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.bar_chart, color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Στατιστικά',
                            style: GoogleFonts.sora(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.arrow_forward,
                              color: Colors.white, size: 18),
                        ],
                      ),
                    ),
                  ),

                  // Logout
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () => AuthRepo().signOut(),
                      icon: const Icon(Icons.logout),
                      label: const Text('Αποσύνδεση'),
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
  }

  Widget _buildEmployerProfile(
      BuildContext context, Map<String, dynamic> data, String uid) {
    final companyName = _s(data['companyName'] ?? data['nickname'] ?? '');
    final industry = _s(data['industry']);
    final website = _s(data['website']);
    final phone = _s(data['phone']);
    final city = _s(data['city']);
    final description = _s(data['description']);
    final rawRating2 = data['rating'];
    final rating = rawRating2 is num ? rawRating2.toDouble() : 0.0;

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
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _AvatarWidget(
                            name: companyName,
                            avatarUrl: _s(data['avatar'] ?? data['photoUrl'] ?? ''),
                            uid: uid,
                            size: 70,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 6),
                                Text(
                                  companyName.isNotEmpty ? companyName : 'Εταιρεία',
                                  style: GoogleFonts.sora(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 20,
                                  ),
                                ),
                                const SizedBox(height: 4),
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
                                const SizedBox(height: 8),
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
                                    const SizedBox(width: 6),
                                    Text(
                                      rating.toStringAsFixed(1),
                                      style: GoogleFonts.sora(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      EditProfileScreen(userData: data),
                                ),
                              );
                            },
                            icon: const Icon(Icons.edit_outlined,
                                size: 14, color: Colors.white),
                            label: Text(
                              'Επεξεργασία',
                              style: GoogleFonts.dmSans(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.white54),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Employer info
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionHeader('ΣΤΟΙΧΕΙΑ ΕΤΑΙΡΕΙΑΣ'),
                  _infoCard([
                    if (website.isNotEmpty)
                      _infoTile(Icons.language, website),
                    if (industry.isNotEmpty)
                      _infoTile(Icons.business, industry),
                    if (city.isNotEmpty)
                      _infoTile(Icons.location_on_outlined, city),
                    if (phone.isNotEmpty)
                      _infoTile(Icons.phone_outlined, phone),
                    if (description.isNotEmpty)
                      _infoTile(Icons.info_outline, description),
                  ]),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () => AuthRepo().signOut(),
                      icon: const Icon(Icons.logout),
                      label: const Text('Αποσύνδεση'),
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
  }

  Widget _statCell(String value, String label) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.sora(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 2),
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
      height: 40,
      color: AppColors.border,
      margin: const EdgeInsets.symmetric(vertical: 8),
    );
  }

  Widget _infoCard(List<Widget> tiles) {
    final nonEmpty = tiles.where((w) => true).toList();
    if (nonEmpty.isEmpty) return const SizedBox.shrink();
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: const Border.fromBorderSide(BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: tiles,
      ),
    );
  }

  Widget _infoTile(IconData icon, String text) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.sub),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.text),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cvCard(BuildContext context, String cvUrl) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: const Border.fromBorderSide(BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          const Icon(Icons.description_outlined,
              size: 20, color: AppColors.primary),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Βιογραφικό 2025',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          TextButton(
            onPressed: () async {
              final uri = Uri.tryParse(cvUrl);
              if (uri != null) await launchUrl(uri);
            },
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text('Άνοιγμα',
                style: GoogleFonts.dmSans(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _addCvButton(BuildContext context, Map<String, dynamic> data) {
    return OutlinedButton.icon(
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CvScreen(initialData: data)),
      ),
      icon: const Icon(Icons.add, size: 16),
      label: const Text('+ Προσθήκη Βιογραφικού'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.border),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _availabilityCard(BuildContext context, Map<String, dynamic> data, String uid) {
    final isAvailable = data['available'] == true;
    final availableUntilRaw = data['availableUntil'];
    final availableUntil = availableUntilRaw is String ? DateTime.tryParse(availableUntilRaw) : null;
    final stillActive = availableUntil != null && availableUntil.isAfter(DateTime.now());
    final effectivelyAvailable = isAvailable && stillActive;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: effectivelyAvailable
            ? const Color(0xFFF0FDF4)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: effectivelyAvailable
              ? const Color(0xFF16A34A)
              : AppColors.border,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: effectivelyAvailable
                  ? const Color(0xFF16A34A)
                  : AppColors.sub,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  effectivelyAvailable
                      ? '🟢 Διαθέσιμος τώρα'
                      : '⚫ Μη διαθέσιμος',
                  style: GoogleFonts.sora(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: effectivelyAvailable
                        ? const Color(0xFF16A34A)
                        : AppColors.text,
                  ),
                ),
                Text(
                  effectivelyAvailable
                      ? 'Εμφανίζεσαι στον χάρτη για 4 ώρες'
                      : 'Πάτα για να εμφανιστείς στον χάρτη',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    color: AppColors.sub,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: effectivelyAvailable,
            activeThumbColor: const Color(0xFF16A34A),
            activeTrackColor: const Color(0xFF16A34A).withAlpha(80),
            onChanged: (val) async {
              final db = FirebaseFirestore.instance;
              if (val) {
                await db.collection('users').doc(uid).set({
                  'available': true,
                  'availableUntil': DateTime.now()
                      .add(const Duration(hours: 4))
                      .toIso8601String(),
                }, SetOptions(merge: true));
              } else {
                await db.collection('users').doc(uid).set({
                  'available': false,
                  'availableUntil': DateTime.now()
                      .subtract(const Duration(seconds: 1))
                      .toIso8601String(),
                }, SetOptions(merge: true));
              }
            },
          ),
        ],
      ),
    );
  }
}

// ── Avatar Widget with upload overlay ─────────────────────────────────────

class _AvatarWidget extends StatefulWidget {
  const _AvatarWidget({
    required this.name,
    required this.avatarUrl,
    required this.uid,
    this.size = 70,
  });

  final String name;
  final String avatarUrl;
  final String uid;
  final double size;

  @override
  State<_AvatarWidget> createState() => _AvatarWidgetState();
}

class _AvatarWidgetState extends State<_AvatarWidget> {
  ImageProvider? _cachedProvider;
  String _cachedAvatarUrl = '';
  bool _uploading = false;

  bool get _isOwner =>
      widget.uid == FirebaseAuth.instance.currentUser?.uid;

  ImageProvider? _getProvider(String avatar) {
    if (avatar == _cachedAvatarUrl && _cachedProvider != null) {
      return _cachedProvider;
    }
    _cachedAvatarUrl = avatar;
    if (avatar.startsWith('http://') || avatar.startsWith('https://')) {
      _cachedProvider = CachedNetworkImageProvider(avatar);
    } else if (avatar.startsWith('assets/')) {
      _cachedProvider = AssetImage(avatar);
    } else {
      _cachedProvider = const AssetImage('assets/avatars/a1.png');
    }
    return _cachedProvider;
  }

  Widget _buildBaseAvatar(String avatarUrl) {
    if (avatarUrl.isNotEmpty) {
      return CircleAvatar(
        radius: widget.size / 2,
        backgroundImage: _getProvider(avatarUrl),
        backgroundColor: Colors.transparent,
      );
    }
    // Fallback: initials circle
    final colors = [
      const Color(0xFFC8524A),
      const Color(0xFF7C3AED),
      const Color(0xFF16A34A),
      const Color(0xFF2563EB),
      const Color(0xFFDB2777),
    ];
    final name = widget.name;
    final color =
        colors[name.isEmpty ? 0 : name.codeUnitAt(0) % colors.length];
    final letter = name.isEmpty ? '?' : name[0].toUpperCase();
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Center(
        child: Text(
          letter,
          style: GoogleFonts.sora(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: widget.size * 0.4,
          ),
        ),
      ),
    );
  }

  Future<void> _pickAvatarSource() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Από τη γκαλερί'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Φωτογραφία'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.close),
              title: const Text('Άκυρο'),
              onTap: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    setState(() => _uploading = true);
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ανεβάζεται η φωτογραφία...')),
      );
      await AvatarUploadService.upload(source);
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Η φωτογραφία ενημερώθηκε!'),
            backgroundColor: Color(0xFF16A34A),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Σφάλμα: $e')));
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final base = _buildBaseAvatar(widget.avatarUrl);

    if (!_isOwner) return base;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        base,
        if (_uploading)
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.black38,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          )
        else
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: _pickAvatarSource,
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: const Color(0xFFC8524A),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.camera_alt_outlined,
                  color: Colors.white,
                  size: 13,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ── Portfolio Image Gallery ────────────────────────────────────────────────

class _PortfolioSection extends StatefulWidget {
  const _PortfolioSection({required this.data, required this.uid});

  final Map<String, dynamic> data;
  final String uid;

  @override
  State<_PortfolioSection> createState() => _PortfolioSectionState();
}

class _PortfolioSectionState extends State<_PortfolioSection> {
  bool _uploading = false;

  bool get _isOwner =>
      widget.uid == FirebaseAuth.instance.currentUser?.uid;

  List<String> get _portfolio =>
      List<String>.from(
          (widget.data['portfolio'] as List?)?.cast<String>() ?? []);

  Future<void> _addImage() async {
    final picker = ImagePicker();
    final file =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (file == null || !mounted) return;

    setState(() => _uploading = true);

    try {
      final url = await PortfolioService.uploadImage(file);
      if (url != null) {
        await PortfolioService.addToPortfolio(url);
        if (mounted) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Φωτογραφία προστέθηκε!'),
              backgroundColor: Color(0xFF16A34A),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Σφάλμα κατά την ανέβαση')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Σφάλμα: $e')));
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _confirmRemove(String url) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Διαγραφή φωτογραφίας'),
        content: const Text(
            'Θέλεις να διαγράψεις αυτή τη φωτογραφία από το portfolio σου;'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Άκυρο')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Διαγραφή',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirmed == true) {
      await PortfolioService.removeFromPortfolio(url);
    }
  }

  void _viewImage(List<String> all, int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: PageView.builder(
            controller: PageController(initialPage: index),
            itemCount: all.length,
            itemBuilder: (_, i) => InteractiveViewer(
              child: Center(
                child: CachedNetworkImage(
                    imageUrl: all[i], fit: BoxFit.contain),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final portfolio = _portfolio;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header row
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 20, 0, 10),
          child: Row(
            children: [
              Text(
                'PORTFOLIO',
                style: GoogleFonts.dmSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.sub,
                  letterSpacing: 1.2,
                ),
              ),
              const Spacer(),
              if (_isOwner && portfolio.length < 6)
                _uploading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFFC8524A),
                        ),
                      )
                    : GestureDetector(
                        onTap: _addImage,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDECEA),
                            borderRadius: BorderRadius.circular(8),
                            border:
                                Border.all(color: const Color(0xFFC8524A)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.add_photo_alternate_outlined,
                                  size: 14, color: Color(0xFFC8524A)),
                              const SizedBox(width: 4),
                              Text(
                                'Προσθήκη',
                                style: GoogleFonts.dmSans(
                                  fontSize: 12,
                                  color: const Color(0xFFC8524A),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
            ],
          ),
        ),

        // Content
        if (portfolio.isEmpty)
          Container(
            height: 100,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Center(
              child: Text(
                _isOwner
                    ? 'Πρόσθεσε φωτογραφίες της δουλειάς σου'
                    : 'Κανένα portfolio ακόμα',
                style: GoogleFonts.dmSans(
                    fontSize: 13, color: AppColors.sub),
              ),
            ),
          )
        else
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: portfolio.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final url = portfolio[i];
                return GestureDetector(
                  onLongPress:
                      _isOwner ? () => _confirmRemove(url) : null,
                  onTap: () => _viewImage(portfolio, i),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: CachedNetworkImage(
                      imageUrl: url,
                      width: 100,
                      height: 120,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                          width: 100,
                          height: 120,
                          color: const Color(0xFFF5F5F4)),
                      errorWidget: (_, __, ___) => Container(
                        width: 100,
                        height: 120,
                        color: const Color(0xFFF5F5F4),
                        child: const Icon(Icons.broken_image_outlined,
                            color: Colors.grey),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
