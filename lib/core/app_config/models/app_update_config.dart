import 'package:flutter/foundation.dart';

/// Per-platform update metadata delivered inside `data.app_update.android`
/// or `data.app_update.ios` of `GET /api/v1/home` / `GET /api/v1/settings`.
class AppUpdatePlatformConfig {
  const AppUpdatePlatformConfig({
    this.minSupportedBuild,
    this.latestBuild,
    this.latestVersion,
    this.storeUrl,
    this.messageAr,
    this.messageEn,
  });

  static const String defaultAndroidStoreUrl =
      'https://play.google.com/store/apps/details?id=com.goroadik.app';

  final int? minSupportedBuild;
  final int? latestBuild;
  final String? latestVersion;
  final String? storeUrl;
  final String? messageAr;
  final String? messageEn;

  factory AppUpdatePlatformConfig.fromJson(Map<String, dynamic> json) {
    return AppUpdatePlatformConfig(
      minSupportedBuild: _parsePositiveInt(json['min_supported_build']),
      latestBuild: _parsePositiveInt(json['latest_build']),
      latestVersion: _parseNonEmptyString(json['latest_version']),
      storeUrl: _parseNonEmptyString(json['store_url']),
      messageAr: _parseNonEmptyString(json['message_ar']),
      messageEn: _parseNonEmptyString(json['message_en']),
    );
  }

  /// Resolves a valid `http`/`https` store URI for the given platform.
  /// Falls back to [defaultAndroidStoreUrl] on Android when `store_url` is omitted.
  Uri? resolveStoreUri({TargetPlatform? platform}) {
    final raw = _parseNonEmptyString(storeUrl);
    if (raw != null) {
      final parsed = Uri.tryParse(raw);
      if (parsed != null &&
          parsed.hasScheme &&
          parsed.host.isNotEmpty &&
          (parsed.scheme == 'https' || parsed.scheme == 'http')) {
        return parsed;
      }
    }

    final target = platform ?? defaultTargetPlatform;
    if (target == TargetPlatform.android) {
      return Uri.parse(defaultAndroidStoreUrl);
    }
    return null;
  }

  /// Returns the localized server message for [localeCode], falling back to the
  /// other language if only one was supplied.
  String? localizedMessage(String localeCode) {
    final isArabic = localeCode.toLowerCase().startsWith('ar');
    if (isArabic) {
      return messageAr ?? messageEn;
    }
    return messageEn ?? messageAr;
  }

  Map<String, dynamic> toJson() => {
    'min_supported_build': minSupportedBuild,
    'latest_build': latestBuild,
    'latest_version': latestVersion,
    'store_url': storeUrl,
    'message_ar': messageAr,
    'message_en': messageEn,
  };
}

/// Top-level `app_update` contract containing isolated `android` and `ios` blocks.
class AppUpdateConfig {
  const AppUpdateConfig({this.android, this.ios});

  final AppUpdatePlatformConfig? android;
  final AppUpdatePlatformConfig? ios;

  /// Strict Fail-Open parser: returns `null` when [raw] is missing, malformed,
  /// or contains neither a valid `android` nor `ios` configuration map.
  static AppUpdateConfig? tryFromJson(dynamic raw) {
    if (raw is! Map) return null;
    try {
      final map = Map<String, dynamic>.from(raw);
      final rawAndroid = map['android'];
      final rawIos = map['ios'];

      final androidConfig = rawAndroid is Map
          ? AppUpdatePlatformConfig.fromJson(
              Map<String, dynamic>.from(rawAndroid),
            )
          : null;
      final iosConfig = rawIos is Map
          ? AppUpdatePlatformConfig.fromJson(Map<String, dynamic>.from(rawIos))
          : null;

      if (androidConfig == null && iosConfig == null) return null;
      return AppUpdateConfig(android: androidConfig, ios: iosConfig);
    } catch (_) {
      return null;
    }
  }

  /// Strictly returns the config matching [platform] so Android and iOS never cross-apply.
  AppUpdatePlatformConfig? forPlatform([TargetPlatform? platform]) {
    final target = platform ?? defaultTargetPlatform;
    return switch (target) {
      TargetPlatform.android => android,
      TargetPlatform.iOS => ios,
      _ => null,
    };
  }

  Map<String, dynamic> toJson() => {
    if (android != null) 'android': android!.toJson(),
    if (ios != null) 'ios': ios!.toJson(),
  };
}

int? _parsePositiveInt(dynamic value) {
  if (value == null || value is bool) return null;
  int? parsed;
  if (value is int) {
    parsed = value;
  } else if (value is num) {
    if (value.isNaN || value.isInfinite) return null;
    parsed = value.toInt();
  } else if (value is String) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    parsed = int.tryParse(trimmed);
  }
  if (parsed == null || parsed <= 0) return null;
  return parsed;
}

String? _parseNonEmptyString(dynamic value) {
  if (value == null) return null;
  final trimmed = value.toString().trim();
  return trimmed.isEmpty ? null : trimmed;
}
