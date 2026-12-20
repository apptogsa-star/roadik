import 'package:flutter/foundation.dart';

/// Unified server billing configuration returned inside `data.billing` by:
/// - `GET /api/v1/home`
/// - `GET /api/v1/billing/plans`
/// - `GET /api/v1/billing/subscription`
/// - `GET /api/v1/billing/reels/{reel}/boost/plans`
///
/// In-app billing/checkout is enabled ONLY when:
/// - `enabled == true`, AND
/// - `pay_in_app_ios == true` (on iOS) or `pay_in_app_android == true` (on Android).
class BillingPlatformConfig {
  const BillingPlatformConfig({
    this.enabled = false,
    this.testMode = false,
    this.currency = 'EGP',
    this.payInAppIos = false,
    this.payInAppAndroid = false,
    this.payWebUrl,
  });

  final bool enabled;
  final bool testMode;
  final String currency;
  final bool payInAppIos;
  final bool payInAppAndroid;
  final String? payWebUrl;

  factory BillingPlatformConfig.fromJson(Map<String, dynamic> json) {
    bool? parseBool(dynamic raw) {
      if (raw is bool) return raw;
      if (raw is num) return raw != 0;
      if (raw is String) {
        final v = raw.trim().toLowerCase();
        if (v == 'true' || v == '1' || v == 'app') return true;
        if (v == 'false' || v == '0' || v == 'web' || v == 'none' || v == 'off') {
          return false;
        }
      }
      return null;
    }

    final iosFlag =
        parseBool(json['pay_in_app_ios']) ??
        parseBool(json['pay_on_ios']) ??
        false;
    final androidFlag =
        parseBool(json['pay_in_app_android']) ??
        parseBool(json['pay_on_android']) ??
        false;
    final rawCurrency = json['currency']?.toString().trim();
    final rawWebUrl = json['pay_web_url']?.toString().trim();

    return BillingPlatformConfig(
      enabled: json['enabled'] == true,
      testMode: json['test_mode'] == true,
      currency: (rawCurrency != null && rawCurrency.isNotEmpty)
          ? rawCurrency
          : 'EGP',
      payInAppIos: iosFlag,
      payInAppAndroid: androidFlag,
      payWebUrl: (rawWebUrl != null && rawWebUrl.isNotEmpty) ? rawWebUrl : null,
    );
  }

  /// `true` ONLY when `enabled == true` AND the active platform flag
  /// (`pay_in_app_ios` on iOS, `pay_in_app_android` on Android) is `true`.
  bool isAppMode({TargetPlatform? platform}) {
    if (!enabled) return false;
    final target = platform ?? defaultTargetPlatform;
    return target == TargetPlatform.iOS ? payInAppIos : payInAppAndroid;
  }

  /// Kept as an alias for UI gating across billing, owner portal, and reels.
  bool isCheckoutVisible({TargetPlatform? platform}) =>
      isAppMode(platform: platform);

  /// In the boolean `pay_in_app_*` contract, `false` hides billing in-app
  /// rather than steering users out to an external web URL.
  bool isWebMode({TargetPlatform? platform}) => false;

  Uri? get payWebUri {
    final raw = payWebUrl?.trim();
    if (raw == null || raw.isEmpty) return null;
    final uri = Uri.tryParse(raw);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) return null;
    if (uri.scheme != 'https' && uri.scheme != 'http') return null;
    return uri;
  }

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'test_mode': testMode,
    'currency': currency,
    'pay_in_app_ios': payInAppIos,
    'pay_in_app_android': payInAppAndroid,
    'pay_web_url': payWebUrl,
  };
}
