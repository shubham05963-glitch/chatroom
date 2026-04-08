import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'light_mode.dart';
import 'dart_mode.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _themeKey = 'isDarkMode';

  ThemeData _themeData = lightMode;

  ThemeProvider() {
    _loadTheme(); // 👈 Load saved theme on app start
  }

  ThemeData get themeData => _themeData;

  bool get isDarkMode => _themeData == darkMode;

  void toggleTheme() {
    if (_themeData == lightMode) {
      _themeData = darkMode;
      _saveTheme(true);
    } else {
      _themeData = lightMode;
      _saveTheme(false);
    }
    notifyListeners();
  }

  // 💾 Save theme choice
  Future<void> _saveTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, isDark);
  }

  // 📥 Load theme on startup
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool(_themeKey) ?? false;

    _themeData = isDark ? darkMode : lightMode;
    notifyListeners();
  }
}
