import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'app_colors.dart';

class AppToast {
  static void showSuccess(
    BuildContext context,
    String message, {
    String? title,
    Duration duration = const Duration(seconds: 3),
  }) {
    _showToast(
      context: context,
      message: message,
      title: title,
      accentColor: const Color(0xFF10B981), // Emerald Success
      icon: Icons.check_circle_rounded,
      duration: duration,
    );
  }

  static void showError(
    BuildContext context,
    String message, {
    String? title,
    Duration duration = const Duration(seconds: 4),
  }) {
    _showToast(
      context: context,
      message: message,
      title: title,
      accentColor: AppColors.roadikRed,
      icon: Icons.error_rounded,
      duration: duration,
    );
  }

  static void showInfo(
    BuildContext context,
    String message, {
    String? title,
    Duration duration = const Duration(seconds: 3),
  }) {
    _showToast(
      context: context,
      message: message,
      title: title,
      accentColor: const Color(0xFF3B82F6), // Vibrant Info Blue
      icon: Icons.info_rounded,
      duration: duration,
    );
  }

  static void showWarning(
    BuildContext context,
    String message, {
    String? title,
    Duration duration = const Duration(seconds: 3),
  }) {
    _showToast(
      context: context,
      message: message,
      title: title,
      accentColor: AppColors.roadikYellow,
      icon: Icons.warning_amber_rounded,
      duration: duration,
    );
  }

  static void _showToast({
    required BuildContext context,
    required String message,
    String? title,
    required Color accentColor,
    required IconData icon,
    required Duration duration,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF141722) : const Color(0xFFFFFFFF);
    final textColor = isDark ? Colors.white : const Color(0xFF1E232E);
    final borderColor = isDark
        ? accentColor.withValues(alpha: 0.45)
        : accentColor.withValues(alpha: 0.40);
    final displayMessage = _cleanErrorMessage(message, context);

    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: borderColor, width: 1.1),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.6)
                    : accentColor.withValues(alpha: 0.12),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
              if (isDark)
                BoxShadow(
                  color: accentColor.withValues(alpha: 0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Icon Badge
              Container(
                width: 28.r,
                height: 28.r,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Center(
                  child: Icon(icon, color: accentColor, size: 16.r),
                ),
              ),
              SizedBox(width: 10.w),

              // Title & Message Column
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null && title.trim().isNotEmpty) ...[
                      Text(
                        title,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Tajawal',
                        ),
                      ),
                      SizedBox(height: 2.h),
                    ],
                    Text(
                      displayMessage,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Tajawal',
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          bottom: 24.h,
          left: 16.w,
          right: 16.w,
        ),
        duration: duration,
      ),
    );
  }

  static String _cleanErrorMessage(String message, BuildContext context) {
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
      final isArabic = Localizations.localeOf(context).languageCode == 'ar';
      return isArabic
          ? 'تعذر الاتصال بالخادم، يرجى التحقق من اتصالك بالإنترنت'
          : 'Unable to connect to server, please check your internet connection';
    }
    if (lower.contains('connectiontimeout') ||
        lower.contains('sendtimeout') ||
        lower.contains('receivetimeout') ||
        (lower.contains('timeout') && lower.contains('dio'))) {
      final isArabic = Localizations.localeOf(context).languageCode == 'ar';
      return isArabic
          ? 'انتهت مهلة الاتصال بالخادم، يرجى المحاولة مرة أخرى'
          : 'Connection timed out, please try again';
    }
    return message;
  }
}
