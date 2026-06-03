import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mixalis_app/features/profile/ui/user_profile_screen.dart';
import 'package:mixalis_app/features/job/ui/job_post_details_screen.dart';
import 'package:mixalis_app/geo_helpers.dart';
import 'package:mixalis_app/services/location_service.dart';
import 'package:mixalis_app/features/profile/ui/settings_screen.dart';
import 'package:mixalis_app/l10n/app_localizations.dart';
import 'package:mixalis_app/app/theme.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  // ✅ Radius settings
  static const String _prefsRadiusKey = 'mapRadiusKm';
  static const double _minRadiusKm = 1.0;
  static const double _maxRadiusKm = 50.0;
  static const double _defaultRadiusKm = 8.0;

  double _radiusKm = _defaultRadiusKm;

  // ✅ UI settings
  static const double _zoomRight = 12;
  static const double _zoomExtraBottom = 14;

  // ✅ Offline visibility rules
  static const Duration _onlineWindow = Duration(minutes: 2);
  static const Duration _recentWindow = Duration(hours: 24);
  static const Duration _locationFreshWindow = Duration(days: 7);

  GoogleMapController? _map;
  LatLng? _myLatLng;

  // Track WHY we don't have a location yet, so the map screen can show
  // an actionable message instead of a forever spinner.
  _LocState _locState = _LocState.loading;

  // ✅ refresh to force rebuild
  int _refreshTick = 0;
  bool _refreshing = false;

  double _meters(double km) => km * 1000.0;
  String _s(dynamic v) => (v ?? '').toString().trim();

  Map<String, dynamic> _asMap(dynamic v) {
    if (v is Map) return Map<String, dynamic>.from(v);
    return <String, dynamic>{};
  }

  // ---------- LOCALE HELPERS ----------
  bool _isGreek(BuildContext context) =>
      Localizations.localeOf(context).languageCode.toLowerCase() == 'el';

  String _t(BuildContext context, String el, String en) =>
      _isGreek(context) ? el : en;

  void _openUserProfile(String uid) {
    if (uid.trim().isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => UserProfileScreen(userId: uid)),
    );
  }

  // ✅ Privacy jitter (~200m)
  LatLng _jitter(LatLng p, {double meters = 200}) {
    final r = meters / 111320.0;
    final dx = (math.Random(p.hashCode).nextDouble() * 2 - 1) * r;
    final dy = (math.Random(p.hashCode + 999).nextDouble() * 2 - 1) * r;
    return LatLng(p.latitude + dx, p.longitude + dy);
  }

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
  }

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

    // Try to get a fix fast. getCurrentPosition can hang indefinitely on
    // devices with weak GPS (indoors, basements, brand-new boot) so we:
    //   1. Fire it with a 10s hard timeout
    //   2. If that fails, fall back to the last cached position
    //   3. If even that returns null, surface the error UI
    Position? pos;
    try {
      pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
    } catch (_) {
      // Timeout, no signal, or platform error — try the cache.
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
    // Persist our position so other users' geohash-bucketed queries
    // can find us. Without this, a user who grants location permission
    // after the initial app launch never becomes visible on others' maps.
    // Fire-and-forget — render the map immediately.
    unawaited(LocationService().writePosition(pos.latitude, pos.longitude));
  }

  Future<void> _refresh() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);

    await _ensureMyLocation();

    if (!mounted) return;
    setState(() {
      _refreshTick++; // ✅ force rebuild
      _refreshing = false;
    });

    if (_myLatLng != null && _map != null) {
      _map!.animateCamera(CameraUpdate.newLatLng(_myLatLng!));
    }
  }

  @override
  void initState() {
    super.initState();
    _loadRadius();
    _ensureMyLocation();
  }

  // ---------- STATUS BADGE ----------
  Widget _statusBadge(Map<String, dynamic> st, String label) {
    if (label.isEmpty) return const SizedBox.shrink();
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
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: fg),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- TIME HELPERS ----------
  DateTime? _tsToDate(dynamic ts) {
    if (ts is Timestamp) return ts.toDate();
    return null;
  }

  String _timeAgo(BuildContext context, DateTime dt) {
    final l10n = AppLocalizations.of(context)!;
    final d = DateTime.now().difference(dt);

    if (d.inSeconds < 60) return l10n.timeJustNow;

    if (d.inMinutes < 60) return l10n.timeMinutesAgo(d.inMinutes);

    if (d.inHours < 48) return l10n.timeHoursAgo(d.inHours);

    return l10n.timeDaysAgo(d.inDays);
  }

  // ✅ ONLINE window (online/idle + lastActiveAt within 2m)
  bool _isOnlineNow(Map<String, dynamic> u) {
    final presence = _asMap(u['presence']);
    final state = _s(presence['state']); // online | idle | offline
    if (state != 'online' && state != 'idle') return false;

    final last = _tsToDate(presence['lastActiveAt']);
    if (last == null) return false;

    return DateTime.now().difference(last) <= _onlineWindow;
  }

  bool _isRecentlySeen(Map<String, dynamic> u) {
    final presence = _asMap(u['presence']);
    final last = _tsToDate(presence['lastActiveAt']);
    if (last == null) return false;
    return DateTime.now().difference(last) <= _recentWindow;
  }

  bool _isLocationFresh(Map<String, dynamic> u) {
    final loc = _asMap(u['location']);
    final updated = _tsToDate(loc['updatedAt']);
    if (updated == null) return true; // backward compat
    return DateTime.now().difference(updated) <= _locationFreshWindow;
  }

  // ---------- STATUS LINE ----------
  String _statusLineFrom(Map<String, dynamic> st, AppLocalizations l10n) {
    if (st.isEmpty) return '';

    final privacy = (st['privacy'] ?? 'open').toString();
    final openToWork = st['openToWork'] == true;
    final newInCity = st['newInCityJobMarket'] == true;
    final hiring = st['hiring'] == true;
    final openToopportunities = st['openToOpportunities'] == true;

    final parts = <String>[
      privacy == 'private' ? l10n.statusPrivateShort : l10n.statusOpenShort,
      if (openToWork) l10n.statusAvailableShort,
      if (newInCity) l10n.statusNewShort,
      if (hiring) l10n.statusHiringShort,
      if (openToopportunities) l10n.statusOpenToOpportunities,
    ];

    return parts.join(' • ');
  }

  // ---------- COUNTRY FLAG HELPERS ----------
  static const Map<String, String> _countryIso = {
    'greece': 'GR', 'ελλάδα': 'GR', 'ελλαδα': 'GR',
    'germany': 'DE', 'γερμανία': 'DE', 'γερμανια': 'DE',
    'albania': 'AL', 'αλβανία': 'AL', 'αλβανια': 'AL',
    'bulgaria': 'BG', 'βουλγαρία': 'BG', 'βουλγαρια': 'BG',
    'romania': 'RO', 'ρουμανία': 'RO', 'ρουμανια': 'RO',
    'uk': 'GB', 'united kingdom': 'GB', 'αγγλία': 'GB', 'αγγλια': 'GB',
    'france': 'FR', 'γαλλία': 'FR', 'γαλλια': 'FR',
    'italy': 'IT', 'ιταλία': 'IT', 'ιταλια': 'IT',
    'spain': 'ES', 'ισπανία': 'ES', 'ισπανια': 'ES',
    'portugal': 'PT', 'πορτογαλία': 'PT', 'πορτογαλια': 'PT',
    'russia': 'RU', 'ρωσία': 'RU', 'ρωσια': 'RU',
    'ukraine': 'UA', 'ουκρανία': 'UA', 'ουκρανια': 'UA',
    'turkey': 'TR', 'τουρκία': 'TR', 'τουρκια': 'TR',
    'syria': 'SY', 'συρία': 'SY', 'συρια': 'SY',
    'iran': 'IR', 'ιράν': 'IR', 'ιραν': 'IR',
    'pakistan': 'PK', 'πακιστάν': 'PK', 'παπιστάν': 'PK',
    'egypt': 'EG', 'αίγυπτος': 'EG', 'αιγυπτος': 'EG',
    'cyprus': 'CY', 'κύπρος': 'CY', 'κυπρος': 'CY',
    'usa': 'US', 'united states': 'US', 'ηπα': 'US',
    'australia': 'AU', 'αυστραλία': 'AU',
    'canada': 'CA', 'καναδάς': 'CA',
    'netherlands': 'NL', 'ολλανδία': 'NL',
    'belgium': 'BE', 'βέλγιο': 'BE',
    'switzerland': 'CH', 'ελβετία': 'CH',
    'austria': 'AT', 'αυστρία': 'AT',
    'poland': 'PL', 'πολωνία': 'PL',
    'czech republic': 'CZ', 'τσεχία': 'CZ',
    'hungary': 'HU', 'ουγγαρία': 'HU',
    'serbia': 'RS', 'σερβία': 'RS',
    'croatia': 'HR', 'κροατία': 'HR',
    'north macedonia': 'MK', 'βόρεια μακεδονία': 'MK',
    'sweden': 'SE', 'σουηδία': 'SE',
    'norway': 'NO', 'νορβηγία': 'NO',
    'denmark': 'DK', 'δανία': 'DK',
    'finland': 'FI', 'φινλανδία': 'FI',
    'iraq': 'IQ', 'ιράκ': 'IQ',
    'jordan': 'JO', 'ιορδανία': 'JO',
    'lebanon': 'LB', 'λίβανος': 'LB',
    'israel': 'IL', 'ισραήλ': 'IL',
    'saudi arabia': 'SA', 'σαουδική αραβία': 'SA',
    'uae': 'AE', 'united arab emirates': 'AE',
    'morocco': 'MA', 'μαρόκο': 'MA',
    'india': 'IN', 'ινδία': 'IN',
    'china': 'CN', 'κίνα': 'CN',
    'japan': 'JP', 'ιαπωνία': 'JP',
    'brazil': 'BR', 'βραζιλία': 'BR',
    'argentina': 'AR', 'αργεντινή': 'AR',
    'netherlands antilles': 'NL',
  };

  String _countryFlag(String countryName) {
    if (countryName.isEmpty) return '';
    final iso = _countryIso[countryName.toLowerCase().trim()];
    if (iso == null || iso.length != 2) return '';
    const base = 0x1F1E6;
    return String.fromCharCode(iso.codeUnitAt(0) - 65 + base) +
        String.fromCharCode(iso.codeUnitAt(1) - 65 + base);
  }

  // ---------- MARKER ICONS (CACHE) ----------
  final Map<String, BitmapDescriptor> _markerCache = {};

  String _statusKey(Map<String, dynamic> st) {
    final privacy = (st['privacy'] ?? 'open').toString();
    final openToWork = st['openToWork'] == true ? '1' : '0';
    final newInCity = st['newInCityJobMarket'] == true ? '1' : '0';
    final hiring = st['hiring'] == true ? '1' : '0';
    return '$privacy-$openToWork-$newInCity-$hiring';
  }

  String _markerLabel(Map<String, dynamic> st, String countryOfOrigin) {
    final flag = _countryFlag(countryOfOrigin);
    if (flag.isNotEmpty) return flag;

    // fallback: status icons
    final parts = <String>[];
    if (st['openToWork'] == true) parts.add('🔍');
    if (st['hiring'] == true) parts.add('📢');
    if (st['newInCityJobMarket'] == true) parts.add('🧭');
    if (st['openToOpportunities'] == true) parts.add('💡');
    return parts.join();
  }

  Color _markerColor(Map<String, dynamic> st) {
    final openToWork = st['openToWork'] == true;
    final newInCity = st['newInCityJobMarket'] == true;
    final hiring = st['hiring'] == true;
    final openToopportunities = st['openToOpportunities'] == true;

    if (hiring) return AppColors.statusHiringFg;
    if (openToWork) return AppColors.statusOpenToWorkFg;
    if (openToopportunities) return AppColors.statusOpenToOppFg;
    if (newInCity) return AppColors.statusNewInCityFg;
    return AppColors.deepTeal;
  }

  Future<BitmapDescriptor> _getMarkerIcon(
    Map<String, dynamic> st, {
    required bool online,
    required String countryOfOrigin,
  }) async {
    final flag = _countryFlag(countryOfOrigin);
    final key = '${online ? "on" : "off"}-${_statusKey(st)}-$flag';
    final cached = _markerCache[key];
    if (cached != null) return cached;

    final label = _markerLabel(st, countryOfOrigin);
    final color = online ? _markerColor(st) : const Color(0xFF9E9E9E);

    final icon = await _buildPinWithEmojiLabel(label: label, color: color);
    _markerCache[key] = icon;
    return icon;
  }

  Future<BitmapDescriptor> _buildPinWithEmojiLabel({
    required String label,
    required Color color,
  }) async {
    const int size = 180;
    const double cx = size / 2;
    const double cy = size / 2 - 8;
    const double outerR = 54.0;
    const double innerR = 40.0;

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final center = const ui.Offset(cx, cy);

    // Drop shadow
    final shadowPaint = ui.Paint()
      ..color = const Color(0x55000000)
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 10);
    canvas.drawCircle(center.translate(0, 4), outerR, shadowPaint);

    // White outline for contrast against any map background
    final outlinePaint = ui.Paint()..color = const Color(0xFFFFFFFF);
    canvas.drawCircle(center, outerR + 4, outlinePaint);

    // Colored circle
    final circlePaint = ui.Paint()..color = color;
    canvas.drawCircle(center, outerR, circlePaint);

    // Pointer
    final pointerPath = ui.Path()
      ..moveTo(cx, cy + outerR + 22)
      ..lineTo(cx - 14, cy + outerR - 4)
      ..lineTo(cx + 14, cy + outerR - 4)
      ..close();
    canvas.drawPath(pointerPath, outlinePaint..color = const Color(0xFFFFFFFF));
    canvas.drawPath(pointerPath, circlePaint);

    // Inner white circle
    final innerPaint = ui.Paint()..color = const Color(0xFFFFFFFF);
    canvas.drawCircle(center, innerR, innerPaint);

    if (label.trim().isNotEmpty) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 90);

      final offset = ui.Offset(
        cx - textPainter.width / 2,
        cy - textPainter.height / 2,
      );
      textPainter.paint(canvas, offset);
    } else {
      final dotPaint = ui.Paint()..color = color;
      canvas.drawCircle(center, 10, dotPaint);
    }

    final picture = recorder.endRecording();
    final img = await picture.toImage(size, size);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) return BitmapDescriptor.defaultMarker;

    return BitmapDescriptor.fromBytes(bytes.buffer.asUint8List());
  }

  Future<void> _zoomIn() async {
    final c = _map;
    if (c == null) return;
    await c.animateCamera(CameraUpdate.zoomIn());
  }

  Future<void> _zoomOut() async {
    final c = _map;
    if (c == null) return;
    await c.animateCamera(CameraUpdate.zoomOut());
  }

  // ✅ Modern glass header (premium)
  Widget _glassHeader({
    required int nearCount,
    required AppLocalizations l10n,
  }) {
    final subtitle = l10n.mapHeaderSubtitle(
      nearCount,
      _radiusKm.toStringAsFixed(0),
    );

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.75),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.black12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.mapTitle,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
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
                  const SizedBox(width: 10),
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: _refresh,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: Row(
                        children: [
                          if (_refreshing)
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          else
                            const Icon(Icons.refresh, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            l10n.refresh,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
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
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final myUid = FirebaseAuth.instance.currentUser!.uid;
    final navPad =
        kBottomNavigationBarHeight + MediaQuery.of(context).padding.bottom;

    // labels localized
    final onlineLabel = l10n.onlineStatus;
    final offlineLabel = l10n.offlineStatus;
    final lastSeenLabel = l10n.lastSeenLabel;
    final locLabel = l10n.locationShort;

    // Geohash-bucketed query: only fetch users in the same geohash cell
    // around the viewer. Cell precision picked to safely contain the
    // current radius (see geohashPrecisionForRadiusKm). Without this we'd
    // return the same arbitrary 100 docids regardless of position.
    final ghPrefix = _myLatLng == null
        ? null
        : encodeGeohash(
            _myLatLng!.latitude,
            _myLatLng!.longitude,
            precision: geohashPrecisionForRadiusKm(_radiusKm),
          );

    return Scaffold(
      body: _myLatLng == null
          ? _LocationGate(
              state: _locState,
              isEl: _isGreek(context),
              onRetry: _ensureMyLocation,
              onOpenSettings: () => Geolocator.openAppSettings(),
              onOpenLocationSettings: () =>
                  Geolocator.openLocationSettings(),
            )
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .where('loc.geohash',
                      isGreaterThanOrEqualTo: ghPrefix)
                  .where('loc.geohash',
                      isLessThan: '$ghPrefix')
                  .limit(500)
                  .snapshots(),
              builder: (context, snap) {
                // Render the map IMMEDIATELY once we have a location —
                // we never gate the whole screen behind the user stream.
                // If the stream is still loading or errored we just show
                // the map with no markers yet, instead of a forever
                // spinner that hides the entire UI.
                if (snap.hasError) {
                  debugPrint('MAP STREAM ERROR: ${snap.error}');
                }
                final allDocs = snap.hasData
                    ? snap.data!.docs
                    : <QueryDocumentSnapshot<Map<String, dynamic>>>[];
                final docs = allDocs.where((d) => d.id != myUid).toList();
                debugPrint('MAP QUERY: ${allDocs.length} total docs, ${docs.length} after self-filter, error=${snap.error}');

                final circles = <Circle>{
                  Circle(
                    circleId: const CircleId('radius'),
                    center: _myLatLng!,
                    radius: _meters(_radiusKm),
                    strokeWidth: 3,
                    fillColor: AppColors.accentGreen.withOpacity(0.14),
                    strokeColor: AppColors.accentGreen.withOpacity(0.6),
                  ),
                };

                return FutureBuilder<_MapBuildResult>(
                  future: _buildMarkersAndNearby(
                    docs,
                    refreshTick: _refreshTick,
                    l10n: l10n,
                    context: context,
                    onlineLabel: onlineLabel,
                    offlineLabel: offlineLabel,
                    lastSeenLabel: lastSeenLabel,
                    locLabel: locLabel,
                  ),
                  builder: (context, resSnap) {
                    // Same principle as the StreamBuilder above: render the
                    // map immediately, treat marker building as background
                    // work. If the FutureBuilder hasn't resolved yet just
                    // show the map with no markers, instead of hiding the
                    // entire screen behind a spinner.
                    final result = resSnap.data ??
                        _MapBuildResult(
                          markers: const <Marker>{},
                          nearby: const <_NearbyUser>[],
                        );
                    final markers = result.markers;
                    final nearby = result.nearby;
                    final nearCount = nearby.length;

                    const bottomSheetMax = 130.0;
                    final bottomSheetH = nearby.isNotEmpty
                        ? bottomSheetMax
                        : 0.0;

                    final zoomBottom = navPad + bottomSheetH + _zoomExtraBottom;

                    return Stack(
                      children: [
                        GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: _myLatLng!,
                            zoom: 13,
                          ),
                          myLocationEnabled: true,
                          myLocationButtonEnabled: true,
                          zoomControlsEnabled: false,
                          circles: circles,
                          markers: markers,
                          onMapCreated: (c) => _map = c,
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 0,
                          child: _glassHeader(nearCount: nearCount, l10n: l10n),
                        ),
                        Positioned(
                          left: 12,
                          right: 12,
                          bottom: navPad + bottomSheetH + 12,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.92),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.black12),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.radar, size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      l10n.distance,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      '${_radiusKm.round()} km',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                                Slider(
                                  value: _radiusKm,
                                  min: _minRadiusKm,
                                  max: _maxRadiusKm,
                                  divisions: (_maxRadiusKm - _minRadiusKm)
                                      .round(),
                                  label: '${_radiusKm.round()} km',
                                  onChanged: (v) async {
                                    final km = v.clamp(
                                      _minRadiusKm,
                                      _maxRadiusKm,
                                    );
                                    setState(() => _radiusKm = km);
                                    await _saveRadius(_radiusKm);
                                    setState(() => _refreshTick++);
                                  },
                                ),
                                Text(
                                  l10n.mapRadiusHint(
                                    _radiusKm.round(),
                                    _maxRadiusKm.round(),
                                  ),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.black.withOpacity(0.65),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          right: _zoomRight,
                          bottom: zoomBottom,
                          child: Column(
                            children: [
                              FloatingActionButton(
                                heroTag: 'zoom_in',
                                mini: true,
                                onPressed: _zoomIn,
                                child: const Icon(Icons.add),
                              ),
                              const SizedBox(height: 10),
                              FloatingActionButton(
                                heroTag: 'zoom_out',
                                mini: true,
                                onPressed: _zoomOut,
                                child: const Icon(Icons.remove),
                              ),
                            ],
                          ),
                        ),
                        if (nearby.isNotEmpty)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: navPad,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(16),
                                ),
                                border: Border.all(color: Colors.black12),
                              ),
                              child: SizedBox(
                                height: bottomSheetMax,
                                child: ListView.separated(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  scrollDirection: Axis.horizontal,
                                  itemCount: nearby.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(width: 10),
                                  itemBuilder: (context, i) {
                                    final n = nearby[i];

                                    return InkWell(
                                      borderRadius: BorderRadius.circular(14),
                                      onTap: () => _openUserProfile(n.uid),
                                      child: Container(
                                        width: 260,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: n.jobPostDoc != null
                                                ? AppColors.statusHiringFg.withOpacity(0.45)
                                                : Colors.black12,
                                            width: n.jobPostDoc != null ? 1.5 : 1.0,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Row(
                                              children: [
                                                Container(
                                                  width: 8,
                                                  height: 8,
                                                  decoration: BoxDecoration(
                                                    color: n.online
                                                        ? Colors.green
                                                        : Colors.grey,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Expanded(
                                                  child: Text(
                                                    n.name,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              n.online
                                                  ? onlineLabel
                                                  : (n.lastSeenText.isNotEmpty
                                                        ? '$lastSeenLabel ${n.lastSeenText}'
                                                        : offlineLabel),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: n.online
                                                    ? Colors.green.shade700
                                                    : Colors.grey.shade600,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            if (n.countryOfOrigin.isNotEmpty) ...[
                                              const SizedBox(height: 3),
                                              Row(
                                                children: [
                                                  Text(
                                                    _countryFlag(n.countryOfOrigin),
                                                    style: const TextStyle(fontSize: 14),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Expanded(
                                                    child: Text(
                                                      '${AppLocalizations.of(context)!.filterCountry}: ${n.countryOfOrigin}',
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        fontSize: 11,
                                                        color: Colors.black54,
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                            if (n.company.isNotEmpty) ...[
                                              const SizedBox(height: 2),
                                              Text(
                                                n.company,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.black45,
                                                ),
                                              ),
                                            ],
                                            if (n.statusLine.isNotEmpty) ...[
                                              const SizedBox(height: 4),
                                              _statusBadge(
                                                n.statusMap,
                                                n.statusLine,
                                              ),
                                            ],
                                            if (n.jobPostDoc != null) ...[
                                              const SizedBox(height: 6),
                                              GestureDetector(
                                                onTap: () {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (_) => JobPostDetailsScreen(
                                                        doc: n.jobPostDoc!,
                                                      ),
                                                    ),
                                                  );
                                                },
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.statusHiringBg,
                                                    borderRadius: BorderRadius.circular(6),
                                                    border: Border.all(
                                                      color: AppColors.statusHiringFg.withOpacity(0.30),
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Icon(
                                                        Icons.work_outline,
                                                        size: 11,
                                                        color: AppColors.statusHiringFg,
                                                      ),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        AppLocalizations.of(context)!.viewPost,
                                                        style: TextStyle(
                                                          fontSize: 10,
                                                          fontWeight: FontWeight.w800,
                                                          color: AppColors.statusHiringFg,
                                                        ),
                                                      ),
                                                    ],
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

  Future<_MapBuildResult> _buildMarkersAndNearby(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs, {
    required int refreshTick,
    required AppLocalizations l10n,
    required BuildContext context,
    required String onlineLabel,
    required String offlineLabel,
    required String lastSeenLabel,
    required String locLabel,
  }) async {
    // ignore: unused_local_variable
    final _ = refreshTick;

    // Φέρνουμε ενεργές αγγελίες για να δείξουμε badge στον χάρτη.
    // Geohash-bucketed: only posts whose loc.geohash starts with the
    // viewer's prefix at a precision sized to the current radius. The
    // pre-existing global fetch returned 500 arbitrary posts at any scale.
    Query<Map<String, dynamic>> jpq = FirebaseFirestore.instance
        .collection('job_posts')
        .where('isActive', isEqualTo: true);

    if (_myLatLng != null) {
      final ghPrefix = encodeGeohash(
        _myLatLng!.latitude,
        _myLatLng!.longitude,
        precision: geohashPrecisionForRadiusKm(_radiusKm),
      );
      jpq = jpq
          .where('loc.geohash', isGreaterThanOrEqualTo: ghPrefix)
          .where('loc.geohash', isLessThan: '$ghPrefix')
          .orderBy('loc.geohash');
    }

    final jobPostsSnap = await jpq.limit(500).get();

    final Map<String, QueryDocumentSnapshot<Map<String, dynamic>>> uidToJobPost = {};
    for (final jp in jobPostsSnap.docs) {
      final createdBy = (jp.data()['createdBy'] ?? '').toString();
      if (createdBy.isNotEmpty && !uidToJobPost.containsKey(createdBy)) {
        uidToJobPost[createdBy] = jp;
      }
    }

    // Live presence lives in its own `presence/{uid}` collection (it gets
    // churned every few seconds — embedding it in users/{uid} fanned out
    // to too many listeners). The map screen used to read u['presence']
    // from the users doc, which was only ever written once at signup, so
    // anyone who registered >24h ago was incorrectly classified as
    // offline+stale and filtered out — making the map look empty for
    // pairs of users who were physically standing next to each other.
    // Batch-fetch live presence and inject it back into each user map.
    final presenceMap = <String, Map<String, dynamic>>{};
    final uids = docs.map((d) => d.id).toList();
    for (var i = 0; i < uids.length; i += 30) {
      final batch = uids.sublist(i, math.min(i + 30, uids.length));
      if (batch.isEmpty) continue;
      final ps = await FirebaseFirestore.instance
          .collection('presence')
          .where(FieldPath.documentId, whereIn: batch)
          .get();
      for (final p in ps.docs) {
        presenceMap[p.id] = p.data();
      }
    }

    final Set<Marker> markers = {};
    final List<_NearbyUser> nearby = [];

    markers.add(
      Marker(
        markerId: const MarkerId('me'),
        position: _myLatLng!,
        infoWindow: InfoWindow(title: l10n.me),
      ),
    );

    for (final d in docs) {
      final u = Map<String, dynamic>.from(d.data());
      // Replace stale signup-time presence with live data from the
      // /presence collection. Missing => treat as offline (empty map).
      u['presence'] = presenceMap[d.id] ?? const <String, dynamic>{};

      final online = _isOnlineNow(u);
      final recent = _isRecentlySeen(u);
      final locFresh = _isLocationFresh(u);

      // Show the user if they are online/recently-seen OR if they have
      // a fresh location update (fallback for users whose /presence doc
      // doesn't exist yet, e.g. they just installed or haven't signed in
      // since the presence collection was introduced).
      if (!online && !recent && !locFresh) continue;

      final location = u['location'];
      if (location == null || location is! Map) continue;

      final lat = location['lat'];
      final lng = location['lng'];
      if (lat == null || lng == null) continue;

      final otherLat = (lat is num) ? lat.toDouble() : double.tryParse('$lat');
      final otherLng = (lng is num) ? lng.toDouble() : double.tryParse('$lng');
      if (otherLat == null || otherLng == null) continue;

      final distMeters = Geolocator.distanceBetween(
        _myLatLng!.latitude,
        _myLatLng!.longitude,
        otherLat,
        otherLng,
      );

      if (distMeters > _meters(_radiusKm)) continue;

      final nickname = _s(u['nickname']).isNotEmpty
          ? _s(u['nickname'])
          : l10n.userGeneric;
      final job = _s(u['job']);

      final countryOfOrigin = _s(u['country']);

      String country = '';
      String company = '';
      final work = u['work'];
      if (work is Map) {
        country = _s(work['country']);
        company = _s(work['company']);
      }

      final gender = _s(u['gender']);

      String language = '';
      final langs = u['languages'];
      if (langs is List && langs.isNotEmpty) {
        language = langs.first.toString();
      }

      final st = _asMap(u['status']);
      final statusLine = _statusLineFrom(st, l10n);

      final presence = _asMap(u['presence']);
      final lastActive = _tsToDate(presence['lastActiveAt']);
      final lastSeenText = lastActive == null
          ? ''
          : _timeAgo(context, lastActive);

      final locMap = _asMap(u['location']);
      final locUpdated = _tsToDate(locMap['updatedAt']);
      final locUpdatedText = locUpdated == null
          ? ''
          : _timeAgo(context, locUpdated);

      final realPos = LatLng(otherLat, otherLng);
      final safePos = _jitter(realPos, meters: 200);

      final icon = await _getMarkerIcon(st, online: online, countryOfOrigin: countryOfOrigin);

      markers.add(
        Marker(
          markerId: MarkerId(d.id),
          position: safePos,
          icon: icon,
          onTap: () => _openUserProfile(d.id),
          infoWindow: InfoWindow(
            title: nickname,
            snippet: [
              if (!online && lastSeenText.isNotEmpty)
                '$lastSeenLabel $lastSeenText',
              if (!online && locUpdatedText.isNotEmpty)
                '$locLabel $locUpdatedText',
              if (statusLine.isNotEmpty) statusLine,
              if (job.isNotEmpty) job,
              if (country.isNotEmpty) country,
              if (gender.isNotEmpty) gender,
              if (language.isNotEmpty) l10n.languageLabel(language),
              '${(distMeters / 1000).toStringAsFixed(1)} km',
            ].where((x) => x.trim().isNotEmpty).join(' • '),
          ),
        ),
      );

      nearby.add(
        _NearbyUser(
          uid: d.id,
          name: nickname,
          job: job,
          country: country,
          countryOfOrigin: countryOfOrigin,
          company: company,
          gender: gender,
          language: language,
          distanceMeters: distMeters,
          statusLine: statusLine,
          statusMap: st,
          online: online,
          lastSeenText: lastSeenText,
          locUpdatedText: locUpdatedText,
          jobPostDoc: uidToJobPost[d.id],
        ),
      );
    }

    nearby.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    return _MapBuildResult(markers: markers, nearby: nearby);
  }
}

// ---------- MODELS ----------
class _NearbyUser {
  final String uid;
  final String name;
  final String job;
  final String country;
  final String countryOfOrigin;
  final String company;
  final String gender;
  final String language;
  final double distanceMeters;
  final String statusLine;
  final Map<String, dynamic> statusMap;

  final bool online;
  final String lastSeenText;
  final String locUpdatedText;

  /// Αγγελία του χρήστη (αν υπάρχει ενεργή)
  final QueryDocumentSnapshot<Map<String, dynamic>>? jobPostDoc;

  _NearbyUser({
    required this.uid,
    required this.name,
    required this.job,
    required this.country,
    required this.countryOfOrigin,
    required this.company,
    required this.gender,
    required this.language,
    required this.distanceMeters,
    required this.statusLine,
    required this.statusMap,
    required this.online,
    required this.lastSeenText,
    required this.locUpdatedText,
    this.jobPostDoc,
  });
}

class _MapBuildResult {
  final Set<Marker> markers;
  final List<_NearbyUser> nearby;

  _MapBuildResult({required this.markers, required this.nearby});
}

enum _LocState {
  loading,
  granted,
  denied,
  permanentlyDenied,
  serviceDisabled,
  error,
}

class _LocationGate extends StatelessWidget {
  const _LocationGate({
    required this.state,
    required this.isEl,
    required this.onRetry,
    required this.onOpenSettings,
    required this.onOpenLocationSettings,
  });

  final _LocState state;
  final bool isEl;
  final Future<void> Function() onRetry;
  final Future<bool> Function() onOpenSettings;
  final Future<bool> Function() onOpenLocationSettings;

  @override
  Widget build(BuildContext context) {
    if (state == _LocState.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final IconData icon;
    final String title;
    final String body;
    final List<Widget> actions = [];

    switch (state) {
      case _LocState.serviceDisabled:
        icon = Icons.location_off;
        title = isEl ? 'Η τοποθεσία είναι απενεργοποιημένη' : 'Location is off';
        body = isEl
            ? 'Ενεργοποίησε το GPS της συσκευής σου για να δεις τον χάρτη.'
            : 'Turn on your device GPS to see the map.';
        actions.add(FilledButton.icon(
          onPressed: () async {
            await onOpenLocationSettings();
            await onRetry();
          },
          icon: const Icon(Icons.settings),
          label: Text(isEl ? 'Ρυθμίσεις τοποθεσίας' : 'Location settings'),
        ));
        break;
      case _LocState.denied:
        icon = Icons.lock_outline;
        title = isEl ? 'Χρειάζεται άδεια τοποθεσίας' : 'Location permission needed';
        body = isEl
            ? 'Ο χάρτης χρειάζεται την τοποθεσία σου για να σου δείξει χρήστες κοντά σου.'
            : 'The map needs your location to show users near you.';
        actions.add(FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.check),
          label: Text(isEl ? 'Δώσε άδεια' : 'Grant permission'),
        ));
        break;
      case _LocState.permanentlyDenied:
        icon = Icons.block;
        title = isEl ? 'Άδεια τοποθεσίας μπλοκαρισμένη' : 'Location blocked';
        body = isEl
            ? 'Έχεις απορρίψει την άδεια τοποθεσίας. Άνοιξε τις Ρυθμίσεις της εφαρμογής για να την επιτρέψεις.'
            : 'You denied location permission. Open app settings to allow it.';
        actions.add(FilledButton.icon(
          onPressed: () async {
            await onOpenSettings();
            await onRetry();
          },
          icon: const Icon(Icons.settings),
          label: Text(isEl ? 'Άνοιγμα Ρυθμίσεων' : 'Open settings'),
        ));
        break;
      case _LocState.error:
        icon = Icons.error_outline;
        title = isEl ? 'Κάτι πήγε στραβά' : 'Something went wrong';
        body = isEl
            ? 'Δεν μπορέσαμε να βρούμε την τοποθεσία σου. Δοκίμασε ξανά.'
            : "We couldn't get your location. Please try again.";
        actions.add(FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: Text(isEl ? 'Δοκίμασε ξανά' : 'Try again'),
        ));
        break;
      case _LocState.loading:
      case _LocState.granted:
        return const SizedBox.shrink();
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Colors.black54),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 20),
            ...actions,
          ],
        ),
      ),
    );
  }
}
