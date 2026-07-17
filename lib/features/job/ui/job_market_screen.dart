import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ergasiagr/core/constants/work_data.dart';
import 'package:ergasiagr/services/local/local_auth_service.dart';
import 'package:ergasiagr/services/local/local_store.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:ergasiagr/app/theme.dart';
import 'package:ergasiagr/core/widgets/empty_state.dart';
import 'package:ergasiagr/core/widgets/skeleton_loader.dart';
import 'package:ergasiagr/features/chat/data/chat_repo.dart';
import 'package:ergasiagr/features/chat/ui/chat_room_screen.dart';
import 'package:ergasiagr/features/job/ui/create_job_post_screen.dart';
import 'package:ergasiagr/features/job/ui/job_post_details_screen.dart';
import 'package:ergasiagr/features/job/data/saved_jobs_repo.dart';

// ─── colour aliases ────────────────────────────────────────────────────────
// Using AppColors from theme.dart:
//   primary  = #F97316  (orange)
//   bg       = #FFFBF5
//   surface  = white
//   text     = #1C1917
//   sub      = #78716C
//   border   = #E7E5E4
//   accent   = #FFF7ED
//   accent2  = #FFEDD5
//   green    = #16A34A, greenBg = #F0FDF4
//   blue     = #2563EB, blueBg  = #EFF6FF


// ─── logo colours (deterministic per company) ─────────────────────────────
const _logoColors = [
  Color(0xFFC8524A), // orange
  Color(0xFF2563EB), // blue
  Color(0xFF16A34A), // green
  Color(0xFF9333EA), // purple
  Color(0xFFDB2777), // pink
  Color(0xFF0891B2), // cyan
];

Color _logoColor(String seed) {
  final idx = seed.isEmpty ? 0 : seed.codeUnitAt(0) % _logoColors.length;
  return _logoColors[idx];
}

String _logoEmoji(String category) {
  switch (category.toLowerCase()) {
    case 'it':
      return '💻';
    case 'τουρισμός':
    case 'tourism':
      return '🏖️';
    case 'υγεία':
    case 'health':
      return '🏥';
    default:
      return '💼';
  }
}

// ─── distance helper ──────────────────────────────────────────────────────
double _distanceKm(double lat1, double lon1, double lat2, double lon2) {
  const r = 6371.0;
  final dLat = (lat2 - lat1) * math.pi / 180;
  final dLon = (lon2 - lon1) * math.pi / 180;
  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(lat1 * math.pi / 180) *
          math.cos(lat2 * math.pi / 180) *
          math.sin(dLon / 2) *
          math.sin(dLon / 2);
  return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

// ══════════════════════════════════════════════════════════════════════════════
class JobMarketScreen extends StatefulWidget {
  const JobMarketScreen({super.key});

  @override
  State<JobMarketScreen> createState() => _JobMarketScreenState();
}

class _JobMarketScreenState extends State<JobMarketScreen> {
  // ── view toggle ──────────────────────────────────────────────────────────
  bool _mapView = false;

  // ── pull-to-refresh ───────────────────────────────────────────────────────
  int _refreshKey = 0;

  // ── filters ──────────────────────────────────────────────────────────────
  String _catFilter = '';
  String _jobFilter = '';
  String _countryFilter = '';
  String _workModeFilter = 'all';
  String _postTypeFilter = 'all'; // 'all' | 'hiring' | 'job_seek'
  String _cityFilter = '';
  List<String> _availableCities = [];
  String _searchQuery = '';
  bool _showSavedOnly = false;
  Set<String> _savedJobIds = {};
  StreamSubscription<LocalQuerySnapshot>? _savedSub;

  // ── pagination ───────────────────────────────────────────────────────────
  static const int _pageSize = 50;
  int _pageLimit = _pageSize;
  bool _hasMoreLikely = true;
  late final ScrollController _scroll;

  // ── search ───────────────────────────────────────────────────────────────
  final TextEditingController _searchCtrl = TextEditingController();

  // ── location (map view) ──────────────────────────────────────────────────
  bool _locationGranted = false;
  bool _locationLoading = false;
  Position? _myPosition;
  String? _selectedPinId;
  String? _selectedUserId;
  Map<String, dynamic>? _selectedUserData;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _scroll = ScrollController()..addListener(_onScroll);
    _savedSub = SavedJobsRepo.savedStream().listen((snap) {
      if (mounted) {
        setState(() {
          _savedJobIds = snap.docs.map((d) => d.id).toSet();
        });
      }
    });
  }

  @override
  void dispose() {
    _savedSub?.cancel();
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── pagination ───────────────────────────────────────────────────────────
  void _onScroll() {
    if (!_scroll.hasClients || !_hasMoreLikely) return;
    final pos = _scroll.position;
    if (pos.pixels >= pos.maxScrollExtent - 600) {
      if (mounted) setState(() => _pageLimit += _pageSize);
    }
  }

  void _resetPagination() {
    _pageLimit = _pageSize;
    _hasMoreLikely = true;
  }

  // ── location ─────────────────────────────────────────────────────────────
  Future<void> _requestLocation() async {
    setState(() => _locationLoading = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _locationLoading = false);
        return;
      }
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever ||
          perm == LocationPermission.denied) {
        setState(() => _locationLoading = false);
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      );
      if (mounted) {
        setState(() {
          _myPosition = pos;
          _locationGranted = true;
          _locationLoading = false;
        });
        _mapController.move(
          LatLng(pos.latitude, pos.longitude),
          12.0,
        );
      }
    } catch (_) {
      if (mounted) setState(() => _locationLoading = false);
    }
  }

  // ── helpers ───────────────────────────────────────────────────────────────
  String _s(dynamic v) => (v ?? '').toString().trim();

  String _timeAgo(dynamic createdAt) {
    if (createdAt is! String) return '';
    final dt = DateTime.tryParse(createdAt);
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Μόλις τώρα';
    if (diff.inMinutes < 60) return '${diff.inMinutes}λ';
    if (diff.inHours < 24) return '${diff.inHours}ω';
    if (diff.inDays < 7) return '${diff.inDays}μ';
    final w = (diff.inDays / 7).floor();
    return '${w}εβδ';
  }

  String _workModeLabel(String wm) {
    switch (wm.toLowerCase()) {
      case 'remote':
        return 'Remote';
      case 'hybrid':
        return 'Hybrid';
      case 'onsite':
        return 'Onsite';
      default:
        return wm;
    }
  }

  // ── Local stream for job_posts ────────────────────────────────────────────
  Stream<LocalQuerySnapshot> get _jobStream =>
      LocalStore.instance.queryStream('job_posts');

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    final myUid = LocalAuthService.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: AppColors.bg,
      floatingActionButton: _mapView
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 110),
              child: FloatingActionButton(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CreateJobPostScreen(),
                  ),
                ),
                child: const Icon(Icons.add),
              ),
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: _mapView ? _buildMapView(context) : _buildListView(context, myUid),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // HEADER
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildHeader(BuildContext context) {
    return Container(
      color: AppColors.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Safe area top
          SizedBox(height: MediaQuery.of(context).padding.top),
          // Title row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                Text(
                  'Αγγελίες',
                  style: GoogleFonts.sora(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border, width: 1.5),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  const Text('🔍', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      style: GoogleFonts.dmSans(
                          fontSize: 13, color: AppColors.text),
                      decoration: InputDecoration(
                        hintText: 'Αναζήτηση θέσης...',
                        hintStyle: GoogleFonts.dmSans(
                            fontSize: 13, color: AppColors.sub),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        filled: false,
                      ),
                      onChanged: (v) =>
                          setState(() => _searchQuery = v.trim()),
                    ),
                  ),
                  if (_searchQuery.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchCtrl.clear();
                        setState(() => _searchQuery = '');
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Icon(Icons.close,
                            size: 16, color: AppColors.sub),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Toggle pill: Λίστα | Χάρτης
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              height: 38,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: AppColors.accent2,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                children: [
                  _toggleBtn(label: '☰ Λίστα', active: !_mapView,
                      onTap: () {
                    if (_mapView) setState(() => _mapView = false);
                  }),
                  _toggleBtn(label: '🗺️ Χάρτης', active: _mapView,
                      onTap: () {
                    if (!_mapView) setState(() => _mapView = true);
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Bottom border
          Container(height: 1.5, color: AppColors.border),
        ],
      ),
    );
  }

  Widget _toggleBtn({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    )
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : AppColors.sub,
            ),
          ),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // LIST VIEW
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildListView(BuildContext context, String? myUid) {
    return Column(
      children: [
        // Filter bar
        _buildFilterBar(),
        // Job list
        Expanded(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              setState(() => _refreshKey++);
              await Future.delayed(const Duration(milliseconds: 400));
            },
            child: StreamBuilder<LocalQuerySnapshot>(
              key: ValueKey(_refreshKey),
              stream: _jobStream,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    itemCount: 5,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, __) => const JobCardSkeleton(),
                  );
                }
                if (snap.hasError) {
                  return Center(
                    child: Text('Σφάλμα: ${snap.error}',
                        style: const TextStyle(color: AppColors.sub)),
                  );
                }

                var docs = snap.data?.docs ?? [];

                // Extract unique cities for the filter sheet
                final allCities = snap.data?.docs
                    .map((d) => _s((d.data() ?? {})['city']))
                    .where((c) => c.isNotEmpty)
                    .toSet()
                    .toList()
                  ?..sort();
                if (allCities != null &&
                    allCities.length != _availableCities.length) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) setState(() => _availableCities = allCities);
                  });
                }

                // Hide expired and inactive posts
                final now = DateTime.now();
                docs = docs.where((d) {
                  final p = d.data() ?? {};
                  if (p['isActive'] == false) return false;
                  final exp = p['expiresAt'];
                  if (exp is String) {
                    final expDate = DateTime.tryParse(exp);
                    if (expDate != null && expDate.isBefore(now)) return false;
                  }
                  return true;
                }).toList();

                // Client-side category filter
                if (_catFilter.isNotEmpty && _jobFilter.isEmpty) {
                  final catJobs = kJobsByCategory[_catFilter] ?? [];
                  docs = docs.where((d) {
                    final p = d.data() ?? {};
                    return catJobs.contains(_s(p['jobTitle'])) ||
                        _s(p['sector']) == _catFilter;
                  }).toList();
                }

                // Client-side profession filter
                if (_jobFilter.isNotEmpty) {
                  docs = docs.where((d) {
                    return _s((d.data() ?? {})['jobTitle']) == _jobFilter;
                  }).toList();
                }

                // Client-side country filter
                if (_countryFilter.isNotEmpty) {
                  docs = docs.where((d) {
                    return _s((d.data() ?? {})['country']) == _countryFilter;
                  }).toList();
                }

                // Client-side search filter
                if (_searchQuery.isNotEmpty) {
                  final q = _searchQuery.toLowerCase();
                  docs = docs.where((d) {
                    final p = d.data() ?? {};
                    return _s(p['title']).toLowerCase().contains(q) ||
                        _s(p['company']).toLowerCase().contains(q) ||
                        _s(p['city']).toLowerCase().contains(q);
                  }).toList();
                }

                // workMode filter
                if (_workModeFilter != 'all') {
                  docs = docs.where((d) {
                    return _s((d.data() ?? {})['workMode']).toLowerCase() ==
                        _workModeFilter;
                  }).toList();
                }

                // post type filter (hiring vs job_seek)
                if (_postTypeFilter != 'all') {
                  docs = docs.where((d) {
                    return _s((d.data() ?? {})['type']) == _postTypeFilter;
                  }).toList();
                }

                // city filter
                if (_cityFilter.isNotEmpty) {
                  docs = docs.where((d) {
                    return _s((d.data() ?? {})['city'])
                        .toLowerCase()
                        .contains(_cityFilter.toLowerCase());
                  }).toList();
                }

                // Saved-only filter
                if (_showSavedOnly) {
                  docs = docs.where((d) => _savedJobIds.contains(d.id)).toList();
                }

                // Sort by createdAt descending
                docs = List.from(docs)..sort((a, b) {
                  final ta = (a.data() ?? {})['createdAt'] as String? ?? '';
                  final tb = (b.data() ?? {})['createdAt'] as String? ?? '';
                  return tb.compareTo(ta);
                });

                // Pagination (client-side)
                _hasMoreLikely = docs.length > _pageLimit;
                docs = docs.take(_pageLimit).toList();

                if (docs.isEmpty) {
                  return EmptyState(
                    emoji: '📭',
                    title: 'Δεν βρέθηκαν αγγελίες',
                    subtitle:
                        'Δοκίμασε διαφορετικά φίλτρα ή δημοσίευσε την πρώτη αγγελία',
                    buttonLabel: '+ Νέα Αγγελία',
                    onButton: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CreateJobPostScreen(),
                      ),
                    ),
                  );
                }

                final bottomInset = MediaQuery.of(context).padding.bottom;
                const navHeight = kBottomNavigationBarHeight;
                const fabSize = 56.0;
                const extra = 20.0;
                final bottomPad = bottomInset + navHeight + fabSize + extra;

                return ListView.separated(
                  controller: _scroll,
                  padding: EdgeInsets.fromLTRB(16, 12, 16, bottomPad),
                  itemCount: docs.length + (_hasMoreLikely ? 1 : 0),
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    if (i >= docs.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: AppColors.primary),
                          ),
                        ),
                      );
                    }
                    return _buildJobCard(context, docs[i], myUid);
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterBar() {
    final activeCount = [_catFilter, _jobFilter, _countryFilter, _cityFilter]
            .where((f) => f.isNotEmpty)
            .length +
        (_workModeFilter != 'all' ? 1 : 0) +
        (_postTypeFilter != 'all' ? 1 : 0);
    final hasActive = activeCount > 0;

    String wmLabel(String wm) {
      switch (wm) {
        case 'remote': return 'Remote';
        case 'hybrid': return 'Hybrid';
        case 'onsite': return 'Onsite';
        default: return '';
      }
    }

    return Container(
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 1, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                // Saved toggle
                GestureDetector(
                  onTap: () => setState(() {
                    _showSavedOnly = !_showSavedOnly;
                    _resetPagination();
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: _showSavedOnly ? AppColors.primary : AppColors.bg,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: _showSavedOnly ? AppColors.primary : AppColors.border,
                        width: 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text('❤️',
                        style: GoogleFonts.dmSans(fontSize: 14)),
                  ),
                ),
                const SizedBox(width: 8),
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
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          if (_catFilter.isNotEmpty)
                            _activeChip(_catFilter, () => setState(() {
                                  _catFilter = '';
                                  _jobFilter = '';
                                  _resetPagination();
                                })),
                          if (_jobFilter.isNotEmpty)
                            _activeChip(_jobFilter, () => setState(() {
                                  _jobFilter = '';
                                  _resetPagination();
                                })),
                          if (_countryFilter.isNotEmpty)
                            _activeChip(_countryFilter, () => setState(() {
                                  _countryFilter = '';
                                  _resetPagination();
                                })),
                          if (_cityFilter.isNotEmpty)
                            _activeChip(_cityFilter, () => setState(() {
                                  _cityFilter = '';
                                  _resetPagination();
                                })),
                          if (_workModeFilter != 'all')
                            _activeChip(wmLabel(_workModeFilter), () => setState(() {
                                  _workModeFilter = 'all';
                                  _resetPagination();
                                })),
                          if (_postTypeFilter != 'all')
                            _activeChip(
                              _postTypeFilter == 'hiring' ? 'Ψάχνω Προσωπικό' : 'Ψάχνω Εργασία',
                              () => setState(() {
                                _postTypeFilter = 'all';
                                _resetPagination();
                              }),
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
          Text(label,
              style: GoogleFonts.dmSans(
                  fontSize: 11, fontWeight: FontWeight.w600,
                  color: AppColors.primary)),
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
    String wmF = _workModeFilter;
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
                          wmF = 'all'; typeF = 'all';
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
                      // Τρόπος Εργασίας
                      _sheetLabel('Τρόπος Εργασίας'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final entry in [
                            ('all', '🌐 Όλα'),
                            ('remote', '💻 Remote'),
                            ('hybrid', '🔄 Hybrid'),
                            ('onsite', '🏢 Onsite'),
                          ])
                            GestureDetector(
                              onTap: () => setSheet(() => wmF = entry.$1),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: wmF == entry.$1
                                      ? AppColors.primary.withValues(alpha: 0.12)
                                      : AppColors.bg,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: wmF == entry.$1
                                        ? AppColors.primary
                                        : AppColors.border,
                                    width: wmF == entry.$1 ? 2 : 1.5,
                                  ),
                                ),
                                child: Text(entry.$2,
                                    style: GoogleFonts.dmSans(
                                        fontSize: 13,
                                        fontWeight: wmF == entry.$1
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: wmF == entry.$1
                                            ? AppColors.primary
                                            : AppColors.sub)),
                              ),
                            ),
                        ],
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
                            _workModeFilter = wmF;
                            _postTypeFilter = typeF;
                            _resetPagination();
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
        color: onChanged == null
            ? AppColors.bg.withValues(alpha: 0.5)
            : AppColors.bg,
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

  Widget _buildJobCard(
    BuildContext context,
    LocalQueryDocSnapshot doc,
    String? myUid,
  ) {
    final p = doc.data() ?? {};
    final title = _s(p['title']);
    final company = _s(p['company']);
    final authorName = _s(p['authorName']);
    final city = _s(p['city']);
    final salary = _s(p['salary']);
    final workMode = _s(p['workMode']);
    final type = _s(p['type']);
    final category = _s(p['category']);
    final createdAt = p['createdAt'];
    final createdBy = _s(p['createdBy']);
    final isMine = myUid != null && createdBy == myUid;

    final expiresAtRaw = p['expiresAt'];
    final expiresAt = expiresAtRaw is String ? DateTime.tryParse(expiresAtRaw) : null;
    final now = DateTime.now();
    final isExpired = expiresAt != null && expiresAt.isBefore(now);
    final daysLeft = expiresAt != null ? expiresAt.difference(now).inDays : null;
    final isExpiringSoon = daysLeft != null && daysLeft >= 0 && daysLeft <= 3 && !isExpired;

    final displayName = company.isNotEmpty ? company : authorName;
    final logoColor = _logoColor(displayName);
    final logoEmoji = _logoEmoji(category);
    final timeStr = _timeAgo(createdAt);

    // Work mode badge
    final wmLabel = workMode.isNotEmpty ? _workModeLabel(workMode) : null;

    // Type badge
    String? typeLabel;
    Color? typeFg;
    Color? typeBg;
    if (type == 'hiring') {
      typeLabel = 'Full-time';
      typeFg = AppColors.green;
      typeBg = AppColors.greenBg;
    } else if (type == 'job_seek') {
      typeLabel = 'Job Seeking';
      typeFg = AppColors.blue;
      typeBg = AppColors.blueBg;
    }

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => JobPostDetailsScreen(doc: doc),
        ),
      ),
      child: Opacity(
        opacity: isExpired ? 0.55 : 1.0,
        child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 1.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Logo circle
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: logoColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: logoColor.withOpacity(0.3), width: 1.5),
              ),
              alignment: Alignment.center,
              child: Text(logoEmoji, style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    title.isEmpty ? '(Χωρίς τίτλο)' : title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.sora(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 3),
                  // Company · City
                  Text(
                    [
                      if (displayName.isNotEmpty) displayName,
                      if (city.isNotEmpty) city,
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmSans(
                        fontSize: 10, color: AppColors.sub),
                  ),
                  const SizedBox(height: 6),
                  // Tags row
                  Wrap(
                    spacing: 5,
                    runSpacing: 4,
                    children: [
                      if (typeLabel != null)
                        _tagChip(typeLabel,
                            fg: typeFg!, bg: typeBg!),
                      if (wmLabel != null)
                        _tagChip(wmLabel,
                            fg: AppColors.sub,
                            bg: AppColors.border.withOpacity(0.5)),
                      if (timeStr.isNotEmpty)
                        Text(
                          timeStr,
                          style: GoogleFonts.dmSans(
                              fontSize: 10, color: AppColors.sub),
                        ),
                      if (isExpired)
                        _tagChip('Έληξε', fg: Colors.red, bg: Colors.red.withOpacity(0.1)),
                      if (isExpiringSoon)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: const Color(0xFFF59E0B), width: 1),
                          ),
                          child: Text(
                            daysLeft == 0 ? '⏰ Λήγει σήμερα' : '⏰ Λήγει σε $daysLeft μέρ${daysLeft == 1 ? "α" : "ες"}',
                            style: GoogleFonts.dmSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFB45309),
                            ),
                          ),
                        ),
                      if (isMine)
                        _tagChip('Δική μου',
                            fg: AppColors.primary,
                            bg: AppColors.accent),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Salary (right side)
            if (salary.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    salary,
                    style: GoogleFonts.sora(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _tagChip(String label,
      {required Color fg, required Color bg}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: GoogleFonts.dmSans(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // MAP VIEW
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildMapView(BuildContext context) {
    if (!_locationGranted) {
      return _buildLocationPermissionOverlay(context);
    }
    return _buildMapWithJobs(context);
  }

  // ── Location permission overlay ───────────────────────────────────────────
  Widget _buildLocationPermissionOverlay(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Blurred green grid background
        ClipRect(
          child: Container(
            color: const Color(0xFF166534),
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 8, crossAxisSpacing: 1, mainAxisSpacing: 1),
              itemBuilder: (_, __) => Container(
                color: const Color(0xFF15803D).withOpacity(0.6),
              ),
            ),
          ),
        ),
        // Dark overlay
        Container(color: const Color(0x72000000)),
        // Bottom sheet
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            margin: EdgeInsets.fromLTRB(
                0, 0, 0, MediaQuery.of(context).padding.bottom),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 20),
                // Icon
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Text('📍',
                      style: TextStyle(fontSize: 26)),
                ),
                const SizedBox(height: 16),
                // Title
                Text(
                  'Ενεργοποίησε\nτην τοποθεσία σου',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.sora(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                // Description
                Text(
                  'Δες τις αγγελίες κοντά σου στον χάρτη και μάθε πόσο μακριά βρίσκεται κάθε θέση.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                      fontSize: 13, color: AppColors.sub, height: 1.5),
                ),
                const SizedBox(height: 16),
                // Benefit rows
                _benefitRow(
                  emoji: '🎯',
                  title: 'Αγγελίες κοντά σου',
                  subtitle: 'Βλέπεις τις θέσεις στον χάρτη',
                ),
                const SizedBox(height: 8),
                _benefitRow(
                  emoji: '📏',
                  title: 'Απόσταση σε km',
                  subtitle: 'Ξέρεις πόσο μακριά είναι',
                ),
                const SizedBox(height: 20),
                // Enable button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _locationLoading ? null : _requestLocation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: _locationLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white),
                          )
                        : Text(
                            '📍 Ενεργοποίηση τοποθεσίας',
                            style: GoogleFonts.sora(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 10),
                // "Όχι τώρα" text button
                TextButton(
                  onPressed: () => setState(() => _mapView = false),
                  child: Text(
                    'Όχι τώρα',
                    style: GoogleFonts.dmSans(
                        color: AppColors.sub,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _benefitRow({
    required String emoji,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.sora(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text),
              ),
              Text(
                subtitle,
                style: GoogleFonts.dmSans(
                    fontSize: 11, color: AppColors.sub),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Map with jobs ─────────────────────────────────────────────────────────
  Widget _buildMapWithJobs(BuildContext context) {
    return StreamBuilder<LocalQuerySnapshot>(
      stream: LocalStore.instance.queryStream('job_posts'),
      builder: (context, snap) {
        final docs = snap.data?.docs ?? [];

        // Only docs with lat/lng
        final geoJobs = docs.where((d) {
          final p = d.data() ?? {};
          return p['lat'] != null && p['lng'] != null;
        }).toList();

        // Sort by distance
        final myLat = _myPosition!.latitude;
        final myLng = _myPosition!.longitude;

        geoJobs.sort((a, b) {
          final pa = a.data() ?? {};
          final pb = b.data() ?? {};
          final da = _distanceKm(myLat, myLng,
              (pa['lat'] as num).toDouble(), (pa['lng'] as num).toDouble());
          final db = _distanceKm(myLat, myLng,
              (pb['lat'] as num).toDouble(), (pb['lng'] as num).toDouble());
          return da.compareTo(db);
        });

        final nearbyJobs = geoJobs.take(10).toList();
        final closestTwo = nearbyJobs.take(2).toList();

        // Available users stream — filter locally
        return StreamBuilder<LocalQuerySnapshot>(
          stream: LocalStore.instance.queryStream('users',
              whereField: 'available', whereValue: true),
          builder: (context, userSnap) {
            final now = DateTime.now();
            final availableUsers = (userSnap.data?.docs ?? []).where((d) {
              final p = d.data() ?? {};
              if (p['lat'] == null || p['lng'] == null) return false;
              final v = p['availableUntil'];
              if (v is! String) return false;
              final dt = DateTime.tryParse(v);
              return dt != null && dt.isAfter(now);
            }).toList();

        return Stack(
          children: [
            // Map
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: LatLng(myLat, myLng),
                initialZoom: 12.0,
                onTap: (_, __) => setState(() {
                  _selectedPinId = null;
                  _selectedUserId = null;
                  _selectedUserData = null;
                }),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.ergasia.ergasiagr',
                ),
                // Job pins
                MarkerLayer(
                  markers: [
                    // My location dot
                    Marker(
                      point: LatLng(myLat, myLng),
                      width: 24,
                      height: 24,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: Colors.white, width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.4),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Job pins
                    ...geoJobs.map((d) {
                      final p = d.data() ?? {};
                      final lat =
                          (p['lat'] as num).toDouble();
                      final lng =
                          (p['lng'] as num).toDouble();
                      final name = _s(p['company'])
                          .isNotEmpty
                          ? _s(p['company'])
                          : _s(p['authorName']);
                      final selected = _selectedPinId == d.id;

                      return Marker(
                        point: LatLng(lat, lng),
                        width: 110,
                        height: 36,
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _selectedPinId = selected ? null : d.id;
                            _selectedUserId = null;
                            _selectedUserData = null;
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.primary
                                  : Colors.white,
                              borderRadius:
                                  BorderRadius.circular(999),
                              border: Border.all(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.border,
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      Colors.black.withOpacity(0.12),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              name.isNotEmpty
                                  ? name
                                  : 'Αγγελία',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.dmSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? Colors.white
                                    : AppColors.text,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
                // Available users — green dots
                MarkerLayer(
                  markers: availableUsers.map((d) {
                    final p = d.data() ?? {};
                    final lat = (p['lat'] as num).toDouble();
                    final lng = (p['lng'] as num).toDouble();
                    final name = _s(p['nickname']).isNotEmpty
                        ? _s(p['nickname'])
                        : _s(p['job']);
                    final isSelected = _selectedUserId == d.id;
                    return Marker(
                      point: LatLng(lat, lng),
                      width: 120,
                      height: 44,
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _selectedUserId = isSelected ? null : d.id;
                          _selectedUserData = isSelected ? null : p;
                          _selectedPinId = null;
                        }),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 5),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.green
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: AppColors.green,
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.green.withOpacity(0.25),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppColors.green,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      name.isNotEmpty ? name : 'Διαθέσιμος',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.dmSans(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: isSelected
                                            ? Colors.white
                                            : AppColors.green,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),

            // Bottom sheet: nearby jobs
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                margin: EdgeInsets.fromLTRB(
                    12,
                    0,
                    12,
                    MediaQuery.of(context).padding.bottom +
                        kBottomNavigationBarHeight +
                        8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.10),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Κοντά σου',
                          style: GoogleFonts.sora(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.accent2,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${nearbyJobs.length}',
                            style: GoogleFonts.sora(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (closestTwo.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Δεν βρέθηκαν αγγελίες με τοποθεσία.',
                          style: GoogleFonts.dmSans(
                              color: AppColors.sub, fontSize: 12),
                        ),
                      )
                    else ...[
                      const SizedBox(height: 10),
                      ...closestTwo.map((d) {
                        final p = d.data() ?? {};
                        final title = _s(p['title']);
                        final company = _s(p['company'])
                            .isNotEmpty
                            ? _s(p['company'])
                            : _s(p['authorName']);
                        final lat =
                            (p['lat'] as num).toDouble();
                        final lng =
                            (p['lng'] as num).toDouble();
                        final dist = _distanceKm(
                            myLat, myLng, lat, lng);
                        final distStr =
                            dist < 1.0
                                ? '${(dist * 1000).round()} m'
                                : '${dist.toStringAsFixed(1)} km';

                        return Padding(
                          padding:
                              const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title.isEmpty
                                          ? '(Χωρίς τίτλο)'
                                          : title,
                                      maxLines: 1,
                                      overflow:
                                          TextOverflow.ellipsis,
                                      style: GoogleFonts.sora(
                                        fontSize: 12,
                                        fontWeight:
                                            FontWeight.w700,
                                        color: AppColors.text,
                                      ),
                                    ),
                                    Text(
                                      '$company · $distStr',
                                      style: GoogleFonts.dmSans(
                                        fontSize: 10,
                                        color: AppColors.sub,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              GestureDetector(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        JobPostDetailsScreen(
                                            doc: d),
                                  ),
                                ),
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6),
                                  decoration: BoxDecoration(
                                    color: AppColors.accent,
                                    borderRadius:
                                        BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    'Δες →',
                                    style: GoogleFonts.sora(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ),

            // Available user card — shows when green dot is tapped
            if (_selectedUserId != null && _selectedUserData != null)
              Positioned(
                left: 12,
                right: 12,
                top: 12,
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: AppColors.green, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: AppColors.green,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Διαθέσιμος τώρα',
                              style: GoogleFonts.dmSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.green,
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => setState(() {
                                _selectedUserId = null;
                                _selectedUserData = null;
                              }),
                              child: const Icon(Icons.close,
                                  size: 16, color: AppColors.sub),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _s(_selectedUserData!['nickname'])
                                            .isNotEmpty
                                        ? _s(_selectedUserData![
                                            'nickname'])
                                        : 'Ανώνυμος',
                                    style: GoogleFonts.sora(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.text,
                                    ),
                                  ),
                                  if (_s(_selectedUserData!['job'])
                                      .isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      _s(_selectedUserData!['job']),
                                      style: GoogleFonts.dmSans(
                                        fontSize: 12,
                                        color: AppColors.sub,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            GestureDetector(
                              onTap: () async {
                                if (_selectedUserId == null) return;
                                final chatRepo = ChatRepo();
                                final chatId = await chatRepo
                                    .getOrCreateChat(_selectedUserId!);
                                if (!context.mounted) return;
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ChatRoomScreen(
                                      chatId: chatId,
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 9),
                                decoration: BoxDecoration(
                                  color: AppColors.green,
                                  borderRadius:
                                      BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Μήνυμα',
                                  style: GoogleFonts.sora(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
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
          ],
        );
          }, // end users StreamBuilder builder
        ); // end users StreamBuilder
      },
    );
  }

}
