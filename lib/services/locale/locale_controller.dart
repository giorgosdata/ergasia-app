import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleController extends ChangeNotifier {
  static const _kLocaleCode = 'app_locale_code';

  Locale? _locale;
  Locale? get locale => _locale;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_kLocaleCode);

    if (code == null || code.trim().isEmpty) {
      _locale = null; // ✅ system default
    } else {
      _locale = Locale(code);
    }

    notifyListeners();
  }

  Future<void> setLocale(Locale? newLocale) async {
    final prefs = await SharedPreferences.getInstance();

    _locale = newLocale;

    if (newLocale == null) {
      await prefs.remove(_kLocaleCode);
    } else {
      await prefs.setString(_kLocaleCode, newLocale.languageCode);
    }

    notifyListeners();
  }
}