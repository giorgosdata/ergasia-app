import 'dart:ui' as ui;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mixalis_app/core/utils/flags.dart';

import 'package:mixalis_app/features/job/ui/create_job_post_screen.dart';
import 'package:mixalis_app/features/job/ui/job_post_details_screen.dart';
import 'package:mixalis_app/features/profile/ui/settings_screen.dart';
import 'package:mixalis_app/core/widgets/job_timer_widget.dart';
import 'package:mixalis_app/app/theme.dart';

// ✅ l10n
import 'package:mixalis_app/l10n/app_localizations.dart';

class JobMarketScreen extends StatefulWidget {
  const JobMarketScreen({super.key});

  @override
  State<JobMarketScreen> createState() => _JobMarketScreenState();
}

class _JobMarketScreenState extends State<JobMarketScreen> {
  String _typeFilter = 'all'; // all | hiring | job_seek
  String _categoryFilter = 'all'; // all | job | collaboration | task | mini_job
  String _workModeFilter = 'all'; // all | remote | hybrid | onsite

  // Pagination — start with one page and grow on scroll. Without this the
  // stream would load every job post ever created, which detonates at scale.
  static const int _pageSize = 50;
  int _pageLimit = _pageSize;
  bool _hasMoreLikely = true;
  late final ScrollController _scroll;

  // Cache user lookups so each createdBy is fetched at most once per session.
  // Used as fallback when an old job_post doc is missing `country` / `authorName`.
  final Map<String, Future<Map<String, dynamic>>> _userCache = {};

  @override
  void initState() {
    super.initState();
    _scroll = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (!_hasMoreLikely) return;
    final pos = _scroll.position;
    // 600px before the end — start fetching the next page early so the user
    // doesn't see a stall.
    if (pos.pixels >= pos.maxScrollExtent - 600) {
      if (mounted) setState(() => _pageLimit += _pageSize);
    }
  }

  void _resetPagination() {
    _pageLimit = _pageSize;
    _hasMoreLikely = true;
  }

  Future<Map<String, dynamic>> _userMini(String uid) {
    if (uid.isEmpty) return Future.value(const {});
    return _userCache.putIfAbsent(uid, () async {
      try {
        final d = await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .get();
        return d.data() ?? const {};
      } catch (_) {
        return const {};
      }
    });
  }

  String s(dynamic v) => (v ?? '').toString().trim();

  String normType(dynamic v) {
    final x = s(v).toLowerCase();
    if (x == 'hiring' || x == '📢 hiring') return 'hiring';
    if (x == 'job_seek' || x == 'job seek' || x == 'jobseeking') {
      return 'job_seek';
    }
    if (x == 'job seeking') return 'job_seek';
    return x;
  }

  String normCategory(dynamic v) {
    final x = s(v).toLowerCase();
    if (x == 'job') return 'job';
    if (x == 'collaboration' || x == 'cooperation' || x == 'collab') {
      return 'collaboration';
    }
    if (x == 'task' || x == 'tasks') return 'task';
    if (x == 'mini_job' || x == 'mini jobs' || x == 'minijob' || x == 'mini') {
      return 'mini_job';
    }
    return x.isEmpty ? 'job' : x;
  }

  String typeLabel(String t, AppLocalizations l10n) {
    final x = normType(t);
    if (x == 'hiring') return l10n.jobTypeHiring;
    if (x == 'job_seek') return l10n.jobTypeJobSeeking;
    return l10n.dash;
  }

  String categoryLabel(String c, AppLocalizations l10n) {
    final x = normCategory(c);
    if (x == 'job') return l10n.jobCategoryJobs;
    if (x == 'collaboration') return l10n.jobCategoryCollaboration;
    if (x == 'task') return l10n.jobCategoryTasks;
    if (x == 'mini_job') return l10n.jobCategoryMiniJobs;
    return l10n.dash;
  }

  String timeAgoFrom(dynamic createdAt, AppLocalizations l10n) {
    if (createdAt is! Timestamp) return l10n.dash;
    final dt = createdAt.toDate();
    final diff = DateTime.now().difference(dt);

    if (diff.inMinutes < 1) return l10n.timeJustNow;
    if (diff.inMinutes < 60) return l10n.timeMinutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return l10n.timeHoursAgo(diff.inHours);
    if (diff.inDays < 7) return l10n.timeDaysAgo(diff.inDays);

    final weeks = (diff.inDays / 7).floor();
    if (weeks < 5) return l10n.timeWeeksAgo(weeks);

    return '${dt.day}/${dt.month}/${dt.year}';
  }

  String shortPreview(String text, {int max = 90}) {
    final t = text.trim();
    if (t.isEmpty) return '';
    if (t.length <= max) return t;
    return '${t.substring(0, max).trim()}…';
  }

  Future<void> _deletePost(BuildContext context, DocumentReference ref) async {
    final l10n = AppLocalizations.of(context)!;

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.jobDeleteTitle),
        content: Text(l10n.jobDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (ok == true) {
      await ref.delete();
    }
  }

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      labelStyle: TextStyle(
        fontWeight: FontWeight.w800,
        color: selected ? Colors.white : Colors.black87,
      ),
      selectedColor: AppColors.primaryBlue,
      backgroundColor: Colors.black.withOpacity(0.06),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
    );
  }

  Widget _glassBox({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.78),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.black12),
          ),
          child: child,
        ),
      ),
    );
  }

  bool get _hasActiveFilters =>
      _typeFilter != 'all' || _categoryFilter != 'all' || _workModeFilter != 'all';

  void _showFiltersSheet(BuildContext context, AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            void pick(VoidCallback fn) {
              setState(() {
                fn();
                // Filter changed — clear pagination cursor and start fresh,
                // otherwise _hasMoreLikely could be stale for the new query.
                _resetPagination();
              });
              setLocal(() {});
            }

            return ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.85,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(l10n.filters, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                        const Spacer(),
                        if (_hasActiveFilters)
                          TextButton(
                            onPressed: () {
                              pick(() {
                                _typeFilter = 'all';
                                _categoryFilter = 'all';
                                _workModeFilter = 'all';
                              });
                            },
                            child: Text(l10n.clearFilters),
                          ),
                        IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                      ],
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            Text(l10n.jobsFilterAll, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              children: [
                                _chip(label: l10n.jobsFilterAll, selected: _typeFilter == 'all', onTap: () => pick(() => _typeFilter = 'all')),
                                _chip(label: l10n.jobsFilterHiring, selected: _typeFilter == 'hiring', onTap: () => pick(() => _typeFilter = 'hiring')),
                                _chip(label: l10n.jobsFilterJobSeek, selected: _typeFilter == 'job_seek', onTap: () => pick(() => _typeFilter = 'job_seek')),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(l10n.jobsCategoryAll, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                _chip(label: l10n.jobsCategoryAll, selected: _categoryFilter == 'all', onTap: () => pick(() => _categoryFilter = 'all')),
                                _chip(label: l10n.jobCategoryJobs, selected: _categoryFilter == 'job', onTap: () => pick(() => _categoryFilter = 'job')),
                                _chip(label: l10n.jobCategoryCollaboration, selected: _categoryFilter == 'collaboration', onTap: () => pick(() => _categoryFilter = 'collaboration')),
                                _chip(label: l10n.jobCategoryTasks, selected: _categoryFilter == 'task', onTap: () => pick(() => _categoryFilter = 'task')),
                                _chip(label: l10n.jobCategoryMiniJobs, selected: _categoryFilter == 'mini_job', onTap: () => pick(() => _categoryFilter = 'mini_job')),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(l10n.allNeut, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              children: [
                                _chip(label: l10n.allNeut, selected: _workModeFilter == 'all', onTap: () => pick(() => _workModeFilter = 'all')),
                                _chip(label: l10n.workModeRemote, selected: _workModeFilter == 'remote', onTap: () => pick(() => _workModeFilter = 'remote')),
                                _chip(label: l10n.workModeHybrid, selected: _workModeFilter == 'hybrid', onTap: () => pick(() => _workModeFilter = 'hybrid')),
                                _chip(label: l10n.workModeOnsite, selected: _workModeFilter == 'onsite', onTap: () => pick(() => _workModeFilter = 'onsite')),
                              ],
                            ),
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

  Widget _header({required int count, required AppLocalizations l10n}) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
        child: _glassBox(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.jobs,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      count == -1 ? l10n.jobMarketplace : l10n.jobMarketplaceCount(count),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.black.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Filters button
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => _showFiltersSheet(context, l10n),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: _hasActiveFilters
                        ? AppColors.primaryBlue.withOpacity(0.12)
                        : Colors.black.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: _hasActiveFilters ? AppColors.primaryBlue : Colors.black12,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.tune, size: 16, color: _hasActiveFilters ? AppColors.primaryBlue : Colors.black87),
                      const SizedBox(width: 6),
                      Text(
                        l10n.filters,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: _hasActiveFilters ? AppColors.primaryBlue : Colors.black87,
                        ),
                      ),
                      if (_hasActiveFilters) ...[
                        const SizedBox(width: 4),
                        Container(
                          width: 8, height: 8,
                          decoration: const BoxDecoration(color: AppColors.primaryBlue, shape: BoxShape.circle),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // New post button
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CreateJobPostScreen()),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: Colors.black12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.add, size: 18),
                      const SizedBox(width: 6),
                      Text(l10n.newGeneric, style: const TextStyle(fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.settings_outlined, size: 22),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
                padding: const EdgeInsets.all(6),
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final myUid = FirebaseAuth.instance.currentUser?.uid;

    Query<Map<String, dynamic>> q = FirebaseFirestore.instance
        .collection('job_posts')
        .orderBy('createdAt', descending: true);

    if (_typeFilter != 'all') q = q.where('type', isEqualTo: _typeFilter);
    if (_categoryFilter != 'all') {
      q = q.where('category', isEqualTo: _categoryFilter);
    }
    if (_workModeFilter != 'all') {
      q = q.where('workMode', isEqualTo: _workModeFilter);
    }

    // Cap the stream — grows on scroll via _onScroll. Without .limit() this
    // streams every job post ever created.
    q = q.limit(_pageLimit);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 110),
        child: FloatingActionButton(
          child: const Icon(Icons.add),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CreateJobPostScreen()),
            );
          },
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: q.snapshots(),
        builder: (context, snap) {
          final docs = snap.data?.docs ?? [];
          final count = snap.hasData ? docs.length : -1;
          // If we got back fewer than asked for, the next page is empty —
          // stop bumping _pageLimit on scroll.
          if (snap.hasData && docs.length < _pageLimit) {
            _hasMoreLikely = false;
          } else if (snap.hasData) {
            _hasMoreLikely = true;
          }

          return Column(
            children: [
              _header(count: count, l10n: l10n),


              Expanded(
                child: Builder(
                  builder: (_) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snap.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            '${l10n.error}:\n${snap.error}',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }

                    if (docs.isEmpty) {
                      return Center(child: Text(l10n.jobsEmpty));
                    }

                    // ✅ FIX: extra bottom padding so last card isn't hidden by FAB + bottom nav
                    final bottomInset = MediaQuery.of(context).padding.bottom;
                    final navHeight = kBottomNavigationBarHeight; // 56
                    const fabSize = 56.0;
                    const extra = 20.0;
                    final bottomPad = bottomInset + navHeight + fabSize + extra;

                    return ListView.separated(
                      controller: _scroll,
                      padding: EdgeInsets.fromLTRB(12, 0, 12, bottomPad),
                      itemCount: docs.length + (_hasMoreLikely ? 1 : 0),
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        // Loading footer at the end while paginating.
                        if (i >= docs.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            ),
                          );
                        }
                        final d = docs[i];
                        final p = d.data();

                        final title = s(p['title']);
                        final desc = s(p['description']);

                        final type = normType(p['type']);
                        final category = normCategory(p['category']);

                        final authorName = s(p['authorName']);
                        final company = s(p['company']);
                        final city = s(p['city']);
                        final country = s(p['country']);
                        final workMode = s(p['workMode']);
                        final createdBy = s(p['createdBy']);
                        final createdAt = p['createdAt'];
                        final timerEnabled = p['timerEnabled'] != false;
                        final createdAtTs = createdAt is Timestamp
                            ? createdAt
                            : null;
                        final showTimer =
                            type == 'hiring' &&
                            timerEnabled &&
                            createdAtTs != null;

                        final isMine = (myUid != null && createdBy == myUid);

                        final locationText = [
                          if (city.isNotEmpty) city,
                          if (country.isNotEmpty) country,
                        ].join(', ');

                        final preview = shortPreview(desc);

                        return InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => JobPostDetailsScreen(doc: d),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.black12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Title on its own line so chips can never
                                // squeeze it down to "W…".
                                Text(
                                  title.isEmpty ? l10n.noTitle : title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                // Chips + owner actions wrap to a new line
                                // automatically when the row gets crowded.
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.06),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        categoryLabel(category, l10n),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: type == 'hiring'
                                            ? AppColors.statusHiringBg
                                            : AppColors.statusOpenToWorkBg,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                        border: Border.all(
                                          color: type == 'hiring'
                                              ? AppColors.statusHiringFg
                                                    .withOpacity(0.3)
                                              : AppColors.statusOpenToWorkFg
                                                    .withOpacity(0.3),
                                        ),
                                      ),
                                      child: Text(
                                        typeLabel(type, l10n),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12,
                                          color: type == 'hiring'
                                              ? AppColors.statusHiringFg
                                              : AppColors.statusOpenToWorkFg,
                                        ),
                                      ),
                                    ),
                                    if (isMine) ...[
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(
                                          minWidth: 32,
                                          minHeight: 32,
                                        ),
                                        icon: const Icon(Icons.edit_outlined, size: 20),
                                        tooltip: l10n.edit,
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  CreateJobPostScreen(doc: d),
                                            ),
                                          );
                                        },
                                      ),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(
                                          minWidth: 32,
                                          minHeight: 32,
                                        ),
                                        icon: const Icon(
                                          Icons.remove_circle_outline,
                                          size: 20,
                                        ),
                                        tooltip: l10n.delete,
                                        onPressed: () =>
                                            _deletePost(context, d.reference),
                                      ),
                                    ],
                                  ],
                                ),

                                const SizedBox(height: 8),

                                FutureBuilder<Map<String, dynamic>>(
                                  // Only hit Firestore if the post is missing data.
                                  future: (country.isEmpty || authorName.isEmpty)
                                      ? _userMini(createdBy)
                                      : Future.value(const {}),
                                  builder: (context, userSnap) {
                                    final u = userSnap.data ?? const {};
                                    final effCountry = country.isNotEmpty
                                        ? country
                                        : s(u['country']);
                                    final nick = s(u['nickname']);
                                    final fullName = s(u['name']);
                                    final effName = authorName.isNotEmpty
                                        ? authorName
                                        : (nick.isNotEmpty ? nick : fullName);

                                    return Row(
                                      children: [
                                        if (effCountry.isNotEmpty) ...[
                                          Text(
                                            countryToFlagEmoji(effCountry),
                                            style: const TextStyle(fontSize: 15),
                                          ),
                                          const SizedBox(width: 6),
                                        ],
                                        Expanded(
                                          child: Text(
                                            effName.isNotEmpty
                                                ? l10n.jobsByAuthor(effName)
                                                : l10n.jobsByAuthor(l10n.dash),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                              color: Colors.black.withOpacity(0.75),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          timeAgoFrom(createdAt, l10n),
                                          style: TextStyle(
                                            color: Colors.black.withOpacity(0.55),
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),

                                if (company.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(Icons.business, size: 16),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          company,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],

                                if (locationText.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on_outlined,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          locationText,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: Colors.black.withOpacity(
                                              0.7,
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (isMine)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.accentGreen
                                                .withOpacity(0.12),
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                            border: Border.all(
                                              color: AppColors.accentGreen
                                                  .withOpacity(0.35),
                                            ),
                                          ),
                                          child: Text(
                                            l10n.jobsMineBadge,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],

                                if (workMode.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.blueGrey.withOpacity(0.10),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      workMode == 'remote'
                                          ? l10n.workModeRemote
                                          : workMode == 'hybrid'
                                              ? l10n.workModeHybrid
                                              : workMode == 'onsite'
                                                  ? l10n.workModeOnsite
                                                  : workMode,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                                if (preview.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    preview,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      height: 1.25,
                                    ),
                                  ),
                                ],
                                if (showTimer) ...[
                                  const SizedBox(height: 10),
                                  Wrap(
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 5,
                                    children: [
                                      Icon(
                                        Icons.timer_outlined,
                                        size: 15,
                                        color: AppColors.ratingRookie,
                                      ),
                                      Text(
                                        l10n.jobTimerRefresh,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.black.withOpacity(0.6),
                                        ),
                                      ),
                                      JobTimerWidget(
                                        createdAt: createdAtTs,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.ratingRookie,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
