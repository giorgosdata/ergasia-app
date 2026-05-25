import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const _lastUpdatePrefsKey = 'lastLocUpdateMs';

  // ============================================================
  // ✅ Permission check
  // ============================================================
  Future<bool> _ensurePermission() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) return false;

    var perm = await Geolocator.checkPermission();

    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }

    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  // ============================================================
  // ✅ Main updater (throttled + safe prefs)
  // ============================================================
  Future<void> updateMyLocation({
    int minSecondsBetweenUpdates = 90, // ✅ throttle
    LocationAccuracy accuracy = LocationAccuracy.medium, // ✅ safer default
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final ok = await _ensurePermission();
    if (!ok) return;

    // ✅ Throttle so we don't spam writes
    final prefs = await SharedPreferences.getInstance();
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final lastMs = prefs.getInt(_lastUpdatePrefsKey) ?? 0;

    if (nowMs - lastMs < minSecondsBetweenUpdates * 1000) {
      return;
    }

    // ✅ Prefer last known first (fast), fallback to current position
    Position? pos = await Geolocator.getLastKnownPosition();
    pos ??= await Geolocator.getCurrentPosition(desiredAccuracy: accuracy);

    final lat = pos.latitude;
    final lng = pos.longitude;

    final geohash = _encodeGeohash(lat, lng, precision: 9);

    // ✅ Read once to avoid overwriting prefs every time
    final userRef = _db.collection('users').doc(uid);
    final userSnap = await userRef.get();
    final data = userSnap.data() ?? <String, dynamic>{};

    final hasPrefs = (data['prefs'] is Map);

    final payload = <String, dynamic>{
      'loc': {
        'lat': lat,
        'lng': lng,
        'geohash': geohash,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      'location': {
        'lat': lat,
        'lng': lng,
        'updatedAt': FieldValue.serverTimestamp(),
      },
    };

    // ✅ Set default prefs only if missing
    if (!hasPrefs) {
      payload['prefs'] = {
        'jobPush': true,
        'jobRadiusKm': 8,
      };
    }

    await userRef.set(payload, SetOptions(merge: true));

    await prefs.setInt(_lastUpdatePrefsKey, nowMs);
  }

  // ============================================================
  // ✅ Direct write — for callers that already have a fresh fix
  // (e.g. the map screen, which obtains the position itself for
  // rendering). Without this the user's loc.geohash is only ever
  // written once at AppScaffold init; if permission is granted
  // later, the user never becomes queryable by other users' maps.
  // No throttle, no permission re-check — caller is responsible.
  // ============================================================
  Future<void> writePosition(double lat, double lng) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final geohash = _encodeGeohash(lat, lng, precision: 9);

    await _db.collection('users').doc(uid).set({
      'loc': {
        'lat': lat,
        'lng': lng,
        'geohash': geohash,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      'location': {
        'lat': lat,
        'lng': lng,
        'updatedAt': FieldValue.serverTimestamp(),
      },
    }, SetOptions(merge: true));

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastUpdatePrefsKey,
        DateTime.now().millisecondsSinceEpoch);
  }

  // ============================================================
  // ✅ Pure Dart Geohash encoder
  // ============================================================
  static const String _base32 = '0123456789bcdefghjkmnpqrstuvwxyz';

  String _encodeGeohash(double lat, double lng, {int precision = 9}) {
    double latMin = -90.0, latMax = 90.0;
    double lngMin = -180.0, lngMax = 180.0;

    String hash = '';
    int bits = 0;
    int ch = 0;
    bool even = true;

    while (hash.length < precision) {
      if (even) {
        final mid = (lngMin + lngMax) / 2;
        if (lng >= mid) {
          ch = (ch << 1) | 1;
          lngMin = mid;
        } else {
          ch = (ch << 1);
          lngMax = mid;
        }
      } else {
        final mid = (latMin + latMax) / 2;
        if (lat >= mid) {
          ch = (ch << 1) | 1;
          latMin = mid;
        } else {
          ch = (ch << 1);
          latMax = mid;
        }
      }

      even = !even;
      bits++;

      if (bits == 5) {
        hash += _base32[ch];
        bits = 0;
        ch = 0;
      }
    }

    return hash;
  }
}