import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/theme/theme_cubit.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/features/notifications/presentation/notification_badge_coordinator.dart';

class RoadikTopHeader extends StatelessWidget {
  final VoidCallback? onBack;
  final bool showBack;

  const RoadikTopHeader({super.key, this.onBack, this.showBack = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left Tool Actions: [Back?], [User Profile], [Bell], [Headset], [Sun]
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showBack) ...[
                IconButton(
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white70,
                    size: 18.sp,
                  ),
                  onPressed: onBack ??
                      () {
                        final nav = Navigator.of(context);
                        if (nav.canPop()) {
                          nav.pop();
                        }
                      },
                  tooltip: AppStringsCatalog07.back.tr(context),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(minWidth: 36.r, minHeight: 36.r),
                ),
                SizedBox(width: 4.w),
              ],
              // User Profile icon
              _buildHeaderIcon(
                child: FaIcon(
                  FontAwesomeIcons.user,
                  color: Colors.white70,
                  size: 15.r,
                ),
                onTap: () {
                  if (kDebugMode) {
                    final p = AppPreferences();
                    debugPrint(
                      '[TAP PROFILE - REELS HEADER] isLoggedIn=${p.isLoggedIn} '
                      'role=${p.role} hasBusinessProfile=${p.hasBusinessProfile} '
                      'isProvider=${p.isProvider}',
                    );
                  }
                  Navigator.pushNamed(context, AppRoutes.profile);
                },
              ),
              SizedBox(width: 4.w),
              // Notifications Bell
              _buildHeaderIcon(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    FaIcon(
                      FontAwesomeIcons.bell,
                      color: Colors.white70,
                      size: 16.r,
                    ),
                    ValueListenableBuilder<int>(
                      valueListenable:
                          NotificationBadgeCoordinator.instance.unreadCount,
                      builder: (context, count, _) {
                        if (count <= 0) return const SizedBox.shrink();
                        return Positioned(
                          top: -3.h,
                          right: -3.w,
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
                onTap: () async {
                  await Navigator.pushNamed(context, AppRoutes.notifications);
                  NotificationBadgeCoordinator.instance.refresh();
                },
              ),
              SizedBox(width: 4.w),
              // Customer Support Headset
              _buildHeaderIcon(
                child: FaIcon(
                  FontAwesomeIcons.headset,
                  color: Colors.white70,
                  size: 15.r,
                ),
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.supportCenter),
              ),
              SizedBox(width: 4.w),
              // Theme Toggle (Sun)
              _buildHeaderIcon(
                child: FaIcon(
                  FontAwesomeIcons.sun,
                  color: Colors.white70,
                  size: 16.r,
                ),
                onTap: () {
                  final isDark =
                      Theme.of(context).brightness == Brightness.dark;
                  context.read<ThemeCubit>().toggleTheme(!isDark);
                },
              ),
            ],
          ),

          // Right Brand Logo (Official Roadik Yellow Logo)
          GestureDetector(
            onTap: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
            child: Image.asset(
              'assets/images/branding/roadik_logo_yellow.png',
              height: 26.h,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderIcon({
    required Widget child,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34.r,
        height: 34.r,
        decoration: BoxDecoration(
          color: const Color(0xFF1B1E26),
          borderRadius: BorderRadius.circular(9.r),
          border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}
