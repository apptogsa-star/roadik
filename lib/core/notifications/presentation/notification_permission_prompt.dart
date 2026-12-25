import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/network/fcm_service.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/injection_container.dart';

/// Action decided by [NotificationPermissionPrompt.resolveAction].
enum NotificationPermissionAction {
  none,
  showPrePermission,
  showOpenSettings,
}

/// Thin abstraction over [FcmService] notification permission operations
/// so prompt flow and recovery UI remain cleanly unit-testable.
abstract class NotificationPermissionGateway {
  Future<AuthorizationStatus> getAuthorizationStatus();
  Future<AuthorizationStatus> requestPermissionAndRegister();
  Future<bool> openNotificationSettings();
}

class FcmNotificationPermissionGateway implements NotificationPermissionGateway {
  FcmNotificationPermissionGateway(this._fcmService);

  final FcmService _fcmService;

  @override
  Future<AuthorizationStatus> getAuthorizationStatus() =>
      _fcmService.getAuthorizationStatus();

  @override
  Future<AuthorizationStatus> requestPermissionAndRegister() =>
      _fcmService.requestPermissionAndRegister();

  @override
  Future<bool> openNotificationSettings() =>
      _fcmService.openNotificationSettings();
}

/// Coordinates the Roadik notification pre-permission dialog and
/// open-settings recovery flow without burning the single iOS OS prompt.
class NotificationPermissionPrompt {
  NotificationPermissionPrompt._();

  static const Duration deferCooldown = Duration(days: 3);

  static bool _dialogOpen = false;

  @visibleForTesting
  static void resetForTesting() {
    _dialogOpen = false;
  }

  static NotificationPermissionGateway? _resolveGateway(
    NotificationPermissionGateway? override,
  ) {
    if (override != null) return override;
    if (sl.isRegistered<FcmService>()) {
      return FcmNotificationPermissionGateway(sl<FcmService>());
    }
    return null;
  }

  static bool get _defaultIsIOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  /// Pure decision helper determining whether to show nothing, the friendly
  /// pre-permission primer, or the open-settings recovery dialog.
  static NotificationPermissionAction resolveAction({
    required AuthorizationStatus status,
    required bool osPromptedBefore,
    required int? deferredAtMs,
    required DateTime now,
    required bool userInitiated,
    required bool isIOS,
  }) {
    if (status == AuthorizationStatus.authorized ||
        status == AuthorizationStatus.provisional) {
      return NotificationPermissionAction.none;
    }

    final cooldownActive =
        !userInitiated &&
        deferredAtMs != null &&
        now.difference(DateTime.fromMillisecondsSinceEpoch(deferredAtMs)) <
            deferCooldown;

    if (status == AuthorizationStatus.notDetermined) {
      return cooldownActive
          ? NotificationPermissionAction.none
          : NotificationPermissionAction.showPrePermission;
    }

    // Android reports `denied` before the OS prompt has ever been shown.
    // iOS only reports `denied` after the user has explicitly denied the OS prompt.
    final needsSettingsRecovery = isIOS || osPromptedBefore;
    if (!needsSettingsRecovery) {
      return cooldownActive
          ? NotificationPermissionAction.none
          : NotificationPermissionAction.showPrePermission;
    }

    return userInitiated
        ? NotificationPermissionAction.showOpenSettings
        : NotificationPermissionAction.none;
  }

  /// Returns true only when OS notifications are denied after the user has
  /// already been prompted (or permanently denied on iOS). Safe in tests and
  /// guest sessions where [FcmService] may not be registered.
  static Future<bool> isPermissionDenied({
    NotificationPermissionGateway? gateway,
    bool? isIOSOverride,
  }) async {
    final resolved = _resolveGateway(gateway);
    if (resolved == null) return false;
    try {
      final status = await resolved.getAuthorizationStatus();
      if (status == AuthorizationStatus.authorized ||
          status == AuthorizationStatus.provisional) {
        return false;
      }
      final isIOS = isIOSOverride ?? _defaultIsIOS;
      if (isIOS) {
        return status == AuthorizationStatus.denied;
      }
      final prefs = AppPreferences();
      final osPrompted =
          prefs.getBool(AppPreferences.notificationPermissionOsRequestedKey) ??
          false;
      return status == AuthorizationStatus.denied && osPrompted;
    } catch (_) {
      return false;
    }
  }

  /// Shows the pre-permission dialog on the main screen for logged-in users
  /// when appropriate (respects the 3-day defer cooldown and avoids overlapping
  /// with higher-priority dialogs such as force update).
  static Future<void> maybePromptOnMainScreen(
    BuildContext context, {
    NotificationPermissionGateway? gateway,
    bool Function()? shouldSkip,
    DateTime? now,
    bool? isIOSOverride,
  }) async {
    if (!context.mounted || !AppPreferences().isLoggedIn) return;
    if (shouldSkip?.call() == true) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    await ensureOrPrompt(
      context,
      userInitiated: false,
      gateway: gateway,
      shouldSkip: shouldSkip,
      now: now,
      isIOSOverride: isIOSOverride,
    );
  }

  /// Checks notification permission status and shows either the friendly
  /// pre-permission primer (first ask) or the open-settings recovery dialog
  /// (when already denied and [userInitiated] is true).
  ///
  /// Returns the resulting [AuthorizationStatus] when known.
  static Future<AuthorizationStatus?> ensureOrPrompt(
    BuildContext context, {
    bool userInitiated = true,
    NotificationPermissionGateway? gateway,
    bool Function()? shouldSkip,
    DateTime? now,
    bool? isIOSOverride,
  }) async {
    final resolved = _resolveGateway(gateway);
    if (resolved == null || !context.mounted || _dialogOpen) return null;
    if (shouldSkip?.call() == true) return null;

    final status = await resolved.getAuthorizationStatus();
    if (!context.mounted || shouldSkip?.call() == true) return status;

    final prefs = AppPreferences();
    final osPromptedBefore =
        prefs.getBool(AppPreferences.notificationPermissionOsRequestedKey) ??
        false;
    final deferredAtMs = prefs.getInt(
      AppPreferences.notificationPermissionDeferredAtMsKey,
    );
    final currentTime = now ?? DateTime.now();

    final action = resolveAction(
      status: status,
      osPromptedBefore: osPromptedBefore,
      deferredAtMs: deferredAtMs,
      now: currentTime,
      userInitiated: userInitiated,
      isIOS: isIOSOverride ?? _defaultIsIOS,
    );

    switch (action) {
      case NotificationPermissionAction.none:
        return status;
      case NotificationPermissionAction.showPrePermission:
        if (!context.mounted || shouldSkip?.call() == true || _dialogOpen) {
          return status;
        }
        final accepted = await _showPrePermissionDialog(context);
        if (!accepted) {
          await prefs.setInt(
            AppPreferences.notificationPermissionDeferredAtMsKey,
            currentTime.millisecondsSinceEpoch,
          );
          return status;
        }
        await prefs.setBool(
          AppPreferences.notificationPermissionOsRequestedKey,
          true,
        );
        await prefs.remove(
          AppPreferences.notificationPermissionDeferredAtMsKey,
        );
        return resolved.requestPermissionAndRegister();
      case NotificationPermissionAction.showOpenSettings:
        if (!context.mounted || shouldSkip?.call() == true || _dialogOpen) {
          return status;
        }
        final openSettings = await _showOpenSettingsDialog(context);
        if (openSettings) {
          await resolved.openNotificationSettings();
        }
        return status;
    }
  }

  static Future<bool> _showPrePermissionDialog(BuildContext context) async {
    if (!context.mounted || _dialogOpen) return false;
    _dialogOpen = true;
    try {
      final isAr = Localizations.localeOf(context).languageCode == 'ar';
      final result = await showDialog<bool>(
        context: context,
        barrierDismissible: true,
        builder: (dialogContext) => _NotificationPermissionDialog(
          key: const Key('notification_pre_permission_dialog'),
          icon: Icons.notifications_active_rounded,
          title: isAr
              ? 'فعّل الإشعارات لتبقى على اطلاع'
              : 'Enable Notifications to Stay Updated',
          message: isAr
              ? 'نرسل لك تنبيهات فورية برسائل المحادثات، ردود المراكز والورش، وتحديثات طلباتك. اضغط «سماح» في الرسالة التالية لضمان وصول التنبيهات.'
              : 'Get instant alerts for chat messages, service center replies, and your updates. Tap "Allow" in the next prompt so you don\'t miss anything.',
          primaryLabel: isAr ? 'تفعيل الإشعارات' : 'Enable Notifications',
          secondaryLabel: isAr ? 'لاحقاً' : 'Later',
          primaryKey: const Key('notification_pre_permission_enable_btn'),
          secondaryKey: const Key('notification_pre_permission_later_btn'),
        ),
      );
      return result ?? false;
    } finally {
      _dialogOpen = false;
    }
  }

  static Future<bool> _showOpenSettingsDialog(BuildContext context) async {
    if (!context.mounted || _dialogOpen) return false;
    _dialogOpen = true;
    try {
      final isAr = Localizations.localeOf(context).languageCode == 'ar';
      final result = await showDialog<bool>(
        context: context,
        barrierDismissible: true,
        builder: (dialogContext) => _NotificationPermissionDialog(
          key: const Key('notification_settings_recovery_dialog'),
          icon: Icons.notifications_off_rounded,
          title: isAr ? 'الإشعارات غير مفعّلة' : 'Notifications Disabled',
          message: isAr
              ? 'لتلقي رسائل المحادثات، ردود المراكز والورش، وتحديثات طلباتك، يرجى تفعيل الإشعارات من إعدادات الجهاز.'
              : 'To receive chat messages, service center replies, and updates on your requests, please enable notifications in your device settings.',
          primaryLabel: isAr ? 'فتح الإعدادات' : 'Open Settings',
          secondaryLabel: isAr ? 'إلغاء' : 'Cancel',
          primaryKey: const Key('notification_settings_open_btn'),
          secondaryKey: const Key('notification_settings_cancel_btn'),
        ),
      );
      return result ?? false;
    } finally {
      _dialogOpen = false;
    }
  }
}

class _NotificationPermissionDialog extends StatelessWidget {
  const _NotificationPermissionDialog({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.primaryKey,
    required this.secondaryKey,
  });

  final IconData icon;
  final String title;
  final String message;
  final String primaryLabel;
  final String secondaryLabel;
  final Key primaryKey;
  final Key secondaryKey;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: AlertDialog(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colors.border),
        ),
        icon: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: colors.primary, size: 30),
        ),
        title: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.textSecondary,
            height: 1.5,
            fontSize: 14,
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        actions: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              FilledButton(
                key: primaryKey,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(
                  primaryLabel,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 6),
              TextButton(
                key: secondaryKey,
                style: TextButton.styleFrom(
                  foregroundColor: colors.textSecondary,
                ),
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(secondaryLabel),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Compact, theme-aware banner shown inside the notifications inbox and
/// notification preferences sheet when OS push notifications are disabled.
class NotificationPermissionDisabledBanner extends StatelessWidget {
  const NotificationPermissionDisabledBanner({
    super.key,
    required this.onTap,
    this.margin,
  });

  final VoidCallback onTap;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return Container(
      key: const Key('notification_permission_disabled_banner'),
      margin: margin ?? const EdgeInsets.fromLTRB(16, 10, 16, 2),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: colors.isDark ? 0.12 : 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colors.primary.withValues(alpha: colors.isDark ? 0.35 : 0.25),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.notifications_off_rounded,
                    color: colors.primary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isAr
                            ? 'الإشعارات غير مفعّلة على جهازك'
                            : 'Notifications are disabled',
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isAr
                            ? 'اضغط هنا لتفعيل تنبيهات الرسائل والطلبات'
                            : 'Tap here to enable message & order alerts',
                        style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  isAr ? 'تفعيل' : 'Enable',
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
