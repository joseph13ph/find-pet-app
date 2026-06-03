import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeVariant { teal, ocean, sunset, forest }

class ThemeProvider extends ChangeNotifier {
  static const String _themeKey = 'app_theme_mode';
  static const String _variantKey = 'app_theme_variant';
  late SharedPreferences _prefs;
  ThemeMode _themeMode = ThemeMode.light;
  AppThemeVariant _themeVariant = AppThemeVariant.teal;

  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;
  AppThemeVariant get themeVariant => _themeVariant;

  /// Inicializa el proveedor de tema desde SharedPreferences
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    final String? savedTheme = _prefs.getString(_themeKey);
    if (savedTheme == 'dark') {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.light;
    }

    final String? savedVariant = _prefs.getString(_variantKey);
    _themeVariant = AppThemeVariant.values.firstWhere(
      (AppThemeVariant variant) => variant.name == savedVariant,
      orElse: () => AppThemeVariant.teal,
    );

    notifyListeners();
  }

  /// Alterna entre tema claro y oscuro con un solo click
  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _saveThemePreference();
    notifyListeners();
  }

  void setThemeVariant(AppThemeVariant variant) {
    if (_themeVariant == variant) {
      return;
    }
    _themeVariant = variant;
    _saveThemeVariant();
    notifyListeners();
  }

  /// Guarda la preferencia de tema
  void _saveThemePreference() {
    final String themeValue = _themeMode == ThemeMode.dark ? 'dark' : 'light';
    _prefs.setString(_themeKey, themeValue);
  }

  void _saveThemeVariant() {
    _prefs.setString(_variantKey, _themeVariant.name);
  }
}
