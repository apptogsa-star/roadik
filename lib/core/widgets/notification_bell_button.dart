import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/notifications/presentation/notification_badge_coordinator.dart';

/// Unified notifications bell button + unread badge shared across Home and Profile
/// so icon size, badge style, and badge offset match identically.
class NotificationBellButton extends StatelessWidget {
  const NotificationBellButton({
    super.key,
    required this.iconColor,
    this.width,
    this.height,
    this.onPressed,
  });

  final Color iconColor;
  final double? width;
  final double? height;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap:
          onPressed ??
          () async {
            await Navigator.pushNamed(context, AppRoutes.notifications);
            NotificationBadgeCoordinator.instance.refresh();
          },
      child: Container(
        width: width ?? 34.r,
        height: height ?? 38.r,
        alignment: Alignment.center,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            FaIcon(
              FontAwesomeIcons.bell,
              color: iconColor,
              size: 19.sp,
            ),
            ValueListenableBuilder<int>(
              valueListenable:
                  NotificationBadgeCoordinator.instance.unreadCount,
              builder: (context, count, _) {
                if (count <= 0) return const SizedBox.shrink();
                return Positioned(
                  right: -5.w,
                  top: -4.h,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 4.w,
                      vertical: 1.h,
                    ),
                    constraints: BoxConstraints(
                      minWidth: 15.r,
                      minHeight: 15.r,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.roadikRed,
                      shape: count > 9 ? BoxShape.rectangle : BoxShape.circle,
                      borderRadius: count > 9
                          ? BorderRadius.circular(8.r)
                          : null,
                      border: Border.all(
                        color: Colors.white,
                        width: 1.0,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        count > 99 ? '99+' : '$count',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 8.5.sp,
                          fontWeight: FontWeight.bold,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
