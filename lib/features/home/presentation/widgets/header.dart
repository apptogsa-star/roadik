import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/widgets/user_avatar.dart';
import '../../../notifications/presentation/notification_badge_coordinator.dart';
import '../../../explore/presentation/pages/explore_screen.dart';
import '../../../profile/presentation/cubit/profile_cubit.dart';
import '../../../profile/presentation/cubit/profile_state.dart';

/// Collapsible luxury hero header delegate for the Roadik Home screen.
///
/// Features:
/// 1. Full-bleed night luxury car photo background ([assets/images/home_hero_cover.jpg]).
/// 2. Seamless dark gradient overlay for optimal readability.
/// 3. Tagline and brand mark visible when expanded.
/// 4. Top bar with Drawer menu, User Avatar, Greeting, Chat, and Notifications.
/// 5. Search bar docked right at the bottom of the hero cover ("في آخرها").
/// 6. When scrolling up, the car photo collapses gracefully while the search bar
///    and top bar remain pinned at the top ([pinned: true]), and the rest of
///    the page passes underneath without any overflow errors.
class HomeHeroHeaderDelegate extends SliverPersistentHeaderDelegate {
  final VoidCallback? onOpenDrawer;

  HomeHeroHeaderDelegate({this.onOpenDrawer});

  @override
  double get minExtent => 115.h;

  @override
  double get maxExtent => 235.h;

  @override
  bool shouldRebuild(covariant HomeHeroHeaderDelegate oldDelegate) {
    return oldDelegate.onOpenDrawer != onOpenDrawer;
  }

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final progress = ((shrinkOffset) / (maxExtent - minExtent)).clamp(0.0, 1.0);

    return Container(
      color: theme.scaffoldBackgroundColor,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.hardEdge,
        children: [
          // 1. Full-bleed Hero Cover Background Image (fades smoothly as header collapses)
          Opacity(
            opacity: (1.0 - progress).clamp(0.0, 1.0),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/home_hero_cover.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.75),
                        Colors.black.withValues(alpha: 0.28),
                        Colors.black.withValues(alpha: 0.90),
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. Top Row: Drawer, Avatar, Greeting/Name, Chat, Notification (Always visible & pinned)
          Positioned(
            top: 6.h,
            left: 16.w,
            right: 16.w,
            child: _HomeHeroTopBar(
              onOpenDrawer: onOpenDrawer,
              isDark: isDark,
              progress: progress,
            ),
          ),

          // 3. Search Bar: Docked at the bottom of the hero cover (Stays pinned when scrolling!)
          Positioned(
            bottom: 10.h,
            left: 16.w,
            right: 16.w,
            child: _HomeHeroSearchBar(isDark: isDark),
          ),

          // 5. Subtle bottom border when collapsed to cleanly separate from scrolling content
          if (progress > 0.7)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: 1,
                color: isDark
                    ? AppColors.borderDark.withValues(
                        alpha: ((progress - 0.7) / 0.3).clamp(0.0, 1.0),
                      )
                    : Colors.grey.withValues(
                        alpha: 0.15 * ((progress - 0.7) / 0.3).clamp(0.0, 1.0),
                      ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HomeHeroTopBar extends StatelessWidget {
  final VoidCallback? onOpenDrawer;
  final bool isDark;
  final double progress;

  const _HomeHeroTopBar({
    this.onOpenDrawer,
    required this.isDark,
    this.progress = 0.0,
  });

  String _getTimeBasedGreeting(BuildContext context) {
    final hour = DateTime.now().hour;
    if (hour >= 4 && hour < 12) {
      return AppStrings.goodMorning.tr(context);
    } else {
      return AppStrings.goodEvening.tr(context);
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
            ? AppColors.roadikYellow
            : Color.lerp(AppColors.roadikYellow, const Color(0xFF71717A), progress)!;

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
                            : Colors.white),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: isDark
                          ? AppColors.borderDark
                          : (progress > 0.4
                              ? const Color(0xFFE4E4E7)
                              : Colors.grey.withValues(alpha: 0.15)),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: FaIcon(
                    FontAwesomeIcons.bars,
                    color: isDark ? Colors.white : Colors.black87,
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
                child: UserAvatar(imageUrl: imageUrl, radius: 18.r),
              ),
              SizedBox(width: 10.w),

              // 3. Greeting and User Name / Login
              Expanded(
                child: !isLoggedIn || name.trim().isEmpty
                    ? GestureDetector(
                        onTap: () => Navigator.pushNamed(context, AppRoutes.login),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            AppStrings.login.tr(context),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5.sp,
                              color: isDark
                                  ? AppColors.roadikYellow
                                  : Color.lerp(AppColors.roadikYellow, AppColors.roadikRed, progress)!,
                            ),
                          ),
                        ),
                      )
                    : GestureDetector(
                        onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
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
              SizedBox(width: 8.w),

              // 4. Chat Icon with Notification Dot
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.chatsList);
                },
                child: Container(
                  width: 40.r,
                  height: 40.r,
                  alignment: Alignment.center,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      FaIcon(
                        FontAwesomeIcons.commentDots,
                        color: topBarFg,
                        size: 21.5.sp,
                      ),
                      Positioned(
                        right: -1,
                        top: -1,
                        child: Container(
                          width: 8.r,
                          height: 8.r,
                          decoration: const BoxDecoration(
                            color: AppColors.roadikYellow,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 2.w),

              // 5. Notifications Bell Icon with Dot
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () async {
                  await Navigator.pushNamed(context, AppRoutes.notifications);
                  NotificationBadgeCoordinator.instance.refresh();
                },
                child: Container(
                  width: 40.r,
                  height: 40.r,
                  alignment: Alignment.center,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      FaIcon(
                        FontAwesomeIcons.bell,
                        color: topBarFg,
                        size: 21.5.sp,
                      ),
                      ValueListenableBuilder<int>(
                        valueListenable:
                            NotificationBadgeCoordinator.instance.unreadCount,
                        builder: (context, count, _) {
                          if (count <= 0) return const SizedBox.shrink();
                          return Positioned(
                            right: 0,
                            top: -1,
                            child: Container(
                              width: 8.r,
                              height: 8.r,
                              decoration: const BoxDecoration(
                                color: AppColors.roadikRed,
                                shape: BoxShape.circle,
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

class _HomeHeroSearchBar extends StatelessWidget {
  final bool isDark;

  const _HomeHeroSearchBar({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ExploreScreen(initialFocus: 'businesses'),
          ),
        );
      },
      child: Container(
        height: 46.h,
        padding: EdgeInsets.symmetric(horizontal: 14.w),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF161920).withValues(alpha: 0.95)
              : Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isDark
                ? AppColors.borderDark
                : Colors.grey.withValues(alpha: 0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            FaIcon(
              FontAwesomeIcons.magnifyingGlass,
              color: AppColors.roadikYellow,
              size: 16.sp,
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                AppStrings.searchRoadikHintDetailed.tr(context),
                style: TextStyle(
                  color: isDark ? Colors.white60 : Colors.black54,
                  fontSize: 12.sp,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Standalone fallback Header widget for backwards compatibility.
class Header extends StatelessWidget {
  final VoidCallback? onOpenDrawer;

  const Header({super.key, this.onOpenDrawer});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      color: context.theme.scaffoldBackgroundColor,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _HomeHeroTopBar(onOpenDrawer: onOpenDrawer, isDark: isDark),
          SizedBox(height: 8.h),
          _HomeHeroSearchBar(isDark: isDark),
        ],
      ),
    );
  }
}
