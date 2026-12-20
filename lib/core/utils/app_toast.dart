import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'app_colors.dart';

enum _ToastTone { success, error, info, warning }

class AppToast {
  static void showSuccess(
    BuildContext context,
    String message, {
    String? title,
    Duration duration = const Duration(seconds: 3),
    ScaffoldMessengerState? messenger,
    Brightness? brightness,
  }) {
    _showToast(
      context: context,
      message: message,
      title: title,
      tone: _ToastTone.success,
      icon: Icons.check_circle_rounded,
      duration: duration,
      messenger: messenger,
      brightness: brightness,
    );
  }

  static void showError(
    BuildContext context,
    String message, {
    String? title,
    Duration duration = const Duration(seconds: 4),
    ScaffoldMessengerState? messenger,
    Brightness? brightness,
  }) {
    _showToast(
      context: context,
      message: message,
      title: title,
      tone: _ToastTone.error,
      icon: Icons.error_rounded,
      duration: duration,
      messenger: messenger,
      brightness: brightness,
    );
  }

  static void showErrorForMessenger(
    ScaffoldMessengerState? messenger,
    String message, {
    String? title,
    Duration duration = const Duration(seconds: 4),
    Brightness brightness = Brightness.dark,
    bool isArabic = true,
  }) {
    _showWithMessenger(
      messenger: messenger,
      message: message,
      title: title,
      tone: _ToastTone.error,
      icon: Icons.error_rounded,
      duration: duration,
      brightness: brightness,
      isArabic: isArabic,
    );
  }

  static void showInfo(
    BuildContext context,
    String message, {
    String? title,
    Duration duration = const Duration(seconds: 4),
    ScaffoldMessengerState? messenger,
    Brightness? brightness,
  }) {
    _showToast(
      context: context,
      message: message,
      title: title,
      tone: _ToastTone.info,
      icon: Icons.info_rounded,
      duration: duration,
      messenger: messenger,
      brightness: brightness,
    );
  }

  static void showWarning(
    BuildContext context,
    String message, {
    String? title,
    Duration duration = const Duration(seconds: 3),
    ScaffoldMessengerState? messenger,
    Brightness? brightness,
  }) {
    _showToast(
      context: context,
      message: message,
      title: title,
      tone: _ToastTone.warning,
      icon: Icons.warning_amber_rounded,
      duration: duration,
      messenger: messenger,
      brightness: brightness,
    );
  }

  static Color _accentFor(_ToastTone tone, bool isDark) {
    return switch (tone) {
      _ToastTone.success =>
        isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
      _ToastTone.error =>
        isDark ? const Color(0xFFFF5A5F) : AppColors.roadikRed,
      _ToastTone.info =>
        isDark ? AppColors.roadikYellow : AppColors.roadikRed,
      _ToastTone.warning =>
        isDark ? AppColors.roadikYellow : const Color(0xFFD97706),
    };
  }

  static void _showToast({
    required BuildContext context,
    required String message,
    String? title,
    required _ToastTone tone,
    required IconData icon,
    required Duration duration,
    ScaffoldMessengerState? messenger,
    Brightness? brightness,
  }) {
    final isMounted = context.mounted;
    final targetMessenger =
        messenger ?? (isMounted ? ScaffoldMessenger.maybeOf(context) : null);
    final resolvedBrightness =
        brightness ??
        (isMounted ? Theme.of(context).brightness : Brightness.dark);
    final isArabic =
        !isMounted || Localizations.maybeLocaleOf(context)?.languageCode == 'ar';
    _showWithMessenger(
      messenger: targetMessenger,
      message: message,
      title: title,
      tone: tone,
      icon: icon,
      duration: duration,
      brightness: resolvedBrightness,
      isArabic: isArabic,
    );
  }

  static void _showWithMessenger({
    required ScaffoldMessengerState? messenger,
    required String message,
    String? title,
    required _ToastTone tone,
    required IconData icon,
    required Duration duration,
    required Brightness brightness,
    required bool isArabic,
  }) {
    if (messenger == null) return;
    final isDark = brightness == Brightness.dark;
    final accentColor = _accentFor(tone, isDark);
    final cardBg = isDark ? const Color(0xFF161A23) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF111827);
    final borderColor = tone == _ToastTone.info
        ? (isDark
              ? Colors.white.withValues(alpha: 0.14)
              : const Color(0xFFE4E4E7))
        : accentColor.withValues(alpha: isDark ? 0.34 : 0.28);
    final displayMessage = _cleanErrorMessage(message, isArabic: isArabic);
    final hasTitle = title != null && title.trim().isNotEmpty;

    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        padding: EdgeInsets.zero,
        content: Center(
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 14.w,
              vertical: hasTitle ? 9.h : 8.h,
            ),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(hasTitle ? 14.r : 22.r),
              border: Border.all(color: borderColor, width: 1.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.42 : 0.10),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(icon, color: accentColor, size: 16.r),
                SizedBox(width: 8.w),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hasTitle) ...[
                        Text(
                          title,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Tajawal',
                          ),
                        ),
                        SizedBox(height: 1.5.h),
                      ],
                      Text(
                        displayMessage,
                        softWrap: true,
                        maxLines: 6,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w500,
                          fontFamily: 'Tajawal',
                          height: 1.32,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        dismissDirection: DismissDirection.horizontal,
        margin: EdgeInsets.only(bottom: 14.h, left: 20.w, right: 20.w),
        duration: duration,
      ),
    );
  }

  static String _cleanErrorMessage(String message, {required bool isArabic}) {
    final lower = message.toLowerCase();
    if (lower.contains('socketexception') ||
        lower.contains('failed host lookup') ||
        lower.contains('connection error') ||
        lower.contains('network is unreachable') ||
        lower.contains('connection refused') ||
        lower.contains('connection closed') ||
        lower.contains('handshakeexception') ||
        lower.contains('os error: no address') ||
        lower.contains('errno = 7') ||
        lower.contains('dioexception')) {
      return isArabic
          ? 'تعذر الاتصال بالخادم، يرجى التحقق من اتصالك بالإنترنت'
          : 'Unable to connect to server, please check your internet connection';
    }
    if (lower.contains('connectiontimeout') ||
        lower.contains('sendtimeout') ||
        lower.contains('receivetimeout') ||
        (lower.contains('timeout') && lower.contains('dio'))) {
      return isArabic
          ? 'انتهت مهلة الاتصال بالخادم، يرجى المحاولة مرة أخرى'
          : 'Connection timed out, please try again';
    }
    return message;
  }
}
