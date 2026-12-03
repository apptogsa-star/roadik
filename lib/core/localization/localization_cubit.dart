import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import '../app_config/app_bootstrap_service.dart';

class LocalizationCubit extends Cubit<Locale> {
  LocalizationCubit() : super(Locale(AppBootstrapService.instance.preferredLocaleCode)) {
    _loadLocale();
  }

  static const String _localeKey = 'locale_code';

  void _loadLocale() async {
    final String languageCode = AppPreferences().getString(_localeKey) ?? AppBootstrapService.instance.defaultLanguageCode;
    emit(Locale(languageCode));
  }

  Future<void> changeLanguage(String languageCode) async {
    final normalized = languageCode.trim().toLowerCase();
    if (normalized.isEmpty) return;
    await AppPreferences().setString(_localeKey, normalized);
    AppBootstrapService.instance.clearHomeCacheForLocaleChange();
    unawaited(AppBootstrapService.instance.refreshForLocale());
    emit(Locale(normalized));
  }
}
