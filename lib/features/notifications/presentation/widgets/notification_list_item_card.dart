import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/notifications/domain/entities/notification_models.dart';

class NotificationListItemCard extends StatelessWidget {
  const NotificationListItemCard({
    required this.item,
    required this.timeLabel,
    required this.onTap,
    required this.onLongPress,
    super.key,
  });

  final NotificationEntry item;
  final String timeLabel;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeCol = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final (icon, iconColor, background) = _notificationTheme(
      item.notificationType,
      isDark: isDark,
    );

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        decoration: BoxDecoration(
          color: isDark
              ? (item.isRead
                    ? const Color(0xFF141720)
                    : const Color(0xFF191D28))
              : (item.isRead ? Colors.white : const Color(0xFFFFF5F5)),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: !item.isRead
                ? activeCol.withValues(alpha: 0.4)
                : (isDark
                      ? const Color(0xFF202532)
                      : Colors.grey.withValues(alpha: 0.15)),
            width: !item.isRead ? 1.2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!item.isRead)
                  Container(
                    width: 4.5.w,
                    decoration: BoxDecoration(
                      color: activeCol,
                    ),
                  ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 10.h,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _NotificationIcon(
                          icon: icon,
                          color: iconColor,
                          background: background,
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: _NotificationCopy(
                            item: item,
                            timeLabel: timeLabel,
                            isDark: isDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  (IconData, Color, Color) _notificationTheme(
    String type, {
    required bool isDark,
  }) {
    if (type.contains('lead')) {
      return (
        Icons.group_outlined,
        const Color(0xFF29B6F6),
        const Color(0xFF29B6F6).withValues(alpha: 0.15),
      );
    }
    if (type.contains('billing') ||
        type.contains('invoice') ||
        type.contains('subscription')) {
      final billingColor = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
      return (
        Icons.receipt_long_rounded,
        billingColor,
        billingColor.withValues(alpha: 0.15),
      );
    }
    if (type.contains('support')) {
      return (
        Icons.support_agent_rounded,
        const Color(0xFFAB47BC),
        const Color(0xFFAB47BC).withValues(alpha: 0.15),
      );
    }
    if (type.contains('emergency')) {
      return (
        Icons.local_shipping_rounded,
        AppColors.roadikRed,
        AppColors.roadikRed.withValues(alpha: 0.15),
      );
    }
    if (type.contains('reel')) {
      return (
        Icons.play_circle_fill_rounded,
        const Color(0xFFE040FB),
        const Color(0xFFE040FB).withValues(alpha: 0.15),
      );
    }
    return (
      Icons.notifications_rounded,
      const Color(0xFF2979FF),
      const Color(0xFF2979FF).withValues(alpha: 0.15),
    );
  }
}

class _NotificationIcon extends StatelessWidget {
  const _NotificationIcon({
    required this.icon,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    width: 38.r,
    height: 38.r,
    decoration: BoxDecoration(
      color: background,
      shape: BoxShape.circle,
      border: Border.all(color: color.withValues(alpha: 0.35), width: 1.2),
    ),
    child: Center(
      child: Icon(icon, color: color, size: 19.sp),
    ),
  );
}

class _NotificationCopy extends StatelessWidget {
  const _NotificationCopy({
    required this.item,
    required this.timeLabel,
    required this.isDark,
  });

  final NotificationEntry item;
  final String timeLabel;
  final bool isDark;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              item.title,
              style: TextStyle(
                fontSize: 13.5.sp,
                fontWeight: item.isRead ? FontWeight.w700 : FontWeight.w900,
                color: isDark ? Colors.white : Colors.black87,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: 6.w),
          Text(
            timeLabel,
            style: TextStyle(
              fontSize: 10.sp,
              color: item.isRead
                  ? Colors.grey
                  : (isDark ? AppColors.roadikYellow : AppColors.roadikRed),
              fontWeight: item.isRead ? FontWeight.normal : FontWeight.bold,
            ),
          ),
        ],
      ),
      SizedBox(height: 4.h),
      Text(
        item.body,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11.5.sp,
          color: isDark
              ? Colors.white.withValues(alpha: 0.75)
              : const Color(0xFF555B68),
          height: 1.3,
        ),
      ),
    ],
  );
}
