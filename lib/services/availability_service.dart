import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'local/local_auth_service.dart';
import 'local/local_store.dart';

class AvailabilityService {
  static const Duration _window = Duration(hours: 24);

  static Future<void> setAvailable(bool value) async {
    final uid = LocalAuthService.instance.currentUser?.uid;
    if (uid == null) return;

    if (!value) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('available_$uid', false);
      await prefs.remove('available_until_$uid');
      await LocalStore.instance.update('users', uid, {'available': false});
      return;
    }

    // Get location before marking available
    Position? pos;
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (enabled) {
        var perm = await Geolocator.checkPermission();
        if (perm == LocationPermission.denied) {
          perm = await Geolocator.requestPermission();
        }
        if (perm == LocationPermission.whileInUse ||
            perm == LocationPermission.always) {
          pos = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: 8),
            ),
          );
        }
      }
    } catch (_) {
      pos = await Geolocator.getLastKnownPosition();
    }

    final until = DateTime.now().add(_window);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('available_$uid', true);
    await prefs.setInt(
      'available_until_$uid',
      until.millisecondsSinceEpoch,
    );

    final data = <String, dynamic>{
      'available': true,
      'availableUntil': until.toIso8601String(),
    };

    if (pos != null) {
      data['lat'] = pos.latitude;
      data['lng'] = pos.longitude;
    }

    await LocalStore.instance.update('users', uid, data);
  }

  // Returns true if the user is currently available (not expired)
  static bool isActive(Map<String, dynamic>? userData) {
    if (userData == null) return false;
    if (userData['available'] != true) return false;
    final until = userData['availableUntil'];
    if (until is String) {
      final dt = DateTime.tryParse(until);
      if (dt == null) return false;
      return dt.isAfter(DateTime.now());
    }
    return false;
  }
}
