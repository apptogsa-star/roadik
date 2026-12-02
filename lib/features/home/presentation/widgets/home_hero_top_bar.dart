import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/user_avatar.dart';
import 'package:roadik/features/chat/presentation/chat_badge_coordinator.dart';
import 'package:roadik/features/notifications/presentation/notification_badge_coordinator.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_state.dart';

class HomeHeroTopBar extends StatelessWidget {
  final VoidCallback? onOpenDrawer;
  final bool isDark;
  final double progress;

  const HomeHeroTopBar({
    super.key,
    this.onOpenDrawer,
    required this.isDark,
    this.progress = 0.0,
  });

  String _getTimeBasedGreeting(BuildContext context) {
    final hour = DateTime.now().hour;
    if (hour >= 4 && hour < 12) {
      return AppStringsCatalog06.goodMorning.tr(context);
    } else {
      return AppStringsCatalog06.goodEvening.tr(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final prefs = AppPreferences();
        final isLoggedIn = prefs.isLoggedIn;
        String name = prefs.name ?? '';
        String? imageUrl = prefs.image;

        if (state is ProfileLoaded) {
          final user = state.user;
          name = user.name;
          imageUrl = user.image;
        }

        if (name.contains('@')) {
          name = name.split('@').first;
        } else {
          final parts = name.split(' ').where((e) => e.isNotEmpty).toList();
          if (parts.length > 2) {
            name = '${parts[0]} ${parts[1]}';
          }
        }

        final greeting = _getTimeBasedGreeting(context);
        final Color topBarFg = isDark
            ? Colors.white
            : Color.lerp(Colors.white, const Color(0xFF18181B), progress)!;
        final Color greetingColor = isDark
            ? AppColors.secondary
            : AppColors.primary;

        return ConstrainedBox(
          constraints: BoxConstraints(minHeight: 40.h, maxHeight: 52.h),
          child: Row(
            children: [
              // 1. Drawer Button
              GestureDetector(
                onTap:
                    onOpenDrawer ??
                    () => Scaffold.maybeOf(context)?.openDrawer(),
                child: Container(
                  width: 40.r,
                  height: 40.r,
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF1B1E26).withValues(alpha: 0.85)
                        : (progress > 0.4
                              ? const Color(0xFFF4F4F5)
                              : Colors.black.withValues(alpha: 0.28)),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: isDark
                          ? AppColors.borderDark
                          : (progress > 0.4
                                ? const Color(0xFFE4E4E7)
                                : Colors.white.withValues(alpha: 0.22)),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: FaIcon(
                    FontAwesomeIcons.bars,
                    color: isDark || progress <= 0.4
                        ? Colors.white
                        : const Color(0xFF18181B),
                    size: 16.sp,
                  ),
                ),
              ),
              SizedBox(width: 8.w),

              // 2. User Avatar
              GestureDetector(
                onTap: () => Navigator.pushNamed(
                  context,
                  isLoggedIn ? AppRoutes.profile : AppRoutes.login,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark
                          ? AppColors.borderDark
                          : (progress > 0.4
                                ? const Color(0xFFE4E4E7)
                                : Colors.white.withValues(alpha: 0.28)),
                      width: 1.5,
                    ),
                  ),
                  child: UserAvatar(
                    imageUrl: imageUrl,
                    radius: 18.r,
                    backgroundColor: isDark
                        ? const Color(0xFF1B1E26)
                        : (progress > 0.4
                              ? const Color(0xFFF4F4F5)
                              : Colors.black.withValues(alpha: 0.2)),
                  ),
                ),
              ),
              SizedBox(width: 10.w),

              // 3. Greeting and User Name / Login
              Expanded(
                child: !isLoggedIn || name.trim().isEmpty
                    ? GestureDetector(
                        onTap: () =>
                            Navigator.pushNamed(context, AppRoutes.login),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            AppStringsCatalog01.login.tr(context),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5.sp,
                              color: isDark
                                  ? AppColors.secondary
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                      )
                    : GestureDetector(
                        onTap: () =>
                            Navigator.pushNamed(context, AppRoutes.profile),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                greeting,
                                style: TextStyle(
                                  fontSize: 10.5.sp,
                                  fontWeight: FontWeight.w600,
                                  color: greetingColor,
                                  height: 1.1,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 1.h),
                              Text(
                                name,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.sp,
                                  height: 1.1,
                                  color: topBarFg,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
              SizedBox(width: 8.w),

              // 4. Chat Icon with Notification Dot
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () async {
                  await Navigator.pushNamed(context, AppRoutes.chatsList);
                  ChatBadgeCoordinator.instance.refresh();
                },
                child: Container(
                  width: 38.r,
                  height: 38.r,
                  alignment: Alignment.center,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      FaIcon(
                        FontAwesomeIcons.commentDots,
                        color: topBarFg,
                        size: 19.sp,
                      ),
                      ValueListenableBuilder<int>(
                        valueListenable: ChatBadgeCoordinator.instance.unreadCount,
                        builder: (context, count, _) {
                          if (count <= 0) return const SizedBox.shrink();
                          return Positioned(
                            right: -3.w,
                            top: -3.h,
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
                                color: AppColors.roadikYellow,
                                shape: count > 9 ? BoxShape.rectangle : BoxShape.circle,
                                borderRadius: count > 9
                                    ? BorderRadius.circular(8.r)
                                    : null,
                                border: Border.all(
                                  color: Colors.black,
                                  width: 1.0,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  count > 99 ? '99+' : '$count',
                                  style: TextStyle(
                                    color: Colors.black,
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
              ),
              SizedBox(width: 4.w),

              // 5. Notifications Bell Icon with Badge Count
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () async {
                  await Navigator.pushNamed(context, AppRoutes.notifications);
                  NotificationBadgeCoordinator.instance.refresh();
                },
                child: Container(
                  width: 38.r,
                  height: 38.r,
                  alignment: Alignment.center,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      FaIcon(
                        FontAwesomeIcons.bell,
                        color: topBarFg,
                        size: 19.sp,
                      ),
                      ValueListenableBuilder<int>(
                        valueListenable:
                            NotificationBadgeCoordinator.instance.unreadCount,
                        builder: (context, count, _) {
                          if (count <= 0) return const SizedBox.shrink();
                          return Positioned(
                            right: -3.w,
                            top: -3.h,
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
              ),
            ],
          ),
        );
      },
    );
  }
}
