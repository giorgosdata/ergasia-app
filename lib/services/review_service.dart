import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReviewService {
  static final _inAppReview = InAppReview.instance;
  static const _prefKey = 'review_prompted';
  static const _acceptedCountKey = 'accepted_applications_count';

  /// Call this every time an application is accepted.
  /// After 1 acceptance, show the review prompt (once only).
  static Future<void> onApplicationAccepted() async {
    final prefs = await SharedPreferences.getInstance();

    // Don't show twice
    if (prefs.getBool(_prefKey) == true) return;

    // Increment counter
    final count = (prefs.getInt(_acceptedCountKey) ?? 0) + 1;
    await prefs.setInt(_acceptedCountKey, count);

    // Show after first acceptance
    if (count >= 1) {
      await prefs.setBool(_prefKey, true);
      try {
        final available = await _inAppReview.isAvailable();
        if (available) {
          await _inAppReview.requestReview();
        } else {
          await _inAppReview.openStoreListing(appStoreId: 'com.ergasia.ergasiagr');
        }
      } catch (_) {}
    }
  }
}
