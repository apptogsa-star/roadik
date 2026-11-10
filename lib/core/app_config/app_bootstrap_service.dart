import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/app_config/models/app_language.dart';
import 'package:roadik/core/app_config/models/app_settings.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/constants/end_points.dart';

class AppBootstrapService {
  AppBootstrapService._();

  static final AppBootstrapService instance = AppBootstrapService._();

  static const String _cachedSettingsKey = 'cached_app_settings';
  static const String _cachedLanguagesKey = 'cached_app_languages';
  static const String _cachedHomeKey = 'cached_home_payload';

  AppSettings settings = const AppSettings(
    appName: 'Roadik',
    allowGuest: true,
    featureFlags: {},
    raw: {},
  );
  List<AppLanguage> languages = const [];
  HomePayload? homePayload;

  Future<void> load() async {
    await _loadCachedValues();

    if (_hasCachedBootstrap) {
      unawaited(_refreshFromApi());
    } else {
      await _refreshFromApi();
    }

    if (AppPreferences().getString('locale_code') == null) {
      final fallbackCode = defaultLanguageCode;
      await AppPreferences().setString('locale_code', fallbackCode);
    }
  }

  Future<void> _loadCachedValues() async {
    final prefs = AppPreferences();
    final cachedSettings = prefs.getString(_cachedSettingsKey);
    final cachedLanguages = prefs.getString(_cachedLanguagesKey);
    final cachedHome = prefs.getString(_cachedHomeKey);

    if (cachedSettings != null && cachedSettings.isNotEmpty) {
      try {
        settings = AppSettings.fromJson(jsonDecode(cachedSettings) as Map<String, dynamic>);
      } catch (_) {}
    }

    if (cachedLanguages != null && cachedLanguages.isNotEmpty) {
      try {
        final raw = jsonDecode(cachedLanguages);
        if (raw is List) {
          languages = raw
              .map((item) => AppLanguage.fromJson(Map<String, dynamic>.from(item as Map)))
              .toList();
        }
      } catch (_) {}
    }

    if (cachedHome != null && cachedHome.isNotEmpty) {
      try {
        homePayload = HomePayload.fromJson(jsonDecode(cachedHome) as Map<String, dynamic>);
      } catch (_) {}
    }
  }

  bool get _hasCachedBootstrap =>
      settings.raw.isNotEmpty || languages.isNotEmpty || homePayload != null;

  Future<void> _refreshFromApi() async {
    try {
      final dio = Dio(
        BaseOptions(
          baseUrl: AppEndPoints.baseUrl,
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      final localeCode = preferredLocaleCode;
      final results = await Future.wait([
        _safeGet(dio, AppEndPoints.languagesEndPoint),
        _safeGet(dio, AppEndPoints.settingsEndPoint, queryParameters: {'locale': localeCode}),
        _safeGet(dio, AppEndPoints.homeEndPoint, queryParameters: {'locale': localeCode}),
      ]);

      final languagesResponse = results[0];
      final settingsResponse = results[1];
      final homeResponse = results[2];
      final prefs = AppPreferences();

      if (languagesResponse is Map<String, dynamic>) {
        final data = languagesResponse['data'];
        final rawLanguages = data is Map<String, dynamic> ? data['languages'] : null;
        if (rawLanguages is List) {
          languages = rawLanguages
              .map((item) => AppLanguage.fromJson(Map<String, dynamic>.from(item as Map)))
              .toList();
          await prefs.setString(
            _cachedLanguagesKey,
            jsonEncode(languages.map((language) => language.toJson()).toList()),
          );
        }
      }

      if (settingsResponse is Map<String, dynamic>) {
        settings = AppSettings.fromJson(settingsResponse);
        await prefs.setString(_cachedSettingsKey, jsonEncode(settingsResponse));
      }

      if (homeResponse is Map<String, dynamic>) {
        homePayload = HomePayload.fromJson(homeResponse);
        await prefs.setString(_cachedHomeKey, jsonEncode(homeResponse));
      }
    } catch (_) {
      // Keep cached values if refresh fails.
    }
  }

  Future<dynamic> _safeGet(
    Dio dio,
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await dio.get(path, queryParameters: queryParameters);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  String get preferredLocaleCode {
    final saved = AppPreferences().getString('locale_code');
    if (saved != null && saved.isNotEmpty) {
      return saved;
    }
    return defaultLanguageCode;
  }

  String get defaultLanguageCode {
    final defaultLanguage = languages.where((language) => language.isDefault).cast<AppLanguage?>().firstWhere(
          (language) => language != null,
          orElse: () => null,
        );
    return defaultLanguage?.code ?? 'ar';
  }
}
