import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/home/presentation/widgets/home_hero_search_bar.dart';
import 'package:roadik/features/home/presentation/widgets/home_hero_top_bar.dart';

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
            child: HomeHeroTopBar(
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
            child: HomeHeroSearchBar(isDark: isDark),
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
          HomeHeroTopBar(onOpenDrawer: onOpenDrawer, isDark: isDark),
          SizedBox(height: 8.h),
          HomeHeroSearchBar(isDark: isDark),
        ],
      ),
    );
  }
}
