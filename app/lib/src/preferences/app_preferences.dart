import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App-level preferences for theme mode and locale.
///
/// Persisted to SharedPreferences. Injected via Provider so
/// feature_settings can read/write without importing app/.
class AppPreferences extends ChangeNotifier {
  AppPreferences({required SharedPreferences prefs}) : _prefs = prefs {
    _themeMode = ThemeMode.values[_prefs.getInt(_keyThemeMode) ?? 0];
    _locale = Locale(_prefs.getString(_keyLocale) ?? 'es');
  }

  static const _keyThemeMode = 'app_theme_mode';
  static const _keyLocale = 'app_locale';

  final SharedPreferences _prefs;

  late ThemeMode _themeMode;
  late Locale _locale;

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs.setInt(_keyThemeMode, mode.index);
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    await _prefs.setString(_keyLocale, locale.languageCode);
    notifyListeners();
  }
}
