import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._prefs) {
    // Эхний хувилбар горимыг dark гэсэн bool утгаар хадгалдаг байсан.
    final saved = _prefs.getString(themeKey);
    _isDark = saved == null
        ? (_prefs.getBool('dark') ?? false)
        : saved == 'dark';
  }

  static const themeKey = 'theme_mode';
  final SharedPreferences _prefs;
  late bool _isDark;

  bool get isDark => _isDark;
  ThemeMode get themeMode => isDark ? ThemeMode.dark : ThemeMode.light;

  void setDarkMode(bool value) {
    if (value == _isDark) return;
    _isDark = value;
    notifyListeners();
    _prefs.setString(themeKey, themeMode.name);
  }
}
