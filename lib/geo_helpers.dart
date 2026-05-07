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

/// Public encoder so screens (e.g. map_screen) can compute a geohash prefix
/// for range queries against `loc.geohash` fields.
String encodeGeohash(double lat, double lng, {int precision = 9}) =>
    _encodeGeohash(lat, lng, precision: precision);

/// Picks a geohash precision whose bounding box safely contains a circle of
/// `radiusKm`. The bbox is conservatively larger than the circle so a single
/// range query covers it; results must still be filtered by exact distance
/// client-side. Trade-off: a single-cell query misses points just across the
/// cell boundary; for full neighbour coverage you'd need 9 prefix queries.
int geohashPrecisionForRadiusKm(double radiusKm) {
  if (radiusKm <= 1.2) return 6;   // ≈1.2 km cell
  if (radiusKm <= 5.0) return 5;   // ≈4.9 km cell
  if (radiusKm <= 39.0) return 4;  // ≈39 km cell
  return 3;                         // ≈156 km cell, plenty for the 50km cap
}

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