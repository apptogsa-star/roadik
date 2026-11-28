import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/notifications/domain/entities/notification_models.dart';
import 'package:roadik/features/notifications/domain/repositories/notification_repository.dart';
import 'package:roadik/features/notifications/presentation/pages/notification_preferences_sheet.dart';
import 'package:roadik/features/reels/presentation/pages/reels_screen.dart';

class NotificationInteractions {
  const NotificationInteractions._();

  static void openNotification(
    BuildContext context,
    NotificationEntry item, {
    required ValueChanged<NotificationEntry> markRead,
  }) {
    markRead(item);
    final screen = item.deepLink?['screen']?.toString();
    final params = item.deepLink?['params'];

    if (screen != null) {
      switch (screen) {
        case 'leads':
        case 'lead_detail':
          Navigator.pushNamed(context, AppRoutes.leads);
          return;
        case 'billing':
        case 'plans':
          Navigator.pushNamed(context, AppRoutes.plansAndPricing);
          return;
        case 'chat':
        case 'chat_detail':
          final reference = params is Map
              ? params['reference']?.toString() ?? ''
              : '';
          Navigator.pushNamed(
            context,
            AppRoutes.chatDetail,
            arguments: {'reference': reference},
          );
          return;
        case 'support':
        case 'support_ticket':
          Navigator.pushNamed(context, AppRoutes.supportCenter);
          return;
        case 'reel':
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ReelsScreen()),
          );
          return;
        case 'merchant_reports':
          Navigator.pushNamed(context, AppRoutes.merchantReports);
          return;
      }
    }

    final type = item.notificationType;
    if (type.contains('lead')) {
      Navigator.pushNamed(context, AppRoutes.leads);
    } else if (type.contains('billing') ||
        type.contains('invoice') ||
        type.contains('subscription')) {
      Navigator.pushNamed(context, AppRoutes.plansAndPricing);
    } else if (type.contains('support')) {
      Navigator.pushNamed(context, AppRoutes.supportCenter);
    } else if (type.contains('reel')) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ReelsScreen()),
      );
    }
  }

  static void showItemOptions(
    BuildContext context,
    NotificationEntry item, {
    required VoidCallback markRead,
    required VoidCallback markUnread,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    HapticFeedback.mediumImpact();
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
                  color: AppColors.roadikYellow,
                ),
                title: Text(
                  item.isRead
                      ? 'طھط­ط¯ظٹط¯ ظƒط؛ظٹط± ظ…ظ‚ط±ظˆط،'
                      : 'طھط­ط¯ظٹط¯ ظƒظ…ظ‚ط±ظˆط،',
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
                  Navigator.pop(sheetContext);
                  Clipboard.setData(
                    ClipboardData(text: '${item.title}\n${item.body}'),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppStringsCatalog07.notificationTextCopied.tr(context),
                      ),
                      backgroundColor: const Color(0xFF1E222D),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      duration: const Duration(seconds: 1),
                    ),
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
    HapticFeedback.lightImpact();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => NotificationPreferencesSheet(repository: repository),
    );
  }

  static String filterTitle(String key) {
    switch (key) {
      case 'all':
        return 'ط§ظ„ظƒظ„';
      case 'unread':
        return 'ط؛ظٹط± ظ…ظ‚ط±ظˆط،ط©';
      case 'leads':
        return 'ط§ظ„ط¹ظ…ظ„ط§ط، ط§ظ„ظ…ط­طھظ…ظ„ظˆظ†';
      case 'billing':
        return 'الفوترة';
      case 'activity':
        return 'ط§ظ„ظ†ط´ط§ط·ط§طھ';
      case 'support':
        return 'الدعم الفني';
      case 'emergency':
        return 'ط§ظ„ط·ظˆط§ط±ط¦';
      default:
        return key;
    }
  }

  static String timeLabel(DateTime? dateTime) {
    if (dateTime == null) return '';
    final difference = DateTime.now().difference(dateTime);
    if (difference.inMinutes < 1) return 'ط§ظ„ط¢ظ†';
    if (difference.inMinutes < 60) {
      return 'ظ…ظ†ط° ${difference.inMinutes} ط¯ظ‚ظٹظ‚ط©';
    }
    if (difference.inHours < 24) return 'ظ…ظ†ط° ${difference.inHours} ط³ط§ط¹ط©';
    if (difference.inDays == 1) return 'ط£ظ…ط³';
    if (difference.inDays < 7) return 'ظ…ظ†ط° ${difference.inDays} ط£ظٹط§ظ…';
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
