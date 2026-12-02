import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(_initialTheme()) {
    _loadTheme();
  }

  static const String _themeKey = 'theme_mode';

  static ThemeMode _initialTheme() {
    final cached = AppPreferences().getBool(_themeKey);
    if (cached != null) {
      return cached ? ThemeMode.dark : ThemeMode.light;
    }
    return ThemeMode.dark;
  }

  void _loadTheme() async {
    final cached = AppPreferences().getBool(_themeKey);
    if (cached != null) {
      final mode = cached ? ThemeMode.dark : ThemeMode.light;
      if (state != mode) emit(mode);
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool(_themeKey) ?? true;
    final mode = isDark ? ThemeMode.dark : ThemeMode.light;
    if (!isClosed && state != mode) {
      emit(mode);
    }
  }

  void toggleTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, isDark);
    emit(isDark ? ThemeMode.dark : ThemeMode.light);
  }
}
