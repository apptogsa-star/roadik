import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/navigation/app_navigator.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/features/notifications/domain/entities/notification_models.dart';
import 'package:roadik/features/notifications/domain/repositories/notification_repository.dart';
import 'package:roadik/features/notifications/presentation/pages/notification_preferences_sheet.dart';

class NotificationInteractions {
  const NotificationInteractions._();

  static void openNotification(
    BuildContext context,
    NotificationEntry item, {
    required ValueChanged<NotificationEntry> markRead,
  }) {
    markRead(item);
    final rawDeepLink = item.deepLink;
    if (rawDeepLink == null || rawDeepLink['type']?.toString() != 'screen') {
      return;
    }
    final deepLink = Map<String, dynamic>.from(rawDeepLink);
    if (deepLink['screen']?.toString().trim() == 'feed') {
      final params = deepLink['params'] is Map
          ? Map<String, dynamic>.from(deepLink['params'] as Map)
          : <String, dynamic>{};
      final existingReel =
          (params['reel'] ?? params['reel_slug'] ?? params['slug'])
              ?.toString()
              .trim() ??
          '';
      if (existingReel.isEmpty) {
        final fallbackSlug =
            (item.data['reel_slug'] ?? item.data['slug'])?.toString().trim() ??
            '';
        if (fallbackSlug.isNotEmpty) {
          params['reel'] = fallbackSlug;
          deepLink['params'] = params;
        }
      }
    }
    AppNavigator.openDeepLink(
      deepLink,
      context: context,
      replaceRoot: false,
      allowNotificationsRoute: false,
    );
  }

  static void showItemOptions(
    BuildContext context,
    NotificationEntry item, {
    required VoidCallback markRead,
    required VoidCallback markUnread,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? const Color(0xFF161A24) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SheetHandle(),
              ListTile(
                leading: Icon(
                  item.isRead
                      ? Icons.mark_email_unread_rounded
                      : Icons.mark_email_read_rounded,
                  color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                ),
                title: Text(
                  item.isRead
                      ? (Localizations.localeOf(context).languageCode == 'ar'
                            ? 'تحديد كغير مقروء'
                            : 'Mark as unread')
                      : (Localizations.localeOf(context).languageCode == 'ar'
                            ? 'تحديد كمقروء'
                            : 'Mark as read'),
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  item.isRead ? markUnread() : markRead();
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.copy_rounded,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
                title: Text(
                  AppStringsCatalog07.copyNotificationText.tr(context),
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  final messenger = ScaffoldMessenger.maybeOf(context);
                  final brightness = Theme.of(context).brightness;
                  final copiedText =
                      AppStringsCatalog07.notificationTextCopied.tr(context);
                  Navigator.pop(sheetContext);
                  Clipboard.setData(
                    ClipboardData(text: '${item.title}\n${item.body}'),
                  );
                  AppToast.showSuccess(
                    context,
                    copiedText,
                    duration: const Duration(seconds: 1),
                    messenger: messenger,
                    brightness: brightness,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void showPreferences(
    BuildContext context,
    NotificationRepository repository,
  ) {
    if (kDebugMode) {
      debugPrint('[NOTIFICATION SETTINGS] Opening NotificationPreferencesSheet');
    }
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => NotificationPreferencesSheet(repository: repository),
    );
  }

  static String filterTitle(
    String key, {
    bool isAr = true,
    Map<String, String> serverLabels = const {},
  }) {
    switch (key) {
      case 'all':
        return isAr ? 'الكل' : 'All';
      case 'unread':
        return isAr ? 'غير مقروءة' : 'Unread';
      case 'leads':
        return isAr ? 'العملاء المحتملون' : 'Leads';
      case 'billing':
        return isAr ? 'الفوترة' : 'Billing';
      case 'activity':
        return isAr ? 'النشاطات' : 'Activity';
      case 'support':
        return isAr ? 'الدعم الفني' : 'Support';
      case 'marketing':
        return isAr ? 'نصائح وتحديثات' : 'Tips & updates';
      case 'emergency':
        return isAr ? 'الطوارئ' : 'Emergency';
      default:
        final label = serverLabels[key]?.trim();
        return (label != null && label.isNotEmpty) ? label : key;
    }
  }

  static String timeLabel(DateTime? dateTime, {bool isAr = true}) {
    if (dateTime == null) return '';
    final difference = DateTime.now().difference(dateTime);
    if (difference.inMinutes < 1) return isAr ? 'الآن' : 'Just now';
    if (difference.inMinutes < 60) {
      return isAr
          ? 'منذ ${difference.inMinutes} دقيقة'
          : '${difference.inMinutes}m ago';
    }
    if (difference.inHours < 24) {
      return isAr
          ? 'منذ ${difference.inHours} ساعة'
          : '${difference.inHours}h ago';
    }
    if (difference.inDays == 1) return isAr ? 'أمس' : 'Yesterday';
    if (difference.inDays < 7) {
      return isAr
          ? 'منذ ${difference.inDays} أيام'
          : '${difference.inDays}d ago';
    }
    return '${dateTime.year}/${dateTime.month}/${dateTime.day}';
  }
}

class _SheetHandle extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    width: 40.w,
    height: 4.h,
    margin: EdgeInsets.only(bottom: 16.h),
    decoration: BoxDecoration(
      color: Colors.grey.withValues(alpha: 0.3),
      borderRadius: BorderRadius.circular(2.r),
    ),
  );
}
