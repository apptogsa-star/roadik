import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/app_config/models/app_update_config.dart';
import 'package:url_launcher/url_launcher.dart';

enum AppUpdateStatus { upToDate, optionalAvailable, forceRequired }

class AppUpdateEvaluation {
  const AppUpdateEvaluation({
    required this.status,
    this.platformConfig,
    this.currentBuild,
  });

  static const AppUpdateEvaluation upToDate = AppUpdateEvaluation(
    status: AppUpdateStatus.upToDate,
  );

  final AppUpdateStatus status;
  final AppUpdatePlatformConfig? platformConfig;
  final int? currentBuild;

  bool get isForceRequired => status == AppUpdateStatus.forceRequired;
  bool get isOptionalAvailable => status == AppUpdateStatus.optionalAvailable;
  bool get shouldPrompt => isForceRequired || isOptionalAvailable;
}

/// Play Store & App Store safe, strict Fail-Open update evaluator.
///
/// Compares the installed build number against server `min_supported_build` and
/// `latest_build`, honoring a 24-hour dismiss cooldown for optional updates only.
class AppUpdateService {
  AppUpdateService({
    Future<int?> Function()? buildNumberProvider,
    int? Function(String key)? readInt,
    Future<bool> Function(String key, int value)? writeInt,
    DateTime Function()? clock,
  }) : _buildNumberProvider = buildNumberProvider ?? _defaultBuildNumberProvider,
       _readInt = readInt ?? _defaultReadInt,
       _writeInt = writeInt ?? _defaultWriteInt,
       _clock = clock ?? DateTime.now;

  static final AppUpdateService instance = AppUpdateService();

  static const String dismissedBuildKey = 'dismissed_update_build';
  static const String dismissedAtMsKey = 'dismissed_update_at_ms';
  static const Duration optionalDismissDuration = Duration(hours: 24);

  final Future<int?> Function() _buildNumberProvider;
  final int? Function(String key) _readInt;
  final Future<bool> Function(String key, int value) _writeInt;
  final DateTime Function() _clock;

  static Future<int?> _defaultBuildNumberProvider() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return int.tryParse(info.buildNumber.trim());
    } catch (_) {
      return null;
    }
  }

  static int? _defaultReadInt(String key) => AppPreferences().getInt(key);

  static Future<bool> _defaultWriteInt(String key, int value) =>
      AppPreferences().setInt(key, value);

  Future<AppUpdateEvaluation> evaluate(
    AppUpdateConfig? config, {
    TargetPlatform? platform,
  }) async {
    try {
      if (config == null) return AppUpdateEvaluation.upToDate;

      final platformConfig = config.forPlatform(platform);
      if (platformConfig == null) return AppUpdateEvaluation.upToDate;

      // Never prompt/lock users if there is no valid store URL to open (e.g. iOS before App Store ID is set).
      if (platformConfig.resolveStoreUri(platform: platform) == null) {
        return AppUpdateEvaluation.upToDate;
      }

      final currentBuild = await _safeCurrentBuild();
      if (currentBuild == null || currentBuild <= 0) {
        return AppUpdateEvaluation.upToDate;
      }

      // Force update can never be dismissed or suppressed by cached state.
      final minSupported = platformConfig.minSupportedBuild;
      if (minSupported != null && currentBuild < minSupported) {
        return AppUpdateEvaluation(
          status: AppUpdateStatus.forceRequired,
          platformConfig: platformConfig,
          currentBuild: currentBuild,
        );
      }

      final latestBuild = platformConfig.latestBuild;
      if (latestBuild != null && currentBuild < latestBuild) {
        if (_isOptionalDismissed(latestBuild)) {
          return AppUpdateEvaluation.upToDate;
        }
        return AppUpdateEvaluation(
          status: AppUpdateStatus.optionalAvailable,
          platformConfig: platformConfig,
          currentBuild: currentBuild,
        );
      }

      return AppUpdateEvaluation.upToDate;
    } catch (_) {
      // Strict Fail-Open: never block the user on unexpected errors.
      return AppUpdateEvaluation.upToDate;
    }
  }

  bool _isOptionalDismissed(int latestBuild) {
    final dismissedBuild = _readInt(dismissedBuildKey);
    final dismissedAtMs = _readInt(dismissedAtMsKey);
    if (dismissedBuild == null || dismissedAtMs == null) return false;
    if (latestBuild > dismissedBuild) return false;

    final elapsedMs = _clock().millisecondsSinceEpoch - dismissedAtMs;
    return elapsedMs >= 0 && elapsedMs < optionalDismissDuration.inMilliseconds;
  }

  Future<void> dismissOptionalUpdate(int latestBuild) async {
    if (latestBuild <= 0) return;
    final nowMs = _clock().millisecondsSinceEpoch;
    await Future.wait([
      _writeInt(dismissedBuildKey, latestBuild),
      _writeInt(dismissedAtMsKey, nowMs),
    ]);
  }

  Future<bool> openStore(
    AppUpdatePlatformConfig? config, {
    TargetPlatform? platform,
  }) async {
    try {
      final uri = config?.resolveStoreUri(platform: platform);
      if (uri == null) return false;
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  Future<int?> _safeCurrentBuild() async {
    try {
      return await _buildNumberProvider();
    } catch (_) {
      return null;
    }
  }
}
