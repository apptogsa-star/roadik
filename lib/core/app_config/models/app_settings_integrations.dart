import 'dart:ui';

import 'package:flutter/foundation.dart' show TargetPlatform;

class IntegrationsSettings {
  final MapboxIntegrationSettings mapbox;
  final GoogleSignInIntegrationSettings googleSignIn;
  final AppleSignInIntegrationSettings appleSignIn;

  const IntegrationsSettings({
    this.mapbox = const MapboxIntegrationSettings(),
    this.googleSignIn = const GoogleSignInIntegrationSettings(),
    this.appleSignIn = const AppleSignInIntegrationSettings(),
  });

  factory IntegrationsSettings.fromJson(Map<String, dynamic> json) {
    final mapbox = json['mapbox'] is Map
        ? Map<String, dynamic>.from(json['mapbox'] as Map)
        : <String, dynamic>{};
    final googleSignIn = json['google_sign_in'] is Map
        ? Map<String, dynamic>.from(json['google_sign_in'] as Map)
        : <String, dynamic>{};
    final appleSignIn = json['apple_sign_in'] is Map
        ? Map<String, dynamic>.from(json['apple_sign_in'] as Map)
        : <String, dynamic>{};

    return IntegrationsSettings(
      mapbox: MapboxIntegrationSettings.fromJson(mapbox),
      googleSignIn: GoogleSignInIntegrationSettings.fromJson(googleSignIn),
      appleSignIn: AppleSignInIntegrationSettings.fromJson(appleSignIn),
    );
  }

  /// Merges non-missing sections from [overrideRaw] on top of this instance.
  IntegrationsSettings mergeFromJson(Map<String, dynamic> overrideRaw) {
    final merged = toJson();
    for (final key in const ['mapbox', 'google_sign_in', 'apple_sign_in']) {
      final rawSection = overrideRaw[key];
      if (rawSection is Map) {
        final current = merged[key] is Map
            ? Map<String, dynamic>.from(merged[key] as Map)
            : <String, dynamic>{};
        current.addAll(Map<String, dynamic>.from(rawSection));
        merged[key] = current;
      }
    }
    return IntegrationsSettings.fromJson(merged);
  }

  Map<String, dynamic> toJson() {
    return {
      'mapbox': mapbox.toJson(),
      'google_sign_in': googleSignIn.toJson(),
      'apple_sign_in': appleSignIn.toJson(),
    };
  }
}

class MapboxIntegrationSettings {
  final bool enabled;
  final String publicToken;
  final AppCoordinates? defaultCenter;

  static const String fallbackPublicToken =
      'pk.eyJ1Ijoic2FpY29weXMiLCJhIjoiY21xazlyb2JpMHA0ZDJzc2J0dDVtM3hmMSJ9.uAmibjqapmiAhbv_-u2JKg';

  const MapboxIntegrationSettings({
    this.enabled = true,
    this.publicToken = fallbackPublicToken,
    this.defaultCenter,
  });

  factory MapboxIntegrationSettings.fromJson(Map<String, dynamic> json) {
    final defaultCenter = json['default_center'] is Map<String, dynamic>
        ? json['default_center'] as Map<String, dynamic>
        : <String, dynamic>{};

    final rawToken = json['public_token']?.toString() ?? '';
    final token = rawToken.trim().isNotEmpty
        ? rawToken.trim()
        : fallbackPublicToken;

    return MapboxIntegrationSettings(
      enabled: json['enabled'] != false,
      publicToken: token,
      defaultCenter: defaultCenter.isEmpty
          ? null
          : AppCoordinates.fromJson(defaultCenter),
    );
  }

  bool get isConfigured => enabled && publicToken.trim().isNotEmpty;

  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'public_token': publicToken,
      'default_center': defaultCenter?.toJson(),
    };
  }
}

class GoogleSignInIntegrationSettings {
  final bool enabled;
  final String clientId;
  final String iosClientId;

  static const String fallbackClientId =
      '762770213336-m346r90rjfvoq1m0gje824isca3ea5gm.apps.googleusercontent.com';

  /// iOS OAuth 2.0 Client ID from Google Cloud project `762770213336`
  /// (paired with `GIDClientID` and `CFBundleURLTypes` in `ios/Runner/Info.plist`).
  static const String fallbackIosClientId =
      '762770213336-lgj2floh168it3aeaq5fpfa5k6e7eghg.apps.googleusercontent.com';

  const GoogleSignInIntegrationSettings({
    this.enabled = true,
    this.clientId = fallbackClientId,
    this.iosClientId = fallbackIosClientId,
  });

  factory GoogleSignInIntegrationSettings.fromJson(Map<String, dynamic> json) {
    final rawClient = json['client_id']?.toString() ?? '';
    final token = rawClient.trim().isNotEmpty
        ? rawClient.trim()
        : fallbackClientId;
    final rawIosClient = json['ios_client_id']?.toString() ?? '';
    final iosToken = rawIosClient.trim().isNotEmpty
        ? rawIosClient.trim()
        : fallbackIosClientId;
    return GoogleSignInIntegrationSettings(
      enabled: json['enabled'] != false,
      clientId: token,
      iosClientId: iosToken,
    );
  }

  bool get isConfigured => enabled && clientId.trim().isNotEmpty;

  bool get isIosConfigured =>
      isConfigured && iosClientId.trim().isNotEmpty;

  bool isAvailableForPlatform({
    required bool isWeb,
    required TargetPlatform platform,
  }) {
    if (isWeb) return false;
    if (platform == TargetPlatform.iOS) return isIosConfigured;
    return isConfigured;
  }

  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'client_id': clientId,
      if (iosClientId.isNotEmpty) 'ios_client_id': iosClientId,
    };
  }
}

class AppleSignInIntegrationSettings {
  final bool enabled;
  final bool androidEnabled;
  final String clientId;
  final String redirectUri;

  static const String iosBundleId = 'com.goroadik.app';
  static const String fallbackServicesId = 'com.goroadik.web';
  static const String fallbackRedirectUri =
      'https://www.goroadik.com/auth/apple/callback';

  const AppleSignInIntegrationSettings({
    this.enabled = true,
    this.androidEnabled = true,
    this.clientId = '',
    this.redirectUri = '',
  });

  factory AppleSignInIntegrationSettings.fromJson(Map<String, dynamic> json) {
    final rawClient =
        json['services_id']?.toString() ??
        json['service_id']?.toString() ??
        json['client_id']?.toString() ??
        '';
    final rawRedirect =
        json['redirect_uri']?.toString() ??
        json['callback_url']?.toString() ??
        json['return_url']?.toString() ??
        '';
    final trimmedClient = rawClient.trim();
    final trimmedRedirect = rawRedirect.trim();
    final isWebServicesId =
        trimmedClient.isNotEmpty && trimmedClient != iosBundleId;
    return AppleSignInIntegrationSettings(
      enabled: json['enabled'] != false,
      androidEnabled: json['android_enabled'] != false,
      clientId: trimmedClient,
      redirectUri: trimmedRedirect.isNotEmpty || !isWebServicesId
          ? trimmedRedirect
          : fallbackRedirectUri,
    );
  }

  bool get isAndroidConfigured =>
      enabled &&
      androidEnabled &&
      clientId.trim().isNotEmpty &&
      clientId.trim() != iosBundleId &&
      redirectUri.trim().isNotEmpty;

  bool isAvailableForPlatform({
    required bool isWeb,
    required TargetPlatform platform,
  }) {
    if (isWeb || !enabled) return false;
    if (platform == TargetPlatform.iOS) return true;
    if (platform == TargetPlatform.android) return isAndroidConfigured;
    return false;
  }

  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'android_enabled': androidEnabled,
      if (clientId.isNotEmpty) 'client_id': clientId,
      if (redirectUri.isNotEmpty) 'redirect_uri': redirectUri,
    };
  }
}

class AppCoordinates {
  final double latitude;
  final double longitude;

  const AppCoordinates({required this.latitude, required this.longitude});

  factory AppCoordinates.fromJson(Map<String, dynamic> json) {
    return AppCoordinates(
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
    );
  }

  Map<String, dynamic> toJson() {
    return {'latitude': latitude, 'longitude': longitude};
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class AppThemeConfig {
  final String? primaryColorHex;
  final String? secondaryColorHex;
  final String? backgroundColorHex;
  final String? surfaceColorHex;
  final String? appBarColorHex;
  final String? textColorHex;

  const AppThemeConfig({
    this.primaryColorHex,
    this.secondaryColorHex,
    this.backgroundColorHex,
    this.surfaceColorHex,
    this.appBarColorHex,
    this.textColorHex,
  });

  factory AppThemeConfig.fromSources(List<dynamic> sources) {
    final maps = sources
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    String? read(List<String> keys) {
      for (final source in maps) {
        for (final key in keys) {
          final value = source[key];
          if (value != null && value.toString().trim().isNotEmpty) {
            return value.toString();
          }
        }
      }
      return null;
    }

    return AppThemeConfig(
      primaryColorHex: read(['primary_color', 'primary', 'accent']),
      secondaryColorHex: read(['secondary_color', 'secondary']),
      backgroundColorHex: read([
        'background_color',
        'background',
        'scaffold_background_color',
        'surface',
      ]),
      surfaceColorHex: read(['surface_color', 'surface', 'card_color']),
      appBarColorHex: read([
        'app_bar_color',
        'appbar_color',
        'app_bar',
        'toolbar_color',
      ]),
      textColorHex: read([
        'text_color',
        'on_background',
        'foreground_color',
        'text',
      ]),
    );
  }

  bool get isEmpty =>
      primaryColorHex == null &&
      secondaryColorHex == null &&
      backgroundColorHex == null &&
      surfaceColorHex == null &&
      appBarColorHex == null &&
      textColorHex == null;

  Color? get primaryColor => _parseHex(primaryColorHex);
  Color? get secondaryColor => _parseHex(secondaryColorHex);
  Color? get backgroundColor => _parseHex(backgroundColorHex);
  Color? get surfaceColor => _parseHex(surfaceColorHex);
  Color? get appBarColor => _parseHex(appBarColorHex);
  Color? get textColor => _parseHex(textColorHex);

  Map<String, dynamic> toJson() {
    return {
      'primary_color': primaryColorHex,
      'secondary_color': secondaryColorHex,
      'background_color': backgroundColorHex,
      'surface_color': surfaceColorHex,
      'app_bar_color': appBarColorHex,
      'text_color': textColorHex,
    };
  }
}

Color? _parseHex(String? hex) {
  if (hex == null || hex.isEmpty) return null;
  final normalized = hex.replaceAll('#', '').trim();
  if (normalized.length != 6 && normalized.length != 8) return null;
  final value = normalized.length == 6 ? 'FF$normalized' : normalized;
  return Color(int.parse(value, radix: 16));
}
