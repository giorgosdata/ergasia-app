import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:ergasiagr/services/local/local_auth_service.dart';
import 'package:ergasiagr/services/local/local_store.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ergasiagr/app/theme.dart';
import 'package:ergasiagr/features/job/ui/job_post_details_screen.dart';
import 'package:ergasiagr/features/profile/ui/user_profile_screen.dart';

// ---------------------------------------------------------------------------
// MODEL
// ---------------------------------------------------------------------------

class _JobPin {
  final String id;
  final String title;
  final String company; // createdBy uid used as fallback, but we store title
  final String city;
  final String type;
  final String category;
  final double salary;
  final LatLng position;
  final double distanceMeters;
  final Map<String, dynamic> doc;

  _JobPin({
    required this.id,
    required this.title,
    required this.company,
    required this.city,
    required this.type,
    required this.category,
    required this.salary,
    required this.position,
    required this.distanceMeters,
    required this.doc,
  });
}

class _UserPin {
  final String uid;
  final String nickname;
  final String job;
  final String role; // 'worker' | 'employer' | ''
  final double mapRadiusKm;
  final LatLng position;
  final double distanceMeters;

  _UserPin({
    required this.uid,
    required this.nickname,
    required this.job,
    required this.role,
    required this.mapRadiusKm,
    required this.position,
    required this.distanceMeters,
  });
}

enum _LocState {
  loading,
  granted,
  denied,
  permanentlyDenied,
  serviceDisabled,
  error,
}

// ---------------------------------------------------------------------------
// SCREEN
// ---------------------------------------------------------------------------

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  // Radius settings
  static const String _prefsRadiusKey = 'mapRadiusKm';
  static const double _minRadiusKm = 1.0;
  static const double _maxRadiusKm = 50.0;
  static const double _defaultRadiusKm = 8.0;

  double _radiusKm = _defaultRadiusKm;

  // Location state
  _LocState _locState = _LocState.loading;
  LatLng? _myLatLng;

  // Map controller
  final MapController _mapController = MapController();

  // Search
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Selected pin
  String? _selectedPinId;

  // Jobs
  List<_JobPin> _jobPins = [];
  bool _loadingJobs = false;

  // Users with location
  List<_UserPin> _userPins = [];
  String? _selectedUserUid;

  // Refresh
  bool _refreshing = false;

  // Bottom sheet
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();

  @override
  void initState() {
    super.initState();
    _loadRadius();
    _ensureMyLocation();
  }

  @override
  void dispose() {
    _mapController.dispose();
    _searchController.dispose();
    _sheetController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // HELPERS
  // ---------------------------------------------------------------------------

  double _meters(double km) => km * 1000.0;
  String _s(dynamic v) => (v ?? '').toString().trim();

  double _distKm(double m) => m / 1000.0;

  String _formatDistance(double meters) {
    if (meters < 1000) return '${meters.round()} m';
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  // ---------------------------------------------------------------------------
  // PREFS
  // ---------------------------------------------------------------------------

  Future<void> _loadRadius() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getDouble(_prefsRadiusKey);
    if (!mounted) return;
    setState(() {
      _radiusKm = (v ?? _defaultRadiusKm).clamp(_minRadiusKm, _maxRadiusKm);
    });
  }

  Future<void> _saveRadius(double km) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_prefsRadiusKey, km);
    // Also persist to Firestore so other users can see your search radius
    final uid = LocalAuthService.instance.currentUser?.uid;
    if (uid != null) {
      await LocalStore.instance.set('users', uid, {'mapRadiusKm': km}, merge: true);
    }
  }

  // ---------------------------------------------------------------------------
  // LOCATION
  // ---------------------------------------------------------------------------

  Future<void> _ensureMyLocation() async {
    if (mounted) setState(() => _locState = _LocState.loading);

    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      if (mounted) setState(() => _locState = _LocState.serviceDisabled);
      return;
    }

    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.deniedForever) {
      if (mounted) setState(() => _locState = _LocState.permanentlyDenied);
      return;
    }
    if (perm == LocationPermission.denied) {
      if (mounted) setState(() => _locState = _LocState.denied);
      return;
    }

    Position? pos;
    try {
      pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
    } catch (_) {
      try {
        pos = await Geolocator.getLastKnownPosition();
      } catch (_) {
        pos = null;
      }
    }

    if (!mounted) return;
    if (pos == null) {
      setState(() => _locState = _LocState.error);
      return;
    }

    setState(() {
      _myLatLng = LatLng(pos!.latitude, pos.longitude);
      _locState = _LocState.granted;
    });

    await Future.wait([_loadJobPins(), _loadUserPins()]);
  }

  Future<void> _refresh() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    await _ensureMyLocation();
    if (!mounted) return;
    setState(() => _refreshing = false);

    if (_myLatLng != null) {
      _mapController.move(_myLatLng!, 13.0);
    }
  }

  void _showRadiusSheet(BuildContext context) {
    double tempRadius = _radiusKm;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(
            24, 20, 24, 24 + MediaQuery.of(ctx).padding.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(Icons.radar, size: 20, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Text(
                    'Ακτίνα αναζήτησης',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.text,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${tempRadius.round()} km',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SliderTheme(
                data: SliderThemeData(
                  activeTrackColor: AppColors.primary,
                  inactiveTrackColor: AppColors.accent2,
                  thumbColor: AppColors.primary,
                  overlayColor: AppColors.primary.withValues(alpha: 0.12),
                  trackHeight: 4,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                ),
                child: Slider(
                  value: tempRadius,
                  min: _minRadiusKm,
                  max: _maxRadiusKm,
                  divisions: (_maxRadiusKm - _minRadiusKm).round(),
                  onChanged: (v) => setSheet(() => tempRadius = v),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${_minRadiusKm.round()} km',
                      style: GoogleFonts.inter(fontSize: 12, color: AppColors.sub)),
                  Text('${_maxRadiusKm.round()} km',
                      style: GoogleFonts.inter(fontSize: 12, color: AppColors.sub)),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () async {
                    Navigator.pop(ctx);
                    setState(() => _radiusKm = tempRadius);
                    await _saveRadius(tempRadius);
                    await Future.wait([_loadJobPins(), _loadUserPins()]);
                  },
                  child: Text(
                    'Εφαρμογή',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // FIRESTORE – USER PINS
  // ---------------------------------------------------------------------------

  Future<void> _loadUserPins() async {
    if (_myLatLng == null) return;
    try {
      final snap = await LocalStore.instance.query('users');
      final pins = <_UserPin>[];
      final myId = LocalAuthService.instance.currentUser?.uid ?? '';
      for (final doc in snap.docs) {
        if (doc.id == myId) continue;
        final data = doc.data() ?? {};
        if (data['locationShared'] != true) continue;
        final loc = data['loc'];
        if (loc is! Map) continue;
        final rawLat = loc['lat'];
        final rawLng = loc['lng'];
        final uLat = (rawLat is num) ? rawLat.toDouble() : double.tryParse('$rawLat');
        final uLng = (rawLng is num) ? rawLng.toDouble() : double.tryParse('$rawLng');
        if (uLat == null || uLng == null) continue;

        final dist = Geolocator.distanceBetween(
          _myLatLng!.latitude,
          _myLatLng!.longitude,
          uLat,
          uLng,
        );
        if (dist > _meters(_radiusKm)) continue;

        final rawRadius = data['mapRadiusKm'];
        final userRadius = (rawRadius is num) ? rawRadius.toDouble() : 0.0;
        pins.add(_UserPin(
          uid: doc.id,
          nickname: _s(data['nickname']),
          job: _s(data['job']),
          role: _s(data['role']),
          mapRadiusKm: userRadius,
          position: LatLng(uLat, uLng),
          distanceMeters: dist,
        ));
      }
      pins.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
      if (!mounted) return;
      setState(() => _userPins = pins);
    } catch (e) {
    }
  }

  // ---------------------------------------------------------------------------
  // FIRESTORE – JOB POSTS
  // ---------------------------------------------------------------------------

  Future<void> _loadJobPins() async {
    if (_myLatLng == null) return;
    if (!mounted) return;
    setState(() => _loadingJobs = true);

    try {
      final snap = await LocalStore.instance.query('job_posts');

      final pins = <_JobPin>[];

      for (final doc in snap.docs) {
        final data = doc.data() ?? {};
        // Support both top-level lat/lng and nested loc map
        final locMap = data['loc'];
        final lat = (locMap is Map) ? locMap['lat'] : data['lat'];
        final lng = (locMap is Map) ? locMap['lng'] : data['lng'];
        if (lat == null || lng == null) continue;

        final otherLat =
            (lat is num) ? lat.toDouble() : double.tryParse('$lat');
        final otherLng =
            (lng is num) ? lng.toDouble() : double.tryParse('$lng');
        if (otherLat == null || otherLng == null) continue;

        final dist = Geolocator.distanceBetween(
          _myLatLng!.latitude,
          _myLatLng!.longitude,
          otherLat,
          otherLng,
        );

        if (dist > _meters(_radiusKm)) continue;

        pins.add(
          _JobPin(
            id: doc.id,
            title: _s(data['title']),
            company: _s(data['createdBy']),
            city: _s(data['city']),
            type: _s(data['type']),
            category: _s(data['category']),
            salary: (data['salary'] is num)
                ? (data['salary'] as num).toDouble()
                : 0.0,
            position: LatLng(otherLat, otherLng),
            distanceMeters: dist,
            doc: data,
          ),
        );
      }

      pins.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));

      if (!mounted) return;
      setState(() {
        _jobPins = pins;
        _loadingJobs = false;
      });
    } catch (e) {
      if (mounted) setState(() => _loadingJobs = false);
    }
  }

  // ---------------------------------------------------------------------------
  // FILTERED JOB PINS
  // ---------------------------------------------------------------------------

  List<_JobPin> get _filteredPins {
    if (_searchQuery.isEmpty) return _jobPins;
    final q = _searchQuery.toLowerCase();
    return _jobPins.where((p) {
      return p.title.toLowerCase().contains(q) ||
          p.city.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q);
    }).toList();
  }

  _JobPin? get _closestPin =>
      _filteredPins.isNotEmpty ? _filteredPins.first : null;

  _JobPin? get _selectedPin {
    if (_selectedPinId == null) return null;
    try {
      return _filteredPins.firstWhere((p) => p.id == _selectedPinId);
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // NAVIGATION
  // ---------------------------------------------------------------------------

  void _openJobDetail(Map<String, dynamic> docData, String docId) async {
    final snap = await LocalStore.instance.get('job_posts', docId);
    if (!mounted) return;
    if (snap.exists) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => JobPostDetailsScreen(doc: snap),
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (_locState == _LocState.loading) {
      return const Scaffold(
        backgroundColor: AppColors.bg,
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    if (_locState != _LocState.granted || _myLatLng == null) {
      return _LocationPermissionScreen(
        state: _locState,
        onEnable: () async {
          if (_locState == _LocState.serviceDisabled) {
            await Geolocator.openLocationSettings();
          } else if (_locState == _LocState.permanentlyDenied) {
            await Geolocator.openAppSettings();
          }
          await _ensureMyLocation();
        },
        onDismiss: () {},
      );
    }

    final filtered = _filteredPins;
    final closest = _closestPin;
    final selected = _selectedPin;
    final selectedUser = _selectedUserUid == null
        ? null
        : _userPins.where((u) => u.uid == _selectedUserUid).firstOrNull;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          // ── MAP ──────────────────────────────────────────────────────────
          Positioned.fill(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _myLatLng!,
                initialZoom: 13.0,
                onTap: (_, __) => setState(() {
                  _selectedPinId = null;
                  _selectedUserUid = null;
                }),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.ergasia.ergasiagr',
                ),
                // Radius circle approximated with a polygon
                _RadiusCircleLayer(
                  center: _myLatLng!,
                  radiusMeters: _meters(_radiusKm),
                ),
                // Job pin markers
                MarkerLayer(
                  markers: [
                    // My location dot
                    Marker(
                      point: _myLatLng!,
                      width: 24,
                      height: 24,
                      child: _MyLocationDot(),
                    ),
                    // Job pins
                    ...filtered.map((pin) {
                      final isSelected = pin.id == _selectedPinId;
                      return Marker(
                        point: pin.position,
                        width: isSelected ? 140 : 120,
                        height: 40,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedPinId = isSelected ? null : pin.id;
                              _selectedUserUid = null;
                            });
                            _mapController.move(pin.position, 14.0);
                          },
                          child: _JobMarkerBubble(
                            title: pin.title.isNotEmpty
                                ? pin.title
                                : pin.category,
                            isSelected: isSelected,
                          ),
                        ),
                      );
                    }),
                    // User pins (purple)
                    ..._userPins.map((user) {
                      final isSelected = user.uid == _selectedUserUid;
                      return Marker(
                        point: user.position,
                        width: isSelected ? 140 : 120,
                        height: 40,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedUserUid = isSelected ? null : user.uid;
                              _selectedPinId = null;
                            });
                            _mapController.move(user.position, 14.0);
                          },
                          child: _UserMarkerBubble(
                            name: user.nickname.isNotEmpty ? user.nickname : 'User',
                            isSelected: isSelected,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ],
            ),
          ),

          // ── HEADER + SEARCH BAR ──────────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Header(
                  refreshing: _refreshing,
                  onRefresh: _refresh,
                  radiusKm: _radiusKm,
                  onRadiusTap: () => _showRadiusSheet(context),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: _SearchBar(
                    controller: _searchController,
                    onChanged: (q) => setState(() => _searchQuery = q),
                  ),
                ),
              ],
            ),
          ),

          // ── SELECTED JOB DETAIL CARD ─────────────────────────────────────
          if (selected != null)
            Positioned(
              bottom: kBottomNavigationBarHeight +
                  MediaQuery.of(context).padding.bottom +
                  (closest != null ? 138 : 0) +
                  12,
              left: 16,
              right: 16,
              child: _SelectedJobCard(
                pin: selected,
                onTap: () => _openJobDetail(selected.doc, selected.id),
                onClose: () => setState(() => _selectedPinId = null),
                formatDistance: _formatDistance,
              ),
            ),

          // ── SELECTED USER CARD ───────────────────────────────────────────
          if (selectedUser != null)
            Positioned(
              bottom: kBottomNavigationBarHeight +
                  MediaQuery.of(context).padding.bottom +
                  (closest != null ? 138 : 0) +
                  12,
              left: 16,
              right: 16,
              child: _SelectedUserCard(
                user: selectedUser,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => UserProfileScreen(userId: selectedUser.uid),
                    ),
                  );
                },
                onClose: () => setState(() => _selectedUserUid = null),
                formatDistance: _formatDistance,
              ),
            ),

          // ── BOTTOM SHEET – CLOSEST JOB ───────────────────────────────────
          if (closest != null)
            Positioned(
              bottom: kBottomNavigationBarHeight +
                  MediaQuery.of(context).padding.bottom,
              left: 0,
              right: 0,
              child: _ClosestJobSheet(
                pin: closest,
                totalCount: filtered.length,
                onTap: () => _openJobDetail(closest.doc, closest.id),
                formatDistance: _formatDistance,
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// WIDGETS
// ---------------------------------------------------------------------------

/// White header bar with title "Χάρτης", radius pill, and refresh button.
class _Header extends StatelessWidget {
  const _Header({
    required this.refreshing,
    required this.onRefresh,
    required this.radiusKm,
    required this.onRadiusTap,
  });

  final bool refreshing;
  final VoidCallback onRefresh;
  final double radiusKm;
  final VoidCallback onRadiusTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top,
        left: 16,
        right: 16,
        bottom: 12,
      ),
      child: Row(
        children: [
          Text(
            'Χάρτης',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          const Spacer(),
          // Radius pill
          GestureDetector(
            onTap: onRadiusTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.radar, size: 14, color: AppColors.primary),
                  const SizedBox(width: 5),
                  Text(
                    '${radiusKm.round()} km',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: refreshing ? null : onRefresh,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (refreshing)
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primary,
                      ),
                    )
                  else
                    const Text('🔄', style: TextStyle(fontSize: 14)),
                  const SizedBox(width: 6),
                  Text(
                    'Ανανέωση',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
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
}

/// Search bar — "Αναζήτηση περιοχής..."
class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          const Icon(Icons.search, size: 18, color: AppColors.sub),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.text,
              ),
              decoration: InputDecoration(
                hintText: 'Αναζήτηση περιοχής...',
                hintStyle: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppColors.sub,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                controller.clear();
                onChanged('');
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Icon(Icons.close, size: 16, color: AppColors.sub),
              ),
            ),
        ],
      ),
    );
  }
}

/// Orange "my location" dot on the map.
class _MyLocationDot extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.35),
              blurRadius: 8,
              spreadRadius: 2,
            ),
          ],
        ),
      ),
    );
  }
}

/// White bubble marker for a job pin.
class _JobMarkerBubble extends StatelessWidget {
  const _JobMarkerBubble({required this.title, required this.isSelected});

  final String title;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            title.length > 16 ? '${title.substring(0, 14)}…' : title,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isSelected ? Colors.white : AppColors.text,
            ),
            maxLines: 1,
          ),
        ),
        // Pointer triangle
        CustomPaint(
          size: const Size(12, 6),
          painter: _TrianglePainter(
            color: isSelected ? AppColors.primary : AppColors.surface,
          ),
        ),
      ],
    );
  }
}

/// Purple bubble marker for a user pin.
class _UserMarkerBubble extends StatelessWidget {
  const _UserMarkerBubble({required this.name, required this.isSelected});

  final String name;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF7C3AED);
    const purpleBg = Color(0xFFF3EEFF);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? purple : purpleBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: purple,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.person, size: 12, color: Color(0xFF7C3AED)),
              const SizedBox(width: 4),
              Text(
                name.length > 12 ? '${name.substring(0, 10)}…' : name,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : purple,
                ),
                maxLines: 1,
              ),
            ],
          ),
        ),
        CustomPaint(
          size: const Size(12, 6),
          painter: _TrianglePainter(
            color: isSelected ? purple : purpleBg,
          ),
        ),
      ],
    );
  }
}

/// Card shown when a user pin is tapped.
class _SelectedUserCard extends StatelessWidget {
  const _SelectedUserCard({
    required this.user,
    required this.onTap,
    required this.onClose,
    required this.formatDistance,
  });

  final _UserPin user;
  final VoidCallback onTap;
  final VoidCallback onClose;
  final String Function(double) formatDistance;

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF7C3AED);
    const purpleBg = Color(0xFFF3EEFF);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: purple.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: purpleBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person, size: 22, color: purple),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  user.nickname.isNotEmpty ? user.nickname : 'Χρήστης',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (user.job.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    user.job,
                    style: GoogleFonts.inter(fontSize: 12, color: AppColors.sub),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.near_me, size: 12, color: Color(0xFF7C3AED)),
                        const SizedBox(width: 3),
                        Text(
                          formatDistance(user.distanceMeters),
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.sub,
                          ),
                        ),
                      ],
                    ),
                    if (user.role.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: user.role == 'employer'
                              ? AppColors.accent2
                              : AppColors.blueBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          user.role == 'employer' ? 'Εργοδότης' : 'Εργαζόμενος',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: user.role == 'employer'
                                ? AppColors.primaryDark
                                : AppColors.blue,
                          ),
                        ),
                      ),
                    if (user.mapRadiusKm > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '📡 ${user.mapRadiusKm.round()} km',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onClose,
            child: const Icon(Icons.close, size: 18, color: AppColors.sub),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: purple,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Προφίλ →',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  const _TrianglePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = ui.Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_TrianglePainter old) => old.color != color;
}

/// Radius filter slider card.
class _RadiusSlider extends StatelessWidget {
  const _RadiusSlider({
    required this.radiusKm,
    required this.minKm,
    required this.maxKm,
    required this.onChanged,
  });

  final double radiusKm;
  final double minKm;
  final double maxKm;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.radar, size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(
                'Ακτίνα αναζήτησης',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${radiusKm.round()} km',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.accent2,
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withValues(alpha: 0.12),
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            ),
            child: Slider(
              value: radiusKm,
              min: minKm,
              max: maxKm,
              divisions: (maxKm - minKm).round(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

/// Card shown when a pin is tapped.
class _SelectedJobCard extends StatelessWidget {
  const _SelectedJobCard({
    required this.pin,
    required this.onTap,
    required this.onClose,
    required this.formatDistance,
  });

  final _JobPin pin;
  final VoidCallback onTap;
  final VoidCallback onClose;
  final String Function(double) formatDistance;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.work_outline,
                    size: 20, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pin.title.isNotEmpty ? pin.title : 'Αγγελία',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (pin.city.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        pin.city,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.sub,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              GestureDetector(
                onTap: onClose,
                child: const Icon(Icons.close, size: 18, color: AppColors.sub),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.near_me, size: 14, color: AppColors.primary),
              const SizedBox(width: 4),
              Text(
                formatDistance(pin.distanceMeters),
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.sub,
                ),
              ),
              if (pin.salary > 0) ...[
                const SizedBox(width: 12),
                const Icon(Icons.euro, size: 14, color: AppColors.sub),
                const SizedBox(width: 2),
                Text(
                  '${pin.salary.toStringAsFixed(0)}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.sub,
                  ),
                ),
              ],
              const Spacer(),
              GestureDetector(
                onTap: onTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Δες →',
                    style: GoogleFonts.inter(
                      fontSize: 13,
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
    );
  }
}

/// Bottom sheet showing the closest job.
class _ClosestJobSheet extends StatelessWidget {
  const _ClosestJobSheet({
    required this.pin,
    required this.totalCount,
    required this.onTap,
    required this.formatDistance,
  });

  final _JobPin pin;
  final int totalCount;
  final VoidCallback onTap;
  final String Function(double) formatDistance;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 130,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 12,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Handle
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.work_outline,
                        size: 22, color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pin.title.isNotEmpty ? pin.title : 'Αγγελία',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            if (pin.city.isNotEmpty) ...[
                              Text(
                                pin.city,
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: AppColors.sub,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 3,
                                height: 3,
                                decoration: const BoxDecoration(
                                  color: AppColors.sub,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Text(
                              formatDistance(pin.distanceMeters),
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                            if (totalCount > 1) ...[
                              const SizedBox(width: 8),
                              Text(
                                '+${totalCount - 1} ακόμα',
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  color: AppColors.sub,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: onTap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Text(
                        'Δες →',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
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
}

/// Approximate radius circle drawn as a filled polygon using flutter_map's
/// PolygonLayer. We use a CircleLayer alternative via PolygonLayer with many
/// sides to avoid needing a separate plugin.
class _RadiusCircleLayer extends StatelessWidget {
  const _RadiusCircleLayer({
    required this.center,
    required this.radiusMeters,
  });

  final LatLng center;
  final double radiusMeters;

  @override
  Widget build(BuildContext context) {
    const steps = 64;
    final points = List.generate(steps, (i) {
      final angle = (i / steps) * 2 * math.pi;
      // 1 degree latitude ≈ 111320 m
      final dLat = (radiusMeters / 111320.0) * math.cos(angle);
      final dLng = (radiusMeters /
              (111320.0 * math.cos(center.latitudeInRad))) *
          math.sin(angle);
      return LatLng(center.latitude + dLat, center.longitude + dLng);
    });

    return PolygonLayer(
      polygons: [
        Polygon(
          points: points,
          color: AppColors.primary.withValues(alpha: 0.08),
          borderColor: AppColors.primary.withValues(alpha: 0.4),
          borderStrokeWidth: 1.5,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// LOCATION PERMISSION SCREEN
// ---------------------------------------------------------------------------

class _LocationPermissionScreen extends StatelessWidget {
  const _LocationPermissionScreen({
    required this.state,
    required this.onEnable,
    required this.onDismiss,
  });

  final _LocState state;
  final VoidCallback onEnable;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          // Blurred map background (static placeholder)
          Positioned.fill(
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFE5E7EB), Color(0xFFD1D5DB)],
                  ),
                ),
              ),
            ),
          ),
          // Bottom sheet overlay
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.fromLTRB(
                24,
                28,
                24,
                24 + MediaQuery.of(context).padding.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 24),
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  // Icon
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          width: 2),
                    ),
                    child: const Icon(Icons.location_on,
                        size: 28, color: AppColors.primary),
                  ),
                  const SizedBox(height: 20),
                  // Title
                  Text(
                    'Ενεργοποίησε\nτην τοποθεσία σου',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.text,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    state == _LocState.permanentlyDenied
                        ? 'Έχεις απορρίψει την άδεια τοποθεσίας. Άνοιξε τις Ρυθμίσεις για να την επιτρέψεις.'
                        : state == _LocState.serviceDisabled
                            ? 'Ενεργοποίησε το GPS της συσκευής σου για να βλέπεις αγγελίες κοντά σου στον χάρτη.'
                            : 'Χρειαζόμαστε πρόσβαση στην τοποθεσία σου για να σου δείξουμε θέσεις εργασίας κοντά σου.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppColors.sub,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Benefit rows
                  _BenefitRow(
                    icon: Icons.search,
                    text: 'Βρες αγγελίες στην περιοχή σου',
                  ),
                  const SizedBox(height: 8),
                  _BenefitRow(
                    icon: Icons.near_me,
                    text: 'Δες απόσταση από κάθε θέση εργασίας',
                  ),
                  const SizedBox(height: 24),
                  // Primary button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: onEnable,
                      icon: const Icon(Icons.location_on, size: 18),
                      label: Text(
                        state == _LocState.permanentlyDenied
                            ? '📍 Άνοιγμα Ρυθμίσεων'
                            : state == _LocState.serviceDisabled
                                ? '📍 Ρυθμίσεις τοποθεσίας'
                                : '📍 Ενεργοποίηση τοποθεσίας',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Dismiss
                  TextButton(
                    onPressed: onDismiss,
                    child: Text(
                      'Όχι τώρα',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppColors.sub,
                        fontWeight: FontWeight.w500,
                      ),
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
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
