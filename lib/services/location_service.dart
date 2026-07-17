import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ergasiagr/services/local/local_auth_service.dart';
import 'package:ergasiagr/services/local/local_store.dart';

class LocationService {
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
    int minSecondsBetweenUpdates = 90,
    LocationAccuracy accuracy = LocationAccuracy.medium,
  }) async {
    final uid = LocalAuthService.instance.currentUser?.uid;
    if (uid == null) return;

    final ok = await _ensurePermission();
    if (!ok) return;

    // Throttle so we don't spam writes
    final prefs = await SharedPreferences.getInstance();
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final lastMs = prefs.getInt(_lastUpdatePrefsKey) ?? 0;

    if (nowMs - lastMs < minSecondsBetweenUpdates * 1000) {
      return;
    }

    // Prefer last known first (fast), fallback to current position
    Position? pos = await Geolocator.getLastKnownPosition();
    pos ??= await Geolocator.getCurrentPosition(desiredAccuracy: accuracy);

    final lat = pos.latitude;
    final lng = pos.longitude;

    final geohash = _encodeGeohash(lat, lng, precision: 9);

    // Read once to avoid overwriting prefs every time
    final userSnap = await LocalStore.instance.get('users', uid);
    final data = userSnap.data() ?? <String, dynamic>{};

    final hasPrefs = (data['prefs'] is Map);
    final now = DateTime.now().toIso8601String();

    final payload = <String, dynamic>{
      'loc': {
        'lat': lat,
        'lng': lng,
        'geohash': geohash,
        'updatedAt': now,
      },
      'location': {
        'lat': lat,
        'lng': lng,
        'updatedAt': now,
      },
    };

    // Set default prefs only if missing
    if (!hasPrefs) {
      payload['prefs'] = {
        'jobPush': true,
        'jobRadiusKm': 8,
      };
    }

    await LocalStore.instance.set('users', uid, payload, merge: true);

    await prefs.setInt(_lastUpdatePrefsKey, nowMs);
  }

  // ============================================================
  // ✅ Direct write — for callers that already have a fresh fix
  // ============================================================
  Future<void> writePosition(double lat, double lng) async {
    final uid = LocalAuthService.instance.currentUser?.uid;
    if (uid == null) return;

    final geohash = _encodeGeohash(lat, lng, precision: 9);
    final now = DateTime.now().toIso8601String();

    await LocalStore.instance.set('users', uid, {
      'loc': {
        'lat': lat,
        'lng': lng,
        'geohash': geohash,
        'updatedAt': now,
      },
      'location': {
        'lat': lat,
        'lng': lng,
        'updatedAt': now,
      },
    }, merge: true);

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
