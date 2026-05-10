import 'dart:math';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:mixalis_app/core/utils/flags.dart';
import 'package:mixalis_app/core/utils/locale_utils.dart';
import 'package:mixalis_app/core/utils/profile_icons.dart';
import 'package:mixalis_app/core/utils/avatar_map.dart';
import 'package:mixalis_app/features/chat/data/chat_repo.dart';
import 'package:mixalis_app/features/chat/ui/chat_room_screen.dart';
import 'package:mixalis_app/features/map/ui/map_screen.dart';
import 'package:mixalis_app/features/profile/ui/user_profile_screen.dart';
import 'package:mixalis_app/core/widgets/job_timer_widget.dart';
import 'package:mixalis_app/core/widgets/job_search_picker.dart';
import 'package:mixalis_app/app/theme.dart';
import 'package:mixalis_app/features/profile/ui/settings_screen.dart';

// ✅ l10ncta
import 'package:mixalis_app/l10n/app_localizations.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onGoToJobs});

  final VoidCallback? onGoToJobs;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _selectedCountry;
  String? _selectedResidence;
  String? _selectedJob;
  int _refreshKey = 0;
  bool _hideJobsBanner = false;

  // Pagination — without this we'd stream every user matching the limit
  // bound, which is expensive at scale. Grows on scroll via _onScroll.
  //
  // NOTE: with the current ~100-user community we load 300 in one shot so
  // the visible count doesn't jump as the user scrolls (it would go from
  // "17 users" to "44 users" mid-scroll which read like a bug). Bring the
  // page size back down to ~50 once the collection grows past a few
  // hundred users.
  static const int _userPageSize = 300;
  int _userPageLimit = _userPageSize;
  bool _userHasMoreLikely = true;
  late final ScrollController _userScroll;

  @override
  void initState() {
    super.initState();
    _userScroll = ScrollController()..addListener(_onUserScroll);
  }

  @override
  void dispose() {
    _userScroll.removeListener(_onUserScroll);
    _userScroll.dispose();
    super.dispose();
  }

  void _onUserScroll() {
    if (!_userScroll.hasClients || !_userHasMoreLikely) return;
    final pos = _userScroll.position;
    if (pos.pixels >= pos.maxScrollExtent - 800) {
      if (mounted) setState(() => _userPageLimit += _userPageSize);
    }
  }

  // -------------------- helpers --------------------
  String s(dynamic v) => (v ?? '').toString().trim();

  String normKey(String v) =>
      v.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  Map<String, dynamic> _asMap(dynamic v) {
    if (v is Map) return Map<String, dynamic>.from(v);
    return <String, dynamic>{};
  }

  String cleanName(String v) {
    final x = v.trim();
    if (x.isEmpty) return '';
    if (x.length <= 2) return '';
    return x;
  }

  // -------------------- profile completion --------------------
  bool profileComplete(Map<String, dynamic> u) {
    final ageOk = (u['age'] is int) || int.tryParse(s(u['age'])) != null;
    final countryOk = s(u['country']).isNotEmpty;
    final jobOk = s(u['job']).isNotEmpty;
    final genderOk = s(u['gender']).isNotEmpty;
    final residenceOk = s(u['residence']).isNotEmpty;
    final langs = u['languages'];
    final languagesOk = (langs is List) && langs.isNotEmpty;
    return ageOk &&
        countryOk &&
        jobOk &&
        genderOk &&
        residenceOk &&
        languagesOk;
  }

  // -------------------- STATUS LINE + CTA --------------------
  String statusLineFrom(Map<String, dynamic>? st, AppLocalizations l10n) {
    final m = st ?? {};

    final privacy = (m['privacy'] ?? 'open').toString();
    if (privacy == 'private') return l10n.statusPrivate;

    final hiring = m['hiring'] == true;
    final openToWork = m['openToWork'] == true;
    final newInCity = m['newInCityJobMarket'] == true;
    final openToopportunities = m['openToOpportunities'] == true;

    if (hiring) return l10n.statusHiring;
    if (openToWork) return l10n.statusOpenToWork;
    if (newInCity) return l10n.statusNewInMarket;
    if (openToopportunities) return l10n.statusOpenToOpportunities;

    return '';
  }

  String ctaTextFromStatus(Map<String, dynamic>? st, AppLocalizations l10n) {
    final m = st ?? {};
    final privacy = (m['privacy'] ?? 'open').toString();
    if (privacy == 'private') return l10n.ctaSendMessage;

    final hiring = m['hiring'] == true;
    final openToWork = m['openToWork'] == true;
    final newInCity = m['newInCityJobMarket'] == true;
    final openToopportunities = m['openToOpportunities'] == true;

    if (hiring) return l10n.ctaHiring;
    if (openToWork) return l10n.ctaLookingForJob;
    if (newInCity) return l10n.ctaNewInMarket;
    if (openToopportunities) return l10n.ctaOpenToOpportunities;

    return l10n.ctaSendMessage;
  }

  // ✅ Language flag mapper (data values are English labels in Firestore)
  String flagForLang(String l) {
    switch (l) {
      case 'Greek':
        return '🇬🇷';
      case 'English':
        return '🇬🇧';
      case 'Albanian':
        return '🇦🇱';
      case 'Arabic':
        return '🇸🇦';
      case 'Bulgarian':
        return '🇧🇬';
      case 'French':
        return '🇫🇷';
      case 'German':
        return '🇩🇪';
      case 'Italian':
        return '🇮🇹';
      case 'Romanian':
        return '🇷🇴';
      case 'Russian':
        return '🇷🇺';
      case 'Spanish':
        return '🇪🇸';
      case 'Turkish':
        return '🇹🇷';
      case 'Ukrainian':
        return '🇺🇦';
      case 'Syrian Arabic':
        return '🇸🇾';
      case 'Persian':
        return '🇮🇷';
      case 'Urdu':
        return '🇵🇰';
      default:
        return '';
    }
  }

  // -------------------- distance helpers --------------------
  double _deg2rad(double deg) => deg * (pi / 180.0);

  double _distanceKm(double lat1, double lon1, double lat2, double lon2) {
    const earthRadiusKm = 6371.0;
    final dLat = _deg2rad(lat2 - lat1);
    final dLon = _deg2rad(lon2 - lon1);

    final a =
        (sin(dLat / 2) * sin(dLat / 2)) +
        cos(_deg2rad(lat1)) *
            cos(_deg2rad(lat2)) *
            (sin(dLon / 2) * sin(dLon / 2));

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadiusKm * c;
  }

  String formatDistance(double km) {
    if (km < 1) return '${(km * 1000).round()} m';
    if (km < 10) return '${km.toStringAsFixed(1)} km';
    return '${km.round()} km';
  }

  // -------------------- Help dialog --------------------
  void _showFiltersSheet(BuildContext context, AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.85,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          l10n.filters,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                        ),
                        const Spacer(),
                        if (_selectedCountry != null || _selectedJob != null || _selectedResidence != null)
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _selectedCountry = null;
                                _selectedJob = null;
                                _selectedResidence = null;
                              });
                              setLocal(() {});
                            },
                            child: Text(l10n.clearFilters),
                          ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 12),
                            _buildCountryFilter(l10n),
                            const SizedBox(height: 12),
                            _buildResidenceFilter(l10n),
                            const SizedBox(height: 12),
                            _buildJobFilter(l10n),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: EdgeInsets.fromLTRB(0, 12, 0, MediaQuery.of(ctx).padding.bottom + 12),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(l10n.apply),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showHelpDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.usageInstructions,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 16),

                      _helpSection(
                        icon: Icons.people_outline,
                        title: l10n.helpUsersListTitle,
                        body: l10n.helpUsersListBody,
                      ),
                      const SizedBox(height: 12),

                      _helpSection(
                        icon: Icons.filter_list,
                        title: l10n.helpFiltersTitle,
                        body: l10n.helpFiltersBody,
                      ),
                      const SizedBox(height: 12),

                      _helpSection(
                        icon: Icons.fiber_new,
                        title: l10n.helpNewBadgeTitle,
                        body: l10n.helpNewBadgeBody,
                      ),
                      const SizedBox(height: 12),

                      _helpSection(
                        icon: Icons.timer_outlined,
                        title: l10n.helpTimerTitle,
                        body: l10n.helpTimerBody,
                      ),
                      const SizedBox(height: 12),

                      _helpSection(
                        icon: Icons.chat_bubble_outline,
                        title: l10n.helpSendMsgTitle,
                        body: l10n.helpSendMsgBody,
                      ),
                      const SizedBox(height: 12),

                      _helpSection(
                        icon: Icons.work_outline,
                        title: l10n.helpJobPostsTitle,
                        body: l10n.helpJobPostsBody,
                      ),
                      const SizedBox(height: 12),

                      _helpSection(
                        icon: Icons.map_outlined,
                        title: l10n.helpMapTitle,
                        body: l10n.helpMapBody,
                      ),
                      const SizedBox(height: 12),

                      _helpSection(
                        icon: Icons.person_outline,
                        title: l10n.helpProfileTitle,
                        body: l10n.helpProfileBody,
                      ),

                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(ctx);
                            _showIconsLegend(context);
                          },
                          icon: const Icon(Icons.emoji_symbols_outlined),
                          label: Text(l10n.iconsGuide),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: 6,
                top: 6,
                child: IconButton(
                  icon: const Icon(Icons.close, size: 28),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showIconsLegend(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sections = [
      {
        'title': 'Αγγελίες & Status',
        'items': [
          (
            Icons.campaign,
            AppColors.statusHiringFg,
            'Hiring',
            'Ο χρήστης έχει αγγελία ζήτησης προσωπικού. Πάτα για λεπτομέρειες.',
          ),
          (
            Icons.search,
            AppColors.statusOpenToWorkFg,
            'Job Seeking',
            'Ο χρήστης αναζητά εργασία. Πάτα για λεπτομέρειες.',
          ),
          (
            Icons.timer_outlined,
            AppColors.ratingRookie,
            'Χρονόμετρο',
            'Countdown 1 ώρας — πότε ανανεώνεται η αγγελία.',
          ),
          (
            Icons.location_city,
            AppColors.statusNewInCityFg,
            'Νέος στην αγορά',
            'Καινούριος στην περιοχή — ψάχνει δουλειά εκεί.',
          ),
          (
            Icons.lock_outline,
            AppColors.statusPrivateFg,
            'Ιδιωτικό προφίλ',
            'Ο χρήστης έχει κρυφό προφίλ.',
          ),
        ],
      },
      {
        'title': 'Πληροφορίες χρήστη',
        'items': [
          (
            Icons.location_on_outlined,
            AppColors.deepTeal,
            'Απόσταση',
            'Πόσο μακριά βρίσκεται ο χρήστης από σένα.',
          ),
          (
            Icons.language,
            AppColors.primaryBlue,
            'Γλώσσες',
            'Γλώσσες που μιλά ο χρήστης.',
          ),
          (
            Icons.business,
            AppColors.deepTeal,
            'Εταιρία',
            'Εταιρία στην οποία εργάζεται αυτή τη στιγμή.',
          ),
          (Icons.male, Colors.blue, 'Άνδρας', 'Φύλο: άνδρας.'),
          (Icons.female, Colors.pink, 'Γυναίκα', 'Φύλο: γυναίκα.'),
          (
            Icons.transgender,
            Colors.purple,
            'Άλλο φύλο',
            'Φύλο: άλλο / μη δυαδικό.',
          ),
        ],
      },
      {
        'title': 'Κατηγορίες επαγγελμάτων',
        'items': [
          (
            Icons.computer,
            Colors.cyan,
            'Τεχνολογία / IT',
            'Software engineer, developer, DevOps κ.ά.',
          ),
          (
            Icons.palette,
            Colors.deepOrange,
            'Σχεδιασμός',
            'Designer, γραφίστας, UI/UX κ.ά.',
          ),
          (
            Icons.medical_services,
            Colors.red,
            'Υγεία',
            'Γιατρός, νοσηλευτής, φαρμακοποιός κ.ά.',
          ),
          (
            Icons.school,
            Colors.green,
            'Εκπαίδευση',
            'Καθηγητής, δάσκαλος, καθηγητής πανεπιστημίου κ.ά.',
          ),
          (
            Icons.restaurant,
            Colors.orange,
            'Εστίαση',
            'Chef, μάγειρας, σερβιτόρος, barista κ.ά.',
          ),
          (
            Icons.local_shipping,
            Colors.blueGrey,
            'Μεταφορές / Delivery',
            'Οδηγός, courier, logistics κ.ά.',
          ),
          (
            Icons.handyman,
            Colors.brown,
            'Τεχνικά επαγγέλματα',
            'Ηλεκτρολόγος, υδραυλικός, μηχανικός κ.ά.',
          ),
          (
            Icons.account_balance,
            Colors.indigo,
            'Οικονομικά / Τράπεζα',
            'Λογιστής, οικονομικός αναλυτής, τραπεζικός κ.ά.',
          ),
          (
            Icons.photo_camera,
            Colors.deepPurple,
            'Φωτογραφία / Βίντεο',
            'Φωτογράφος, βιντεογράφος κ.ά.',
          ),
          (
            Icons.theater_comedy,
            Colors.pink,
            'Τέχνες',
            'Μουσικός, ηθοποιός κ.ά.',
          ),
          (
            Icons.work_outline,
            Colors.grey,
            'Άλλο επάγγελμα',
            'Γενικό εικονίδιο για επαγγέλματα που δεν ανήκουν σε κατηγορία.',
          ),
        ],
      },
    ];

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 20, 14, 14),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.iconsGuide,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Τι σημαίνει το κάθε εικονίδιο στην εφαρμογή.',
                      style: TextStyle(fontSize: 13, color: Colors.black54),
                    ),
                    const SizedBox(height: 16),
                    for (final section in sections) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          section['title'] as String,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      for (final item in section['items'] as List) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: (item.$2 as Color).withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  item.$1 as IconData,
                                  size: 20,
                                  color: item.$2 as Color,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.$3 as String,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      item.$4 as String,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        height: 1.4,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                    ],
                  ],
                ),
              ),
            ),
            Positioned(
              right: 6,
              top: 6,
              child: IconButton(
                icon: const Icon(Icons.close, size: 28),
                onPressed: () => Navigator.pop(ctx),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _helpSection({
    required IconData icon,
    required String title,
    required String body,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(body, style: const TextStyle(fontSize: 13, height: 1.4)),
            ],
          ),
        ),
      ],
    );
  }

  // -------------------- lists --------------------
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
    'Software Engineer',
    'Mobile Developer',
    'Web Developer',
    'UI/UX Designer',
    'Graphic Designer',
    'Product Manager',
    'Project Manager',
    'Data Analyst',
    'Data Scientist',
    'DevOps Engineer',
    'Cybersecurity Specialist',
    'QA Tester',
    'IT Support',
    'Network Engineer',
    'Cloud Engineer',
    'Doctor',
    'Nurse',
    'Pharmacist',
    'Dentist',
    'Physiotherapist',
    'Psychologist',
    'Veterinarian',
    'Teacher',
    'Professor',
    'Tutor',
    'Translator',
    'Writer',
    'Journalist',
    'Lawyer',
    'Accountant',
    'Financial Analyst',
    'Banker',
    'Real Estate Agent',
    'HR Specialist',
    'Recruiter',
    'Sales Representative',
    'Marketing Specialist',
    'Social Media Manager',
    'Customer Support',
    'Chef',
    'Cook',
    'Barista',
    'Bartender',
    'Waiter',
    'Hotel Receptionist',
    'Tour Guide',
    'Electrician',
    'Plumber',
    'Carpenter',
    'Mechanic',
    'Construction Worker',
    'Architect',
    'Civil Engineer',
    'Painter',
    'Welder',
    'Driver',
    'Taxi Driver',
    'Bus Driver',
    'Car Driver',
    'Truck Driver',
    'Train Driver',
    'Delivery Rider',
    'Warehouse Worker',
    'Logistics Coordinator',
    'Fitness Coach',
    'Personal Trainer',
    'Athlete',
    'Photographer',
    'Videographer',
    'Musician',
    'Actor',
    'Entrepreneur',
    'Freelancer',
    'Consultant',
  ];

  // -------------------- status badge --------------------
  Widget _statusBadge(Map<String, dynamic> st, String label) {
    final hiring = st['hiring'] == true;
    final openToWork = st['openToWork'] == true;
    final newInCity = st['newInCityJobMarket'] == true;
    final privacy = (st['privacy'] ?? 'open').toString();
    final openToopportunities = st['openToOpportunities'] == true;

    final Color bg;
    final Color fg;
    final IconData icon;

    if (hiring) {
      bg = AppColors.statusHiringBg;
      fg = AppColors.statusHiringFg;
      icon = Icons.campaign;
    } else if (openToWork) {
      bg = AppColors.statusOpenToWorkBg;
      fg = AppColors.statusOpenToWorkFg;
      icon = Icons.search;
    } else if (openToopportunities) {
      bg = AppColors.statusOpenToOppBg;
      fg = AppColors.statusOpenToOppFg;
      icon = Icons.lightbulb_outline;
    } else if (newInCity) {
      bg = AppColors.statusNewInCityBg;
      fg = AppColors.statusNewInCityFg;
      icon = Icons.location_city;
    } else if (privacy == 'private') {
      bg = AppColors.statusPrivateBg;
      fg = AppColors.statusPrivateFg;
      icon = Icons.lock_outline;
    } else {
      bg = const Color(0xFFF5F5F5);
      fg = Colors.black54;
      icon = Icons.info_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------- searchable country filter --------------------
  Widget _buildCountryFilter(AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).languageCode;
    final countriesSorted = [...kCountries]
      ..sort((a, b) => LocaleUtils.country(a, locale).compareTo(LocaleUtils.country(b, locale)));
    final displayText = _selectedCountry != null
        ? LocaleUtils.country(_selectedCountry!, locale)
        : l10n.allFem;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () async {
        final result = await showJobPickerSheet(
          context,
          items: countriesSorted,
          labelBuilder: (c) => LocaleUtils.country(c, locale),
          currentValue: _selectedCountry,
          includeNull: true,
          nullLabel: l10n.allFem,
          searchHint: l10n.searchCountry,
        );
        if (result == null) return;
        setState(() => _selectedCountry = result.isEmpty ? null : result);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l10n.filterCountry,
          labelStyle: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: Colors.black.withValues(alpha: 0.72),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                displayText,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  height: 1.15,
                ),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded),
          ],
        ),
      ),
    );
  }

  // -------------------- searchable residence filter --------------------
  Widget _buildResidenceFilter(AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).languageCode;
    final countriesSorted = [...kCountries]
      ..sort((a, b) => LocaleUtils.country(a, locale).compareTo(LocaleUtils.country(b, locale)));
    final displayText = _selectedResidence != null
        ? LocaleUtils.country(_selectedResidence!, locale)
        : l10n.allFem;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () async {
        final result = await showJobPickerSheet(
          context,
          items: countriesSorted,
          labelBuilder: (c) => LocaleUtils.country(c, locale),
          currentValue: _selectedResidence,
          includeNull: true,
          nullLabel: l10n.allFem,
          searchHint: l10n.searchCountry,
        );
        if (result == null) return;
        setState(() => _selectedResidence = result.isEmpty ? null : result);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l10n.filterResidence,
          labelStyle: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: Colors.black.withValues(alpha: 0.72),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                displayText,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  height: 1.15,
                ),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded),
          ],
        ),
      ),
    );
  }

  // -------------------- searchable job filter --------------------
  Widget _buildJobFilter(AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).languageCode;
    final jobsSorted = [...kJobs]
      ..sort((a, b) => LocaleUtils.job(a, locale).compareTo(LocaleUtils.job(b, locale)));
    final displayText = _selectedJob != null
        ? LocaleUtils.job(_selectedJob!, locale)
        : l10n.allNeut;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () async {
        final result = await showJobPickerSheet(
          context,
          items: jobsSorted,
          labelBuilder: (j) => LocaleUtils.job(j, locale),
          currentValue: _selectedJob,
          includeNull: true,
          nullLabel: l10n.allNeut,
          searchHint: l10n.searchJob,
        );
        if (result == null) return; // dismissed
        setState(() => _selectedJob = result.isEmpty ? null : result);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l10n.filterJob,
          labelStyle: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: Colors.black.withValues(alpha: 0.72),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                displayText,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                  height: 1.15,
                ),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded),
          ],
        ),
      ),
    );
  }

  // ✅ Nice dropdown builder for filters
  Widget _filterDropdown<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      icon: const Icon(Icons.keyboard_arrow_down_rounded),
      style: const TextStyle(
        fontSize: 15.5,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
        height: 1.15,
      ),
      dropdownColor: Colors.white,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: Colors.black.withValues(alpha: 0.72),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: Colors.blue.withValues(alpha: 0.35),
            width: 1.4,
          ),
        ),
      ),
      items: items,
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final myUid = uid;
    final repo = ChatRepo();

    return Scaffold(
      backgroundColor: Colors.transparent,
      // The previous implementation streamed the entire job_posts collection
      // just to build a userId→latestPost map. Replaced by the denormalized
      // `latestJobPost` field on each user doc (kept in sync by the
      // onNewJobPost / onJobPostDeleted Cloud Functions in functions/index.js).
      body: Builder(
        builder: (context) {
          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .orderBy('createdAt', descending: true)
                .limit(_userPageLimit)
                .snapshots(),
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snap.data!.docs;
              if (docs.length < _userPageLimit) {
                _userHasMoreLikely = false;
              } else {
                _userHasMoreLikely = true;
              }

              // --- My data ---
              final myDoc = docs.where((d) => d.id == myUid).toList();
              final myData = myDoc.isNotEmpty
                  ? myDoc.first.data()
                  : <String, dynamic>{};

              // --- My location ---
              final myGeo = myData['geo'];
              double? myLat;
              double? myLng;
              if (myGeo is GeoPoint) {
                myLat = myGeo.latitude;
                myLng = myGeo.longitude;
              }

              // --- All users (including self, only complete) ---
              final completeOthers = docs
                  .where((d) => profileComplete(d.data()))
                  .toList();

              // --- Filters ---
              final users = completeOthers.where((doc) {
                final u = doc.data();
                final c = s(u['country']);
                final j = s(u['job']);
                final r = s(u['residence']);

                final cKey = s(u['countryKey']).isNotEmpty
                    ? s(u['countryKey'])
                    : normKey(c);
                final jKey = s(u['jobKey']).isNotEmpty
                    ? s(u['jobKey'])
                    : normKey(j);
                final rKey = normKey(r);

                final selectedCountryKey = _selectedCountry == null
                    ? null
                    : normKey(_selectedCountry!);
                final selectedJobKey = _selectedJob == null
                    ? null
                    : normKey(_selectedJob!);
                final selectedResidenceKey = _selectedResidence == null
                    ? null
                    : normKey(_selectedResidence!);

                final okJob = selectedJobKey == null || jKey == selectedJobKey;

                final bool okLocation;
                if (selectedCountryKey != null && selectedResidenceKey != null) {
                  // Both selected → OR: show users matching either condition
                  okLocation = cKey == selectedCountryKey || rKey == selectedResidenceKey;
                } else {
                  okLocation =
                      (selectedCountryKey == null || cKey == selectedCountryKey) &&
                      (selectedResidenceKey == null || rKey == selectedResidenceKey);
                }

                return okLocation && okJob;
              }).toList();

              return Column(
                children: [
                  // -------- Custom Header --------
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 8, 4),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              'assets/logo/logo_hex.png',
                              height: 34,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'REPOSE',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 17,
                              color: Colors.white,
                            ),
                          ),
                          const Spacer(),
                          // Filters button
                          TextButton.icon(
                            onPressed: () => _showFiltersSheet(context, l10n),
                            icon: Icon(
                              Icons.tune,
                              size: 18,
                              color: (_selectedCountry != null || _selectedJob != null || _selectedResidence != null)
                                  ? AppColors.accentGreen
                                  : Colors.white,
                            ),
                            label: Text(
                              l10n.filters,
                              style: TextStyle(
                                color: (_selectedCountry != null || _selectedJob != null || _selectedResidence != null)
                                    ? AppColors.accentGreen
                                    : Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.map, color: Colors.white),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const MapScreen()),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.info_outline, color: Colors.white),
                            onPressed: () => _showHelpDialog(context),
                          ),
                          IconButton(
                            icon: const Icon(Icons.settings_outlined, color: Colors.white),
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const SettingsScreen()),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Active filter chips
                  if (_selectedCountry != null || _selectedJob != null || _selectedResidence != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                      child: Row(
                        children: [
                          if (_selectedCountry != null)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Chip(
                                label: Text(_selectedCountry!, style: const TextStyle(fontSize: 12)),
                                deleteIcon: const Icon(Icons.close, size: 14),
                                onDeleted: () => setState(() => _selectedCountry = null),
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: EdgeInsets.zero,
                              ),
                            ),
                          if (_selectedResidence != null)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Chip(
                                label: Text(_selectedResidence!, style: const TextStyle(fontSize: 12)),
                                deleteIcon: const Icon(Icons.close, size: 14),
                                onDeleted: () => setState(() => _selectedResidence = null),
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: EdgeInsets.zero,
                              ),
                            ),
                          if (_selectedJob != null)
                            Expanded(
                              child: Chip(
                                label: Text(_selectedJob!, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                                deleteIcon: const Icon(Icons.close, size: 14),
                                onDeleted: () => setState(() => _selectedJob = null),
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: EdgeInsets.zero,
                              ),
                            ),
                        ],
                      ),
                    ),

                  // -------- Jobs promo banner --------
                  if (!_hideJobsBanner)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.primaryBlue,
                              AppColors.accentGreen,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryBlue.withValues(
                                alpha: 0.22,
                              ),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.work_outline_rounded,
                                  size: 24,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.jobsBannerTitle,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      l10n.jobsBannerSubtitle,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.white70,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppColors.primaryBlue,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 7,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  textStyle: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () => widget.onGoToJobs?.call(),
                                child: Text(l10n.jobsBannerButton),
                              ),
                              const SizedBox(width: 4),
                              IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  size: 18,
                                  color: Colors.white70,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () =>
                                    setState(() => _hideJobsBanner = true),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),


                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 2, 12, 2),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        l10n.usersCount(users.length),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: Colors.white70),
                      ),
                    ),
                  ),

                  const Divider(height: 1, color: Colors.white24),

                  // -------- List --------
                  Expanded(
                    child: users.isEmpty
                        ? Center(child: Text(l10n.noUsersFoundWithFilters))
                        : RefreshIndicator(
                            onRefresh: () async =>
                                setState(() => _refreshKey++),
                            child: ListView.separated(
                              key: ValueKey(_refreshKey),
                              controller: _userScroll,
                              padding: const EdgeInsets.only(bottom: 80),
                              itemCount: users.length +
                                  (_userHasMoreLikely ? 1 : 0),
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, i) {
                                if (i >= users.length) {
                                  return const Padding(
                                    padding:
                                        EdgeInsets.symmetric(vertical: 16),
                                    child: Center(
                                      child: SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2),
                                      ),
                                    ),
                                  );
                                }
                                final doc = users[i];
                                final u = doc.data();
                                final userId = doc.id;

                                final st = _asMap(u['status']);
                                final statusLine = statusLineFrom(st, l10n);
                                final ctaText = ctaTextFromStatus(st, l10n);
                                final isOwner = u['isBusinessOwner'] == true;

                                final nicknameRaw = s(u['nickname']);
                                final nickname = cleanName(nicknameRaw);
                                final title = nickname.isNotEmpty
                                    ? nickname
                                    : l10n.userGeneric;

                                final age = s(u['age']);
                                final country = s(u['country']);
                                final residence = s(u['residence']);
                                final city = s(u['city']);
                                final job = s(u['job']);
                                final gender = s(u['gender']);

                                final locale = Localizations.localeOf(context).languageCode;
                                final jobDisplay = LocaleUtils.job(job, locale);
                                final residenceDisplay = LocaleUtils.country(residence, locale);

                                final flag = countryToFlagEmoji(country);

                                final work = (u['work'] is Map)
                                    ? Map<String, dynamic>.from(
                                        u['work'] as Map,
                                      )
                                    : <String, dynamic>{};
                                final company = s(work['company']);

                                final langs = (u['languages'] is List)
                                    ? (u['languages'] as List)
                                          .map((e) => s(e))
                                          .where(
                                            (x) => x.isNotEmpty && x.length > 2,
                                          )
                                          .toList()
                                    : <String>[];

                                final avatar = s(u['avatar']);

                                Widget buildAvatar() {
                                  if (avatar.startsWith('assets/')) {
                                    return CircleAvatar(
                                      backgroundImage: AssetImage(avatar),
                                    );
                                  }
                                  if (avatar.startsWith('http')) {
                                    return CircleAvatar(
                                      backgroundImage:
                                          CachedNetworkImageProvider(avatar),
                                    );
                                  }
                                  // auto avatar based on job + gender
                                  final autoAvatar = avatarForJobGender(
                                    job,
                                    gender,
                                  );
                                  if (autoAvatar != null) {
                                    return CircleAvatar(
                                      backgroundImage: AssetImage(autoAvatar),
                                    );
                                  }
                                  return const CircleAvatar(
                                    child: Icon(Icons.person),
                                  );
                                }

                                // distance
                                String? distanceLabel;
                                if (myLat != null && myLng != null) {
                                  final g = u['geo'];
                                  if (g is GeoPoint) {
                                    final km = _distanceKm(
                                      myLat,
                                      myLng,
                                      g.latitude,
                                      g.longitude,
                                    );
                                    distanceLabel = formatDistance(km);
                                  }
                                }

                                final safeJobIcon = jobIcon(job);

                                final langsPretty = langs
                                    .take(3)
                                    .map((l) => '${flagForLang(l)} ${LocaleUtils.language(l, locale)}')
                                    .join('  •  ');

                                return ListTile(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            UserProfileScreen(userId: userId),
                                      ),
                                    );
                                  },
                                  leading: buildAvatar(),
                                  title: Row(
                                    children: [
                                      if (flag.isNotEmpty)
                                        Text(
                                          flag,
                                          style: const TextStyle(fontSize: 18),
                                        ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(genderIcon(gender), size: 16),
                                    ],
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        [
                                          if (age.isNotEmpty) '${l10n.age}: $age',
                                          if (distanceLabel != null)
                                            '📍 $distanceLabel',
                                        ].join(' · '),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      if (isOwner) ...[
                                        const SizedBox(height: 2),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFFF8E1),
                                            borderRadius: BorderRadius.circular(5),
                                            border: Border.all(color: const Color(0xFFFFB300), width: 1),
                                          ),
                                          child: const Text(
                                            '👑 Επιχείρηση',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFFE65100),
                                            ),
                                          ),
                                        ),
                                      ],
                                      if (statusLine.trim().isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          statusLine,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 2),
                                      if (job.isNotEmpty)
                                        Row(
                                          children: [
                                            Icon(safeJobIcon, size: 16),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                jobDisplay,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      if (company.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.business,
                                              size: 15,
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                '${l10n.company}: $company',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                      if (residence.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.home_outlined,
                                              size: 15,
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                '${l10n.filterResidence}: $residenceDisplay',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                      if (city.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.location_city_outlined,
                                              size: 15,
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                city,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                      if (langsPretty.isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 2,
                                          ),
                                          child: Text(
                                            '🗣 $langsPretty',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  trailing: Builder(
                                    builder: (_) {
                                      final isMe = userId == myUid;

                                      if (isMe) {
                                        return SizedBox(
                                          height: 24,
                                          child: ElevatedButton(
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      UserProfileScreen(
                                                        userId: userId,
                                                      ),
                                                ),
                                              );
                                            },
                                            style: ElevatedButton.styleFrom(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                  ),
                                              tapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                              visualDensity:
                                                  const VisualDensity(
                                                    horizontal: -4,
                                                    vertical: -4,
                                                  ),
                                              backgroundColor:
                                                  AppColors.deepTeal,
                                            ),
                                            child: Text(
                                              l10n.me,
                                              maxLines: 1,
                                              style: const TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        );
                                      }

                                      final isHiringStatus =
                                          st['hiring'] == true;
                                      final isPrivate =
                                          st['privacy'] == 'private';
                                      // Read denormalized latest job post from
                                      // the user doc (written by Cloud
                                      // Function onNewJobPost / cleared by
                                      // onJobPostDeleted).
                                      final ljp = u['latestJobPost'];
                                      Timestamp? timerCreatedAt;
                                      bool showJobTimer = false;
                                      if (ljp is Map) {
                                        final timerEnabled =
                                            ljp['timerEnabled'] != false;
                                        final jCreatedAt =
                                            ljp['createdAt'] is Timestamp
                                            ? ljp['createdAt'] as Timestamp
                                            : null;
                                        showJobTimer =
                                            ljp['type']
                                                    ?.toString()
                                                    .toLowerCase() ==
                                                'hiring' &&
                                            timerEnabled &&
                                            jCreatedAt != null;
                                        timerCreatedAt = jCreatedAt;
                                      }
                                      // Σύνολο ύψους: NEW(11) + gap(2) + button(26) + gap(2) + timer(10) = 51px ≤ 56px
                                      return Column(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          if (isHiringStatus) ...[
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 5,
                                                    vertical: 0,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.red,
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              child: const Text(
                                                'NEW',
                                                style: TextStyle(
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w900,
                                                  color: Colors.white,
                                                  letterSpacing: 0.5,
                                                  height: 1.2,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 1),
                                          ],
                                          if (isPrivate)
                                            _PrivateBadge(
                                              isEl: Localizations.localeOf(
                                                    context,
                                                  ).languageCode ==
                                                  'el',
                                            )
                                          else
                                            ElevatedButton(
                                              onPressed: () async {
                                                final isEl =
                                                    Localizations.localeOf(
                                                          context,
                                                        ).languageCode ==
                                                        'el';
                                                try {
                                                  final chatId = await repo
                                                      .getOrCreateChat(userId);
                                                  if (!context.mounted) return;
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) =>
                                                          ChatRoomScreen(
                                                            chatId: chatId,
                                                          ),
                                                    ),
                                                  );
                                                } on FirebaseException catch (
                                                  _
                                                ) {
                                                  // We already hide the
                                                  // send-message button for
                                                  // known-private users via
                                                  // the badge, so any
                                                  // permission-denied here
                                                  // is most likely a broken
                                                  // chat doc with stale
                                                  // members (see
                                                  // chat_repo.getOrCreateChat).
                                                  // Show a generic message
                                                  // either way.
                                                  if (!context.mounted) return;
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        isEl
                                                            ? 'Σφάλμα συνομιλίας. Δοκίμασε ξανά.'
                                                            : 'Chat error. Please try again.',
                                                      ),
                                                    ),
                                                  );
                                                } catch (_) {
                                                  if (!context.mounted) return;
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        isEl
                                                            ? 'Σφάλμα συνομιλίας. Δοκίμασε ξανά.'
                                                            : 'Chat error. Please try again.',
                                                      ),
                                                    ),
                                                  );
                                                }
                                              },
                                              style: ElevatedButton.styleFrom(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                    ),
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap,
                                                visualDensity:
                                                    const VisualDensity(
                                                      horizontal: -4,
                                                      vertical: -4,
                                                    ),
                                                backgroundColor:
                                                    AppColors.deepTeal,
                                                foregroundColor: Colors.white,
                                              ),
                                              child: Text(
                                                ctaText,
                                                maxLines: 2,
                                                textAlign: TextAlign.center,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          if (showJobTimer &&
                                              timerCreatedAt != null) ...[
                                            const SizedBox(height: 1),
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.timer_outlined,
                                                  size: 10,
                                                  color: Colors.black54,
                                                ),
                                                const SizedBox(width: 2),
                                                JobTimerWidget(
                                                  createdAt: timerCreatedAt,
                                                  style: const TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ],
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// Shown in the user list when the row's user is set to "private" status —
/// they don't accept messages from strangers, so we hide the
/// "Send message" button and show this lock badge instead.
class _PrivateBadge extends StatelessWidget {
  const _PrivateBadge({required this.isEl});

  final bool isEl;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFEEEEEE),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock_outline, size: 14, color: Colors.black54),
          const SizedBox(width: 4),
          Text(
            isEl ? 'Ιδιωτικό' : 'Private',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
