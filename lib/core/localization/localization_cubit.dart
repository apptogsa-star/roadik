import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../app_config/app_bootstrap_service.dart';

class LocalizationCubit extends Cubit<Locale> {
  LocalizationCubit() : super(Locale(AppBootstrapService.instance.preferredLocaleCode)) {
    _loadLocale();
  }

  static const String _localeKey = 'locale_code';

  void _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final String languageCode = prefs.getString(_localeKey) ?? AppBootstrapService.instance.defaultLanguageCode;
    emit(Locale(languageCode));
  }

  void changeLanguage(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, languageCode);
    emit(Locale(languageCode));
  }
}
