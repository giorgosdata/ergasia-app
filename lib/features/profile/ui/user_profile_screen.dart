import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ergasiagr/services/local/local_auth_service.dart';
import 'package:ergasiagr/services/local/local_store.dart';
import 'package:ergasiagr/app/theme.dart';
import 'package:ergasiagr/core/utils/flags.dart';
import 'package:ergasiagr/core/utils/locale_utils.dart';
import 'package:ergasiagr/core/utils/profile_icons.dart';
import 'package:ergasiagr/features/chat/data/chat_repo.dart';
import 'package:ergasiagr/features/chat/ui/chat_room_screen.dart';
import 'package:ergasiagr/features/report/report_repo.dart';
import 'package:ergasiagr/l10n/app_localizations.dart';

class UserProfileScreen extends StatelessWidget {
  final String userId;
  const UserProfileScreen({super.key, required this.userId});

  // -------------------- helpers --------------------
  String s(dynamic v) => (v ?? '').toString().trim();

  Map<String, dynamic> asMap(dynamic v) {
    if (v is Map) return Map<String, dynamic>.from(v);
    return <String, dynamic>{};
  }

  List<Map<String, dynamic>> asListOfMap(dynamic v) {
    if (v is List) {
      return v
          .whereType<Map>()
          .map((m) => Map<String, dynamic>.from(m))
          .toList();
    }
    return <Map<String, dynamic>>[];
  }

  List<Map<String, dynamic>> spokenList(Map<String, dynamic> u) {
    final sl = u['spokenLanguages'];
    if (sl is List) {
      return sl
          .whereType<Map>()
          .map((m) => Map<String, dynamic>.from(m))
          .toList();
    }
    final legacy = u['spokenLanguage'];
    if (legacy is Map) return [Map<String, dynamic>.from(legacy)];
    return [];
  }

  // -------------------- status line --------------------
  String statusLineFromMap(Map<String, dynamic>? st, AppLocalizations l10n) {
    if (st == null || st.isEmpty) return '';
    final privacy = (st['privacy'] ?? 'open').toString();
    final openToWork = st['openToWork'] == true;
    final newInCity = st['newInCityJobMarket'] == true;
    final hiring = st['hiring'] == true;
    final openToOpportunities = st['openToOpportunities'] == true;
    final parts = <String>[
      privacy == 'private' ? l10n.statusPrivate : l10n.statusOpenShort,
      if (openToWork) l10n.statusOpenToWork,
      if (openToOpportunities) l10n.statusOpenToOpportunities,
      if (newInCity) l10n.statusNewInMarket,
      if (hiring) l10n.statusHiring,
    ];
    return parts.join(' • ');
  }

  // -------------------- header chip (white on orange) --------------------
  Widget _headerChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.22),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.40)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // -------------------- body chip (orange accent) --------------------
  Widget _bodyChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.primary.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryDark,
            ),
          ),
        ],
      ),
    );
  }

  // -------------------- participation badge --------------------
  Map<String, dynamic> _pMap(Map<String, dynamic> u) {
    final p = u['participation'];
    if (p is Map) return Map<String, dynamic>.from(p);
    return <String, dynamic>{};
  }

  int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return 0;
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
      case 'inactive':
      default:
        return AppColors.ratingInactive;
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
          'Το Rating αντικατοπτρίζει πόσο ενεργός και αξιόπιστος είναι ένας χρήστης στην κοινότητα του ergasia.gr.\n\n'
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

  Widget _participationCard(BuildContext context, Map<String, dynamic> u) {
    final p = _pMap(u);
    final badge = (p['badge'] ?? 'Inactive').toString();
    final score = _toInt(p['score100']).clamp(0, 100);
    final color = _badgeColor(badge);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Rating',
                style: GoogleFonts.sora(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => _showRatingInfo(context),
                child: const Icon(Icons.info_outline, size: 16, color: AppColors.sub),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: color.withOpacity(0.28)),
                ),
                child: Text(
                  badge,
                  style: TextStyle(color: color, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$score/100',
                style: GoogleFonts.sora(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: score / 100.0,
              minHeight: 8,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------- UI --------------------
  @override
  Widget build(BuildContext context) {
    final myUid = LocalAuthService.instance.currentUser?.uid;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(
          l10n.profile,
          style: GoogleFonts.sora(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (myUid != null && myUid != userId)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: Colors.white),
              onSelected: (value) async {
                final repo = ReportRepo();
                if (value == 'report') {
                  await repo.reportUser(
                    reportedUid: userId,
                    chatId: 'profile',
                    reason: 'inappropriate_profile',
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        locale == 'el' ? 'Το προφίλ αναφέρθηκε' : 'Profile reported',
                      ),
                    ),
                  );
                } else if (value == 'block') {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(
                        locale == 'el' ? 'Αποκλεισμός χρήστη' : 'Block user',
                      ),
                      content: Text(
                        locale == 'el'
                            ? 'Είσαι σίγουρος ότι θέλεις να αποκλείσεις αυτόν τον χρήστη;'
                            : 'Are you sure you want to block this user?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: Text(locale == 'el' ? 'Άκυρο' : 'Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: Text(locale == 'el' ? 'Αποκλεισμός' : 'Block'),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true) {
                    await repo.blockUser(userId);
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          locale == 'el' ? 'Ο χρήστης αποκλείστηκε' : 'User blocked',
                        ),
                      ),
                    );
                  }
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'report',
                  child: Row(
                    children: [
                      const Icon(Icons.flag_outlined, size: 18),
                      const SizedBox(width: 8),
                      Text(locale == 'el' ? 'Αναφορά' : 'Report'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'block',
                  child: Row(
                    children: [
                      const Icon(Icons.block, size: 18, color: Colors.red),
                      const SizedBox(width: 8),
                      Text(
                        locale == 'el' ? 'Αποκλεισμός' : 'Block',
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: StreamBuilder<LocalDocSnapshot>(
        stream: LocalStore.instance.docStream('users', userId),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snap.data!.exists) {
            return Center(child: Text(l10n.userGeneric));
          }

          final u = snap.data!.data() ?? <String, dynamic>{};

          final status = (u['status'] is Map)
              ? Map<String, dynamic>.from(u['status'] as Map)
              : null;
          final statusLine = statusLineFromMap(status, l10n);

          final rawNick = s(u['nickname']);
          final nickname = rawNick.isNotEmpty ? rawNick : l10n.userGeneric;
          final isBusinessOwner = u['isBusinessOwner'] == true;
          final age = s(u['age']);
          final country = s(u['country']);
          final residence = s(u['residence']);
          final city = s(u['city']);
          final job = s(u['job']);
          final jobSpecialty = s(u['jobSpecialty']);
          final gender = s(u['gender']);
          final avatar = s(u['avatar']);

          final jobDisplay = LocaleUtils.job(job, locale);
          final countryDisplay = LocaleUtils.country(country, locale);
          final residenceDisplay = LocaleUtils.country(residence, locale);
          final genderDisplay = LocaleUtils.gender(gender, locale);
          final cityDisplay = LocaleUtils.city(city, locale);

          final flag = countryToFlagEmoji(country);

          final langs = (u['languages'] is List)
              ? (u['languages'] as List)
                    .map((e) => s(e))
                    .where((x) => x.isNotEmpty)
                    .toList()
              : <String>[];

          final spokenLangs = spokenList(u);

          final work = asMap(u['work']);
          final workCompany = s(work['company']);
          final workCity = s(work['city']);
          final workCountry = s(work['country']);

          final workLine = [
            if (workCompany.isNotEmpty) workCompany,
            if (workCity.isNotEmpty) workCity,
            if (workCountry.isNotEmpty) workCountry,
          ].join(' • ');

          final pastJobs = asListOfMap(u['pastJobs']);

          Widget buildAvatar() {
            if (avatar.startsWith('assets/')) {
              return CircleAvatar(
                radius: 44,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: 41,
                  backgroundImage: AssetImage(avatar),
                ),
              );
            }
            if (avatar.startsWith('http')) {
              return CircleAvatar(
                radius: 44,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: 41,
                  backgroundImage: CachedNetworkImageProvider(avatar),
                ),
              );
            }
            return CircleAvatar(
              radius: 44,
              backgroundColor: Colors.white,
              child: CircleAvatar(
                radius: 41,
                backgroundColor: AppColors.accent2,
                child: const Icon(Icons.person, size: 36, color: AppColors.primary),
              ),
            );
          }

          Widget infoRow(IconData icon, String label, String value) {
            if (value.trim().isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 18, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: DefaultTextStyle.of(context).style,
                        children: [
                          TextSpan(
                            text: '$label: ',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                          TextSpan(
                            text: value,
                            style: const TextStyle(color: AppColors.sub),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          final safeJobIcon = jobIcon(job);
          final showMsgBtn = myUid != null && myUid != userId;

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.only(bottom: showMsgBtn ? 0 : 16),
                  children: [
                    // ── Orange header ──────────────────────────────────────
                    Container(
                      decoration: const BoxDecoration(
                        gradient: AppColors.primaryGradient,
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                      child: Column(
                        children: [
                          buildAvatar(),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (flag.isNotEmpty) ...[
                                Text(flag, style: const TextStyle(fontSize: 20)),
                                const SizedBox(width: 8),
                              ],
                              Flexible(
                                child: Text(
                                  nickname,
                                  style: GoogleFonts.sora(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                genderIcon(gender),
                                size: 18,
                                color: Colors.white70,
                              ),
                            ],
                          ),
                          if (isBusinessOwner) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: Colors.white54),
                              ),
                              child: Text(
                                l10n.businessOwnerBannerTitle,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                          if (statusLine.trim().isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.18),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white38),
                              ),
                              child: Text(
                                statusLine,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              if (age.isNotEmpty)
                                _headerChip(Icons.cake_outlined,
                                    '${l10n.age}: $age'),
                              if (country.isNotEmpty)
                                _headerChip(Icons.flag_outlined, countryDisplay),
                              if (residence.isNotEmpty)
                                _headerChip(Icons.home_outlined, residenceDisplay),
                              if (job.isNotEmpty)
                                _headerChip(safeJobIcon, jobDisplay),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // ── Body ──────────────────────────────────────────────
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _participationCard(context, u),

                          const SizedBox(height: 18),
                          const Divider(),

                          if (workLine.isNotEmpty) ...[
                            infoRow(Icons.business_center_outlined,
                                l10n.workSection, workLine),
                            const SizedBox(height: 6),
                            const Divider(),
                          ],

                          infoRow(Icons.badge_outlined, l10n.job, jobDisplay),
                          if (jobSpecialty.isNotEmpty)
                            infoRow(
                              Icons.medical_services_outlined,
                              locale == 'el' ? 'Ειδικότητα' : 'Specialty',
                              LocaleUtils.specialty(jobSpecialty, locale),
                            ),
                          infoRow(Icons.flag_outlined, l10n.country,
                              countryDisplay),
                          if (residence.isNotEmpty)
                            infoRow(Icons.home_outlined, l10n.filterResidence,
                                residenceDisplay),
                          if (city.isNotEmpty)
                            infoRow(
                              Icons.location_city_outlined,
                              locale == 'el' ? 'Πόλη' : 'City',
                              cityDisplay,
                            ),
                          infoRow(Icons.cake_outlined, l10n.age, age),
                          infoRow(Icons.wc_outlined, l10n.gender, genderDisplay),

                          if (langs.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Text(
                              l10n.languages,
                              style: GoogleFonts.sora(
                                fontWeight: FontWeight.w800,
                                color: AppColors.text,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: langs
                                  .take(8)
                                  .map((l) => _bodyChip(Icons.language, l))
                                  .toList(),
                            ),
                          ],

                          if (spokenLangs.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Text(
                              l10n.spokenLanguages,
                              style: GoogleFonts.sora(
                                fontWeight: FontWeight.w800,
                                color: AppColors.text,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...spokenLangs.take(10).map((m) {
                              final name = s(m['name']);
                              final level = s(m['level']);
                              final line = [
                                if (name.isNotEmpty) name,
                                if (level.isNotEmpty) level,
                              ].join(' • ');
                              if (line.isEmpty) return const SizedBox.shrink();
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    border:
                                        Border.all(color: AppColors.border),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    line,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.text,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],

                          Builder(builder: (_) {
                            final createdAtStr = u['createdAt'];
                            if (createdAtStr is! String) {
                              return const SizedBox.shrink();
                            }
                            final dt = DateTime.tryParse(createdAtStr);
                            if (dt == null) return const SizedBox.shrink();
                            final months = locale == 'el'
                                ? [
                                    'Ιαν', 'Φεβ', 'Μαρ', 'Απρ', 'Μαϊ',
                                    'Ιουν', 'Ιουλ', 'Αυγ', 'Σεπ', 'Οκτ',
                                    'Νοε', 'Δεκ'
                                  ]
                                : [
                                    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                                    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
                                  ];
                            return infoRow(
                              Icons.calendar_today_outlined,
                              l10n.memberSince,
                              '${months[dt.month - 1]} ${dt.year}',
                            );
                          }),

                          if (pastJobs.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Text(
                              l10n.pastJobsTitle,
                              style: GoogleFonts.sora(
                                fontWeight: FontWeight.w800,
                                color: AppColors.text,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...pastJobs.take(3).map((p) {
                              final title = s(p['title']);
                              final sector = s(p['sector']);
                              final city = s(p['city']);
                              final country = s(p['country']);
                              final line = [
                                if (title.isNotEmpty) title,
                                if (sector.isNotEmpty) '($sector)',
                                if (city.isNotEmpty) city,
                                if (country.isNotEmpty) country,
                              ].join(' • ');
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    border:
                                        Border.all(color: AppColors.border),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    line.isNotEmpty ? line : '—',
                                    style:
                                        const TextStyle(color: AppColors.text),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (showMsgBtn)
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.chat_bubble_outline),
                        label: Text(l10n.ctaSendMessage),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          textStyle: GoogleFonts.sora(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onPressed: () async {
                          final chatId =
                              await ChatRepo().getOrCreateChat(userId);
                          if (!context.mounted) return;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatRoomScreen(chatId: chatId),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
