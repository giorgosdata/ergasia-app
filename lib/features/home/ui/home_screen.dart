import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ergasiagr/core/constants/work_data.dart';
import 'package:ergasiagr/services/local/local_auth_service.dart';
import 'package:ergasiagr/services/local/local_store.dart';
import 'package:ergasiagr/app/theme.dart';
import 'package:ergasiagr/features/job/ui/job_post_details_screen.dart';
import 'package:ergasiagr/features/job/ui/job_market_screen.dart';
import 'package:ergasiagr/features/profile/ui/user_profile_screen.dart';
import 'package:ergasiagr/features/users/find_users_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onGoToJobs});

  final VoidCallback? onGoToJobs;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _catFilter = '';   // selected category from kJobsByCategory
  String _jobFilter = '';   // selected profession within category
  String _countryFilter = '';
  String _cityFilter = '';
  List<String> _availableCities = [];
  Future<QuerySnapshot<Map<String, dynamic>>>? _nearbyUsersFuture;
  String _postTypeFilter = 'all'; // 'all' | 'hiring' | 'job_seek'

  static String s(dynamic v) => (v ?? '').toString().trim();

  String _workModeLabel(String wm) {
    switch (wm.toLowerCase()) {
      case 'remote':
        return 'Εξ αποστάσεως';
      case 'hybrid':
        return 'Υβριδικό';
      case 'onsite':
      case 'on-site':
        return 'Επί τόπου';
      default:
        return wm;
    }
  }

  String _typeLabel(String t) {
    switch (t.toLowerCase()) {
      case 'hiring':
        return 'Πρόσληψη';
      case 'job_seek':
      case 'job-seek':
        return 'Αναζήτηση';
      default:
        return t;
    }
  }

  // Returns an emoji + color pair for the job category circle
  (String, Color) _categoryEmoji(String category) {
    switch (category.toLowerCase()) {
      case 'it':
        return ('💻', const Color(0xFF2563EB));
      case 'εμπόριο':
        return ('🛒', const Color(0xFF16A34A));
      case 'τουρισμός':
        return ('✈️', const Color(0xFF0891B2));
      case 'υγεία':
        return ('🏥', const Color(0xFFDC2626));
      case 'εκπαίδευση':
        return ('📚', const Color(0xFF7C3AED));
      case 'εστίαση':
        return ('🍽️', const Color(0xFFA63F39));
      case 'μεταφορές':
        return ('🚚', const Color(0xFF64748B));
      default:
        return ('💼', const Color(0xFF78716C));
    }
  }

  @override
  void initState() {
    super.initState();
    _nearbyUsersFuture =
        FirebaseFirestore.instance.collection('users').limit(7).get();
  }

  @override
  Widget build(BuildContext context) {
    final uid = LocalAuthService.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        bottom: false,
        child: StreamBuilder<LocalDocSnapshot>(
          stream: uid != null
              ? LocalStore.instance.docStream('users', uid)
              : const Stream.empty(),
          builder: (context, userSnap) {
            final userData = userSnap.data?.data() ?? {};
            final nickname = s(userData['nickname']);
            final displayName = nickname.isNotEmpty ? nickname : 'εκεί';

            // Unread chats count for notification bell badge
            return StreamBuilder<LocalQuerySnapshot>(
              stream: uid != null
                  ? LocalStore.instance.queryStream('inbox_$uid',
                      whereField: 'hidden', whereValue: false)
                  : const Stream.empty(),
              builder: (context, inboxSnap) {
                final hasUnread = inboxSnap.hasData &&
                    inboxSnap.data!.docs
                        .any((d) => (d.data()?['unreadCount'] ?? 0) > 0);

                return StreamBuilder<LocalQuerySnapshot>(
                  stream: LocalStore.instance.queryStream('job_posts'),
                  builder: (context, jobSnap) {
                    // Sort by createdAt desc
                    final allDocs = <LocalQueryDocSnapshot>[...(jobSnap.data?.docs ?? [])]..sort(
                        (a, b) {
                          final aTs = (a.data()?['createdAt'] ?? '').toString();
                          final bTs = (b.data()?['createdAt'] ?? '').toString();
                          return bTs.compareTo(aTs);
                        },
                      );

                    // Featured: most recent hiring post (regardless of category filter)
                    LocalQueryDocSnapshot? featuredDoc;
                    for (final doc in allDocs) {
                      final t = s(doc.data()?['type']);
                      if (t == 'hiring') {
                        featuredDoc = doc;
                        break;
                      }
                    }

                    // Extract available cities from posts
                    final allCities = allDocs
                        .map((d) => s(d.data()?['city']))
                        .where((c) => c.isNotEmpty)
                        .toSet()
                        .toList()..sort();
                    if (allCities.length != _availableCities.length) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) setState(() => _availableCities = allCities);
                      });
                    }

                    // Recent list: exclude featured, apply filters, max 5
                    final recentDocs = allDocs.where((doc) {
                      if (featuredDoc != null && doc.id == featuredDoc.id) {
                        return false;
                      }
                      final data = doc.data() ?? {};
                      if (_catFilter.isNotEmpty && _jobFilter.isEmpty) {
                        final jobs = kJobsByCategory[_catFilter] ?? [];
                        if (!jobs.contains(s(data['jobTitle'])) &&
                            s(data['sector']) != _catFilter) { return false; }
                      }
                      if (_jobFilter.isNotEmpty && s(data['jobTitle']) != _jobFilter) return false;
                      if (_countryFilter.isNotEmpty && s(data['country']) != _countryFilter) return false;
                      if (_cityFilter.isNotEmpty && !s(data['city']).toLowerCase().contains(_cityFilter.toLowerCase())) return false;
                      if (_postTypeFilter != 'all' && s(data['type']) != _postTypeFilter) return false;
                      return true;
                    }).take(5).toList();

                    final userJob = s(userData['job']);

                    return CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: _buildHeader(
                            displayName: displayName,
                            hasUnread: hasUnread,
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: _buildFilterBar(),
                        ),
                        if (featuredDoc != null)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                              child: _buildFeaturedCard(featuredDoc),
                            ),
                          ),
                        SliverToBoxAdapter(
                          child: _buildUsersSection(),
                        ),
                        if (userJob.isNotEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                              child: _buildRecommendedJobsSection(
                                userJob: userJob,
                                allDocs: allDocs,
                              ),
                            ),
                          ),
                        SliverToBoxAdapter(
                          child: _buildSectionHeader(),
                        ),
                        if (!jobSnap.hasData)
                          const SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 32),
                              child: Center(child: CircularProgressIndicator()),
                            ),
                          )
                        else if (recentDocs.isEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 32,
                                horizontal: 16,
                              ),
                              child: Center(
                                child: Text(
                                  'Δεν βρέθηκαν αγγελίες',
                                  style: GoogleFonts.dmSans(
                                    color: AppColors.sub,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                          )
                        else
                          SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, i) {
                                final doc = recentDocs[i];
                                return Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                      16, 0, 16, 10),
                                  child: _buildJobCard(doc),
                                );
                              },
                              childCount: recentDocs.length,
                            ),
                          ),
                        // bottom padding for nav bar
                        const SliverToBoxAdapter(
                          child: SizedBox(height: 100),
                        ),
                      ],
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  // ── Header ──────────────────────────────────────────────────────────────────

  Widget _buildHeader({
    required String displayName,
    required bool hasUnread,
  }) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'Καλημέρα, $displayName 👋',
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.sub,
                  ),
                ),
              ),
              // Notification bell
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.bg,
                      borderRadius: BorderRadius.circular(12),
                      border: const Border.fromBorderSide(
                        BorderSide(color: AppColors.border, width: 1.5),
                      ),
                    ),
                    child: const Icon(
                      Icons.notifications_outlined,
                      size: 20,
                      color: AppColors.text,
                    ),
                  ),
                  if (hasUnread)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Big title: "Βρες τη δουλειά σου"
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Βρες τη ',
                  style: GoogleFonts.sora(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                    height: 1.2,
                  ),
                ),
                TextSpan(
                  text: 'δουλειά σου',
                  style: GoogleFonts.sora(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Search bar
          GestureDetector(
            onTap: () => widget.onGoToJobs?.call(),
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: const Border.fromBorderSide(
                  BorderSide(color: AppColors.border, width: 1.5),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  const Icon(Icons.search, size: 20, color: AppColors.sub),
                  const SizedBox(width: 10),
                  Text(
                    'Τι δουλειά ψάχνεις;',
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      color: AppColors.sub,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Filters ──────────────────────────────────────────────────────────────────

  Widget _buildFilterBar() {
    final activeCount = [_catFilter, _jobFilter, _countryFilter, _cityFilter]
        .where((f) => f.isNotEmpty)
        .length + (_postTypeFilter != 'all' ? 1 : 0);
    final hasActive = activeCount > 0;

    return Container(
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 1, color: AppColors.border),
          // Filter button row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => _showFilterSheet(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: hasActive
                          ? AppColors.primary.withValues(alpha: 0.10)
                          : AppColors.bg,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: hasActive ? AppColors.primary : AppColors.border,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.tune_rounded,
                            size: 16,
                            color: hasActive ? AppColors.primary : AppColors.sub),
                        const SizedBox(width: 6),
                        Text(
                          hasActive ? 'Φίλτρα ($activeCount)' : 'Φίλτρα',
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: hasActive ? AppColors.primary : AppColors.sub,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (hasActive) ...[
                  const SizedBox(width: 8),
                  // active filter chips
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          if (_catFilter.isNotEmpty)
                            _activeChip(_catFilter,
                                () => setState(() { _catFilter = ''; _jobFilter = ''; })),
                          if (_jobFilter.isNotEmpty)
                            _activeChip(_jobFilter,
                                () => setState(() => _jobFilter = '')),
                          if (_countryFilter.isNotEmpty)
                            _activeChip(_countryFilter,
                                () => setState(() => _countryFilter = '')),
                          if (_cityFilter.isNotEmpty)
                            _activeChip(_cityFilter,
                                () => setState(() => _cityFilter = '')),
                          if (_postTypeFilter != 'all')
                            _activeChip(
                              _postTypeFilter == 'hiring' ? 'Ψάχνω Προσωπικό' : 'Ψάχνω Εργασία',
                              () => setState(() => _postTypeFilter = 'all'),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
        ],
      ),
    );
  }

  Widget _activeChip(String label, VoidCallback onRemove) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close, size: 12, color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    // local pending state
    String catF = _catFilter;
    String jobF = _jobFilter;
    String countryF = _countryFilter;
    String cityF = _cityFilter;
    String typeF = _postTypeFilter;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (_, scrollCtrl) => Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              children: [
                // handle
                const SizedBox(height: 12),
                Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                // header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                  child: Row(
                    children: [
                      Text('Φίλτρα',
                          style: GoogleFonts.sora(
                              fontSize: 18, fontWeight: FontWeight.w700,
                              color: AppColors.text)),
                      const Spacer(),
                      TextButton(
                        onPressed: () => setSheet(() {
                          catF = ''; jobF = ''; countryF = ''; cityF = '';
                          typeF = 'all';
                        }),
                        child: Text('Καθαρισμός',
                            style: GoogleFonts.dmSans(
                                color: AppColors.sub, fontSize: 13)),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close, color: AppColors.sub),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),
                // scrollable content
                Expanded(
                  child: ListView(
                    controller: scrollCtrl,
                    padding: const EdgeInsets.all(20),
                    children: [
                      // Κλάδος
                      _sheetLabel('Κλάδος'),
                      const SizedBox(height: 8),
                      _sheetDropdown(
                        value: catF,
                        hint: '— Όλοι οι κλάδοι —',
                        items: kJobsByCategory.keys.toList(),
                        onChanged: (v) => setSheet(() { catF = v; jobF = ''; }),
                      ),
                      const SizedBox(height: 20),
                      // Ειδικότητα
                      _sheetLabel('Ειδικότητα'),
                      const SizedBox(height: 8),
                      _sheetDropdown(
                        value: jobF,
                        hint: catF.isEmpty
                            ? '— Επίλεξε κλάδο πρώτα —'
                            : '— Όλες οι ειδικότητες —',
                        items: catF.isEmpty
                            ? []
                            : (kJobsByCategory[catF] ?? []),
                        onChanged: catF.isEmpty
                            ? null
                            : (v) => setSheet(() => jobF = v),
                      ),
                      const SizedBox(height: 20),
                      // Χώρα
                      _sheetLabel('Χώρα'),
                      const SizedBox(height: 8),
                      _sheetDropdown(
                        value: countryF,
                        hint: '— Όλες οι χώρες —',
                        items: kCountries,
                        onChanged: (v) => setSheet(() {
                          countryF = v;
                          cityF = ''; // reset city when country changes
                        }),
                      ),
                      const SizedBox(height: 20),
                      // Πόλη
                      _sheetLabel('Πόλη'),
                      const SizedBox(height: 8),
                      _sheetDropdown(
                        value: cityF,
                        hint: countryF.isEmpty
                            ? '— Επίλεξε χώρα πρώτα —'
                            : '— Όλες οι πόλεις —',
                        items: countryF.isEmpty
                            ? []
                            : (kCitiesByCountry[countryF] ?? []),
                        onChanged: countryF.isEmpty
                            ? null
                            : (v) => setSheet(() => cityF = v),
                      ),
                      const SizedBox(height: 20),
                      // Τύπος Αγγελίας
                      _sheetLabel('Τύπος Αγγελίας'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final entry in [
                            ('all', '🌐 Όλες'),
                            ('hiring', '🏢 Ψάχνω Προσωπικό'),
                            ('job_seek', '👤 Ψάχνω Εργασία'),
                          ])
                            GestureDetector(
                              onTap: () => setSheet(() => typeF = entry.$1),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: typeF == entry.$1
                                      ? AppColors.primary.withValues(alpha: 0.12)
                                      : AppColors.bg,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: typeF == entry.$1
                                        ? AppColors.primary
                                        : AppColors.border,
                                    width: typeF == entry.$1 ? 2 : 1.5,
                                  ),
                                ),
                                child: Text(entry.$2,
                                    style: GoogleFonts.dmSans(
                                        fontSize: 13,
                                        fontWeight: typeF == entry.$1
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: typeF == entry.$1
                                            ? AppColors.primary
                                            : AppColors.sub)),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
                // Apply button
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () {
                          setState(() {
                            _catFilter = catF;
                            _jobFilter = jobF;
                            _countryFilter = countryF;
                            _cityFilter = cityF;
                            _postTypeFilter = typeF;
                          });
                          Navigator.pop(ctx);
                        },
                        child: Text('Εφαρμογή',
                            style: GoogleFonts.dmSans(
                                fontSize: 15, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sheetLabel(String text) => Text(
        text,
        style: GoogleFonts.sora(
            fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.text),
      );

  Widget _sheetDropdown({
    required String value,
    required String hint,
    required List<String> items,
    required void Function(String)? onChanged,
  }) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: onChanged == null ? AppColors.bg.withValues(alpha: 0.5) : AppColors.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value.isEmpty ? null : value,
          isExpanded: true,
          hint: Text(hint,
              style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.sub)),
          style: GoogleFonts.dmSans(fontSize: 14, color: AppColors.text),
          icon: Icon(Icons.keyboard_arrow_down_rounded,
              color: onChanged == null ? AppColors.border : AppColors.sub),
          items: [
            DropdownMenuItem<String>(
              value: '',
              child: Text(hint,
                  style: GoogleFonts.dmSans(fontSize: 13, color: AppColors.sub)),
            ),
            ...items.map((i) => DropdownMenuItem<String>(
                  value: i,
                  child: Text(i,
                      style: GoogleFonts.dmSans(fontSize: 14, color: AppColors.text)),
                )),
          ],
          onChanged: onChanged == null ? null : (v) => onChanged(v ?? ''),
        ),
      ),
    );
  }

  // ── Featured card ────────────────────────────────────────────────────────────

  Widget _buildFeaturedCard(LocalQueryDocSnapshot doc) {
    final data = doc.data() ?? {};
    final title = s(data['title']);
    final authorName = s(data['authorName']);
    final city = s(data['city']);
    final workMode = s(data['workMode']);
    final salary = s(data['salary']);
    final category = s(data['category']);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => JobPostDetailsScreen(doc: doc),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFC8524A), Color(0xFFD4665F)],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.25),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.hardEdge,
        child: Stack(
          children: [
            // Decorative circles in background
            Positioned(
              right: -30,
              top: -30,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              right: 20,
              bottom: -40,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // "Προτεινόμενη" badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🔥', style: TextStyle(fontSize: 12)),
                        const SizedBox(width: 4),
                        Text(
                          'Προτεινόμενη',
                          style: GoogleFonts.dmSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Job title
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.sora(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Company · Location · Work mode
                  Text(
                    [
                      if (authorName.isNotEmpty) authorName,
                      if (city.isNotEmpty) city,
                      if (workMode.isNotEmpty) _workModeLabel(workMode),
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Salary + CTA button
                  Row(
                    children: [
                      if (salary.isNotEmpty)
                        Expanded(
                          child: Text(
                            salary,
                            style: GoogleFonts.sora(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        )
                      else
                        const Spacer(),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => JobPostDetailsScreen(doc: doc),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          textStyle: GoogleFonts.sora(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: const Text('Αίτηση →'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Section header ───────────────────────────────────────────────────────────

  Widget _buildSectionHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Row(
        children: [
          Text(
            'Πρόσφατες αγγελίες',
            style: GoogleFonts.sora(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => widget.onGoToJobs?.call(),
            child: Text(
              'Όλες',
              style: GoogleFonts.dmSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Users section ────────────────────────────────────────────────────────────

  Widget _buildUsersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
          child: Row(
            children: [
              Text(
                'Βρες Χρήστες',
                style: GoogleFonts.sora(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const FindUsersScreen(),
                    ),
                  );
                },
                child: Text(
                  'Δες Όλους →',
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 120,
          child: FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
            future: _nearbyUsersFuture,
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final uid = LocalAuthService.instance.currentUser?.uid ?? '';
              final users = snap.data!.docs
                  .where((d) => d.id != uid)
                  .take(6)
                  .toList();
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: users.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  final u = users[i].data();
                  final name = (u['nickname'] ?? '').toString();
                  final rating = (u['rating'] ?? 0.0).toDouble();
                  const colors = [
                    Color(0xFFC8524A),
                    Color(0xFF7C3AED),
                    Color(0xFF16A34A),
                    Color(0xFF2563EB),
                    Color(0xFFDB2777),
                  ];
                  final color = colors[
                      name.isEmpty ? 0 : name.codeUnitAt(0) % colors.length];
                  final letter =
                      name.isEmpty ? '?' : name[0].toUpperCase();

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              UserProfileScreen(userId: users[i].id),
                        ),
                      );
                    },
                    child: Container(
                      width: 90,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: const Border.fromBorderSide(
                          BorderSide(color: AppColors.border, width: 1.5),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                letter,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            name.isEmpty ? 'Χρήστης' : name,
                            style: GoogleFonts.dmSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            '★ ${rating.toStringAsFixed(1)}',
                            style: GoogleFonts.sora(
                              fontSize: 10,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  // ── Recommended jobs section ─────────────────────────────────────────────────

  Widget _buildRecommendedJobsSection({
    required String userJob,
    required List<LocalQueryDocSnapshot> allDocs,
  }) {
    // Use the first word of the job title as fuzzy prefix match
    final firstWord = userJob.trim().split(' ').first.toLowerCase();
    // Use at most first 5 chars of first word for fuzzy matching
    final keyword = firstWord.length > 5 ? firstWord.substring(0, 5) : firstWord;

    final now = DateTime.now();
    final recommended = allDocs.where((doc) {
      final data = doc.data() ?? {};
      // Skip expired posts
      final expiresAtRaw = data['expiresAt'];
      if (expiresAtRaw is String) {
        final exp = DateTime.tryParse(expiresAtRaw);
        if (exp != null && exp.isBefore(now)) return false;
      }
      // Match by category or title
      final category = (data['category'] ?? '').toString().toLowerCase();
      final title = (data['title'] ?? '').toString().toLowerCase();
      return category.contains(keyword) || title.contains(keyword);
    }).take(5).toList();

    if (recommended.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 8, 0, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '✨ Για εσένα',
                      style: GoogleFonts.sora(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                    Text(
                      'Βάσει του προφίλ σου: $userJob',
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        color: AppColors.sub,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => widget.onGoToJobs?.call(),
                child: Text(
                  'Όλες',
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 156,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: recommended.length,
            separatorBuilder: (context, i) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final doc = recommended[i];
              final data = doc.data() ?? {};
              final title = (data['title'] ?? '').toString();
              final city = (data['city'] ?? '').toString();
              final salary = (data['salary'] ?? '').toString().trim();
              final workMode = (data['workMode'] ?? '').toString();

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => JobPostDetailsScreen(doc: doc),
                    ),
                  );
                },
                child: Container(
                  width: 200,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: const Border.fromBorderSide(
                      BorderSide(color: AppColors.border, width: 1.5),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDECEA),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.work_outline_rounded,
                          color: Color(0xFFC8524A),
                          size: 20,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.sora(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                      const Spacer(),
                      if (city.isNotEmpty)
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 12,
                              color: AppColors.sub,
                            ),
                            const SizedBox(width: 2),
                            Expanded(
                              child: Text(
                                city,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.dmSans(
                                  fontSize: 11,
                                  color: AppColors.sub,
                                ),
                              ),
                            ),
                          ],
                        ),
                      if (salary.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          salary,
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFC8524A),
                          ),
                        ),
                      ],
                      if (workMode.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F3FF),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _workModeLabel(workMode),
                            style: GoogleFonts.dmSans(
                              fontSize: 10,
                              color: const Color(0xFF7C3AED),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ── Job card ─────────────────────────────────────────────────────────────────

  Widget _buildJobCard(LocalQueryDocSnapshot doc) {
    final data = doc.data() ?? {};
    final title = s(data['title']);
    final authorName = s(data['authorName']);
    final city = s(data['city']);
    final workMode = s(data['workMode']);
    final type = s(data['type']);
    final category = s(data['category']);

    final (emoji, color) = _categoryEmoji(category);

    final tags = <String>[
      if (type.isNotEmpty) _typeLabel(type),
      if (workMode.isNotEmpty) _workModeLabel(workMode),
    ];

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => JobPostDetailsScreen(doc: doc),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: const Border.fromBorderSide(
            BorderSide(color: AppColors.border, width: 1.5),
          ),
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Logo circle
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                emoji,
                style: const TextStyle(fontSize: 22),
              ),
            ),
            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.sora(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    [
                      if (authorName.isNotEmpty) authorName,
                      if (city.isNotEmpty) city,
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: AppColors.sub,
                    ),
                  ),
                  if (tags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: tags.map((tag) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.accent2,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            tag,
                            style: GoogleFonts.dmSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),

            // Chevron
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.sub,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
