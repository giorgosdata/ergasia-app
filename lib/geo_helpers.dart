import 'package:cloud_firestore/cloud_firestore.dart';

Map<String, dynamic> buildLoc({
  required double lat,
  required double lng,
  bool includeUpdatedAt = true,
  int precision = 9,
}) {
  final gh = _encodeGeohash(lat, lng, precision: precision);

  return {
    'lat': lat,
    'lng': lng,
    'geohash': gh,
    if (includeUpdatedAt) 'updatedAt': FieldValue.serverTimestamp(),
  };
}

// ------------------------------------------------------------
// ✅ Pure Dart Geohash encoder (Base32)
// ------------------------------------------------------------
const _base32 = '0123456789bcdefghjkmnpqrstuvwxyz';

String _encodeGeohash(double lat, double lng, {int precision = 9}) {
  var latMin = -90.0, latMax = 90.0;
  var lngMin = -180.0, lngMax = 180.0;

  var hash = '';
  var bits = 0;
  var ch = 0;
  var even = true;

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