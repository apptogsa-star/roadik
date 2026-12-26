import 'dart:ui';
import 'app_settings_integrations.dart';

export 'app_settings_integrations.dart';

class AppSettings {
  final String appName;
  final String? storeName;
  final String? logoUrl;
  final String? faviconUrl;
  final String? primaryColorHex;
  final String? secondaryColorHex;
  final String? backgroundColorHex;
  final String? surfaceColorHex;
  final String? appBarColorHex;
  final AppThemeConfig? lightTheme;
  final AppThemeConfig? darkTheme;
  final String? currencyCode;
  final String? currencySymbol;
  final bool allowGuest;
  final Map<String, bool> featureFlags;
  final Map<String, dynamic> raw;
  final String? supportEmail;
  final String? phone;
  final String? address;
  final String? mapIframeSrc;
  final bool allowsAccountLogin;
  final IntegrationsSettings integrations;

  const AppSettings({
    required this.appName,
    this.storeName,
    this.logoUrl,
    this.faviconUrl,
    this.primaryColorHex,
    this.secondaryColorHex,
    this.backgroundColorHex,
    this.surfaceColorHex,
    this.appBarColorHex,
    this.lightTheme,
    this.darkTheme,
    this.currencyCode,
    this.currencySymbol,
    required this.allowGuest,
    required this.featureFlags,
    required this.raw,
    this.supportEmail,
    this.phone,
    this.address,
    this.mapIframeSrc,
    this.allowsAccountLogin = true,
    this.integrations = const IntegrationsSettings(),
  });

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final store = data['store'] is Map<String, dynamic>
        ? data['store'] as Map<String, dynamic>
        : <String, dynamic>{};
    final theme = data['theme'] is Map<String, dynamic>
        ? data['theme'] as Map<String, dynamic>
        : <String, dynamic>{};
    final branding = data['branding'] is Map<String, dynamic>
        ? data['branding'] as Map<String, dynamic>
        : <String, dynamic>{};
    final brandingColors = branding['colors'] is Map<String, dynamic>
        ? branding['colors'] as Map<String, dynamic>
        : <String, dynamic>{};
    final contact = data['contact'] is Map<String, dynamic>
        ? data['contact'] as Map<String, dynamic>
        : <String, dynamic>{};
    final commerce = data['commerce'] is Map<String, dynamic>
        ? data['commerce'] as Map<String, dynamic>
        : <String, dynamic>{};
    final defaultCurrency = data['default_currency'] is Map<String, dynamic>
        ? data['default_currency'] as Map<String, dynamic>
        : <String, dynamic>{};
    final integrations = data['integrations'] is Map<String, dynamic>
        ? data['integrations'] as Map<String, dynamic>
        : <String, dynamic>{};

    final featureFlags = _extractFeatureFlags(data);
    final lightTheme = AppThemeConfig.fromSources([
      data['light_theme'],
      theme['light'],
      theme['light_mode'],
      brandingColors['light'],
      theme,
      data,
    ]);
    final darkTheme = AppThemeConfig.fromSources([
      data['dark_theme'],
      theme['dark'],
      theme['dark_mode'],
      brandingColors['dark'],
      theme,
      data,
    ]);

    return AppSettings(
      appName: _firstNonEmpty([
        data['app_name'],
        branding['app_name'],
        store['name'],
        data['name'],
      ], fallback: 'Roadik'),
      storeName: store['name']?.toString() ?? data['store_name']?.toString(),
      logoUrl:
          data['logo']?.toString() ??
          data['logo_url']?.toString() ??
          branding['logo']?.toString() ??
          branding['logo_url']?.toString() ??
          store['logo']?.toString(),
      faviconUrl:
          data['favicon']?.toString() ??
          data['favicon_url']?.toString() ??
          branding['favicon']?.toString() ??
          branding['favicon_url']?.toString(),
      primaryColorHex: lightTheme.primaryColorHex,
      secondaryColorHex: lightTheme.secondaryColorHex,
      backgroundColorHex: lightTheme.backgroundColorHex,
      surfaceColorHex: lightTheme.surfaceColorHex,
      appBarColorHex: lightTheme.appBarColorHex,
      lightTheme: lightTheme.isEmpty ? null : lightTheme,
      darkTheme: darkTheme.isEmpty ? null : darkTheme,
      currencyCode:
          data['currency']?.toString() ??
          data['currency_code']?.toString() ??
          store['currency']?.toString() ??
          defaultCurrency['code']?.toString(),
      currencySymbol:
          data['currency_symbol']?.toString() ??
          store['currency_symbol']?.toString() ??
          defaultCurrency['symbol']?.toString(),
      allowGuest:
          data['allow_guest'] == true ||
          data['guest_checkout'] == true ||
          data['allow_guest_users'] == true ||
          store['allow_guest_users'] == true ||
          store['guest_checkout'] == true ||
          commerce['allows_guest_checkout'] == true,
      featureFlags: featureFlags,
      raw: data,
      supportEmail:
          contact['support_email']?.toString() ?? contact['email']?.toString(),
      phone: contact['phone']?.toString(),
      address: contact['address']?.toString(),
      mapIframeSrc: contact['map_iframe_src']?.toString(),
      allowsAccountLogin: commerce['allows_account_login'] != false,
      integrations: IntegrationsSettings.fromJson(integrations),
    );
  }

  bool get isEmpty => false;

  AppSettings copyWith({IntegrationsSettings? integrations}) {
    return AppSettings(
      appName: appName,
      storeName: storeName,
      logoUrl: logoUrl,
      faviconUrl: faviconUrl,
      primaryColorHex: primaryColorHex,
      secondaryColorHex: secondaryColorHex,
      backgroundColorHex: backgroundColorHex,
      surfaceColorHex: surfaceColorHex,
      appBarColorHex: appBarColorHex,
      lightTheme: lightTheme,
      darkTheme: darkTheme,
      currencyCode: currencyCode,
      currencySymbol: currencySymbol,
      allowGuest: allowGuest,
      featureFlags: featureFlags,
      raw: raw,
      supportEmail: supportEmail,
      phone: phone,
      address: address,
      mapIframeSrc: mapIframeSrc,
      allowsAccountLogin: allowsAccountLogin,
      integrations: integrations ?? this.integrations,
    );
  }

  Color? get primaryColor => _parseHex(primaryColorHex);
  Color? get secondaryColor => _parseHex(secondaryColorHex);
  Color? get backgroundColor => _parseHex(backgroundColorHex);
  Color? get surfaceColor => _parseHex(surfaceColorHex);
  Color? get appBarColor => _parseHex(appBarColorHex);

  bool isFeatureEnabled(String key, {bool fallback = false}) =>
      featureFlags[key] ?? fallback;

  bool isAnyFeatureEnabled(List<String> keys, {bool fallback = false}) {
    for (final key in keys) {
      if (featureFlags.containsKey(key)) {
        return featureFlags[key] ?? fallback;
      }
    }
    return fallback;
  }

  static String _firstNonEmpty(
    List<dynamic> candidates, {
    required String fallback,
  }) {
    for (final candidate in candidates) {
      final value = candidate?.toString().trim();
      if (value != null && value.isNotEmpty) {
        return value;
      }
    }
    return fallback;
  }

  static Color? _parseHex(String? hex) {
    if (hex == null || hex.isEmpty) return null;
    final normalized = hex.replaceAll('#', '').trim();
    if (normalized.length != 6 && normalized.length != 8) return null;
    final value = normalized.length == 6 ? 'FF$normalized' : normalized;
    return Color(int.parse(value, radix: 16));
  }

  Map<String, dynamic> toJson() {
    return {
      'app_name': appName,
      'store_name': storeName,
      'logo_url': logoUrl,
      'favicon_url': faviconUrl,
      'primary_color': primaryColorHex,
      'secondary_color': secondaryColorHex,
      'background_color': backgroundColorHex,
      'surface_color': surfaceColorHex,
      'app_bar_color': appBarColorHex,
      'light_theme': lightTheme?.toJson(),
      'dark_theme': darkTheme?.toJson(),
      'currency_code': currencyCode,
      'currency_symbol': currencySymbol,
      'allow_guest': allowGuest,
      'feature_flags': featureFlags,
      'raw': raw,
      'support_email': supportEmail,
      'phone': phone,
      'address': address,
      'map_iframe_src': mapIframeSrc,
      'allows_account_login': allowsAccountLogin,
      'integrations': integrations.toJson(),
    };
  }

  static Map<String, bool> _extractFeatureFlags(Map<String, dynamic> data) {
    final flags = <String, bool>{};
    final rawFlags = data['feature_flags'] ?? data['features'] ?? data['flags'];

    if (rawFlags is Map) {
      for (final entry in rawFlags.entries) {
        final key = entry.key.toString();
        final value = entry.value;
        if (value is bool) {
          flags[key] = value;
        } else if (value is num) {
          flags[key] = value != 0;
        } else if (value is String) {
          flags[key] = value.toLowerCase() == 'true' || value == '1';
        }
      }
    }

    return flags;
  }
}
