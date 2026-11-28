import 'dart:ui';

class IntegrationsSettings {
  final MapboxIntegrationSettings mapbox;
  final GoogleSignInIntegrationSettings googleSignIn;

  const IntegrationsSettings({
    this.mapbox = const MapboxIntegrationSettings(),
    this.googleSignIn = const GoogleSignInIntegrationSettings(),
  });

  factory IntegrationsSettings.fromJson(Map<String, dynamic> json) {
    final mapbox = json['mapbox'] is Map<String, dynamic>
        ? json['mapbox'] as Map<String, dynamic>
        : <String, dynamic>{};
    final googleSignIn = json['google_sign_in'] is Map<String, dynamic>
        ? json['google_sign_in'] as Map<String, dynamic>
        : <String, dynamic>{};

    return IntegrationsSettings(
      mapbox: MapboxIntegrationSettings.fromJson(mapbox),
      googleSignIn: GoogleSignInIntegrationSettings.fromJson(googleSignIn),
    );
  }

  Map<String, dynamic> toJson() {
    return {'mapbox': mapbox.toJson(), 'google_sign_in': googleSignIn.toJson()};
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

  static const String fallbackClientId =
      '762770213336-m346r90rjfvoq1m0gje824isca3ea5gm.apps.googleusercontent.com';

  const GoogleSignInIntegrationSettings({
    this.enabled = true,
    this.clientId = fallbackClientId,
  });

  factory GoogleSignInIntegrationSettings.fromJson(Map<String, dynamic> json) {
    final rawClient = json['client_id']?.toString() ?? '';
    final token = rawClient.trim().isNotEmpty
        ? rawClient.trim()
        : fallbackClientId;
    return GoogleSignInIntegrationSettings(
      enabled: json['enabled'] != false,
      clientId: token,
    );
  }

  bool get isConfigured => enabled && clientId.trim().isNotEmpty;

  Map<String, dynamic> toJson() {
    return {'enabled': enabled, 'client_id': clientId};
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
