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
    integrations: IntegrationsSettings(
      mapbox: MapboxIntegrationSettings(),
    ),
  );
  List<AppLanguage> languages = const [];
  HomePayload? homePayload;
  bool _remoteRefreshStarted = false;
  bool _deferredRefreshPending = false;

  Future<void> load({bool deferRemoteRefresh = false}) async {
    await _loadCachedValues();

    // Refresh remote bootstrap asynchronously in background so SplashScreen displays immediately.
    // Callers may defer the remote refresh until Splash finishes so JSON parsing & disk writes
    // never interrupt the 60fps launch animation.
    if (deferRemoteRefresh) {
      _deferredRefreshPending = true;
    } else {
      triggerRemoteRefresh(force: true);
    }

    if (AppPreferences().getString('locale_code') == null) {
      final fallbackCode = defaultLanguageCode;
      await AppPreferences().setString('locale_code', fallbackCode);
    }
  }

  /// Triggers a deferred background remote bootstrap refresh once per launch.
  void triggerRemoteRefresh({bool force = false}) {
    if (_remoteRefreshStarted) return;
    if (!force && !_deferredRefreshPending) return;
    _remoteRefreshStarted = true;
    _deferredRefreshPending = false;
    unawaited(_refreshFromApi());
  }

  /// Clears cached home sections immediately when switching app language so stale
  /// locale content is never displayed before fresh data arrives.
  void clearHomeCacheForLocaleChange() {
    homePayload = null;
    unawaited(AppPreferences().remove(_cachedHomeKey));
  }

  /// Refreshes bootstrap settings, languages, and home payload for the active locale.
  Future<void> refreshForLocale() async {
    clearHomeCacheForLocaleChange();
    _remoteRefreshStarted = true;
    _deferredRefreshPending = false;
    await _refreshFromApi();
  }

  Future<void> _loadCachedValues() async {
    final prefs = AppPreferences();
    final cachedSettings = prefs.getString(_cachedSettingsKey);
    final cachedLanguages = prefs.getString(_cachedLanguagesKey);
    final cachedHome = prefs.getString(_cachedHomeKey);

    if (cachedSettings != null && cachedSettings.isNotEmpty) {
      try {
        settings = AppSettings.fromJson(
          jsonDecode(cachedSettings) as Map<String, dynamic>,
        );
      } catch (_) {}
    }

    if (cachedLanguages != null && cachedLanguages.isNotEmpty) {
      try {
        final raw = jsonDecode(cachedLanguages);
        if (raw is List) {
          languages = raw
              .map(
                (item) => AppLanguage.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
              )
              .toList();
        }
      } catch (_) {}
    }

    if (cachedHome != null && cachedHome.isNotEmpty) {
      try {
        homePayload = HomePayload.fromJson(
          jsonDecode(cachedHome) as Map<String, dynamic>,
        );
      } catch (_) {}
    }
  }

  Future<void> _refreshFromApi() async {
    try {
      final dio = Dio(
        BaseOptions(
          baseUrl: AppEndPoints.baseUrl,
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          connectTimeout: const Duration(seconds: 8),
          receiveTimeout: const Duration(seconds: 8),
        ),
      );

      final localeCode = preferredLocaleCode;
      final results = await Future.wait([
        _safeGet(dio, AppEndPoints.languagesEndPoint),
        _safeGet(
          dio,
          AppEndPoints.settingsEndPoint,
          queryParameters: {'locale': localeCode},
        ),
        _safeGet(
          dio,
          AppEndPoints.homeEndPoint,
          queryParameters: {'locale': localeCode},
        ),
      ]);

      final languagesResponse = results[0];
      final settingsResponse = results[1];
      final homeResponse = results[2];
      final prefs = AppPreferences();

      if (languagesResponse is Map<String, dynamic>) {
        final parsedLanguages = parseLanguages(languagesResponse);
        if (parsedLanguages != null) {
          languages = parsedLanguages;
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

  static List<AppLanguage>? parseLanguages(Map<String, dynamic> response) {
    final data = response['data'];
    final rawLanguages = data is List
        ? data
        : data is Map
        ? data['languages']
        : null;
    if (rawLanguages is! List) return null;
    return rawLanguages
        .whereType<Map>()
        .map((item) => AppLanguage.fromJson(Map<String, dynamic>.from(item)))
        .toList(growable: false);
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
    final defaultLanguage = languages
        .where((language) => language.isDefault)
        .cast<AppLanguage?>()
        .firstWhere((language) => language != null, orElse: () => null);
    return defaultLanguage?.code ?? 'ar';
  }
}
