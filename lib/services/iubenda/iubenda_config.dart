/// Iubenda integration config.
///
/// TODO(setup): Replace the placeholder IDs below with the real ones from
/// https://www.iubenda.com after creating the Privacy Policy and the Terms
/// & Conditions documents for the app.
///
/// Where to find each value (Iubenda dashboard):
/// - [privacyPolicyId]:  Privacy Policy → Embed → "Direct link" — the numeric
///                       ID at the end of `https://www.iubenda.com/privacy-policy/{ID}`
/// - [termsId]:          Terms & Conditions → same place, same numeric ID
/// - [siteId]:           Account settings → Site ID (used by the Consent
///                       Database REST API; safe to leave blank if you stay
///                       on the Firestore-only consent storage path)
class IubendaConfig {
  IubendaConfig._();

  // -------- placeholders, replace before release --------
  static const String privacyPolicyId = 'YOUR_PRIVACY_POLICY_ID';
  static const String termsId = 'YOUR_TERMS_ID';
  static const String siteId = 'YOUR_SITE_ID';

  // Bumped manually whenever a new version of the policy is published on
  // Iubenda. Persisted with each consent record so we can re-prompt users
  // whose stored version is older than the current one.
  static const String privacyPolicyVersion = '1.0.0';
  static const String termsVersion = '1.0.0';

  static bool get isConfigured =>
      !privacyPolicyId.startsWith('YOUR_') && !termsId.startsWith('YOUR_');

  /// URL of the hosted Privacy Policy. The `no-markup` variant is a clean
  /// HTML page meant for embedding inside a WebView (no Iubenda banner UI,
  /// no ads, just the legal text).
  static String privacyPolicyUrl({String? localeCode}) {
    final lang = _normalizeLocale(localeCode);
    return 'https://www.iubenda.com/privacy-policy/$privacyPolicyId/'
        'full-legal?lang=$lang';
  }

  static String termsUrl({String? localeCode}) {
    final lang = _normalizeLocale(localeCode);
    return 'https://www.iubenda.com/terms-and-conditions/$termsId?lang=$lang';
  }

  /// Iubenda hosts a fixed list of locales. Map our app locales to the
  /// closest one Iubenda supports — fall back to English for the rest so
  /// the page never 404s.
  static String _normalizeLocale(String? code) {
    switch (code) {
      case 'el':
      case 'en':
      case 'de':
      case 'es':
      case 'fr':
      case 'it':
      case 'pt':
      case 'ro':
      case 'ru':
      case 'tr':
      case 'ar':
        return code!;
      default:
        return 'en';
    }
  }
}
