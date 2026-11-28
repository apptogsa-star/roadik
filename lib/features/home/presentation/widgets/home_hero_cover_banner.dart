import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import '../../../explore/presentation/pages/explore_screen.dart';
import '../../../reels/presentation/pages/reels_screen.dart';
import '../../../map/presentation/pages/roadik_map_screen.dart';
import 'emergency_quick_dial_sheet.dart';

class HomeHeroCoverBanner extends StatelessWidget {
  const HomeHeroCoverBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Column(
        children: [
          // 1. Sleek Hero Image Container
          Container(
            width: double.infinity,
            height: 265.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: isDark
                    ? AppColors.roadikYellow.withValues(alpha: 0.25)
                    : Colors.grey.withValues(alpha: 0.2),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.15),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(19.r),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Background Cover Image
                  Image.asset(
                    'assets/images/home_hero_cover.jpg',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                  ),

                  // Premium Dark Gradient Overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.25),
                          Colors.black.withValues(alpha: 0.55),
                          Colors.black.withValues(alpha: 0.90),
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),

                  // Overlay Content
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 14.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Tagline Badge
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.roadikYellow.withValues(
                              alpha: 0.2,
                            ),
                            borderRadius: BorderRadius.circular(6.r),
                            border: Border.all(
                              color: AppColors.roadikYellow.withValues(
                                alpha: 0.4,
                              ),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            'ROADIK AUTO',
                            style: TextStyle(
                              color: AppColors.roadikYellow,
                              fontSize: 9.5.sp,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ),
                        SizedBox(height: 6.h),

                        // Title
                        Text(
                          AppStringsCatalog09.allRoadsLeadHere.tr(context),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19.sp,
                            fontWeight: FontWeight.w900,
                            height: 1.15,
                            shadows: const [
                              Shadow(
                                color: Colors.black,
                                blurRadius: 10,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 3.h),

                        // Subtitle
                        Text(
                          AppStringsCatalog10.everythingInCarWorldOnePlace.tr(
                            context,
                          ),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.88),
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w500,
                            height: 1.2,
                            shadows: const [
                              Shadow(
                                color: Colors.black,
                                blurRadius: 6,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 12.h),

          // 2. Four Quick Action Shortcut Pills (As requested in design reference)
          Row(
            children: [
              _buildShortcutPill(
                context,
                title: AppStringsCatalog09.smartMapAction.tr(context),
                icon: FontAwesomeIcons.locationDot,
                iconColor: const Color(0xFF00BCD4),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RoadikMapScreen(
                        onSwitchToChat: () =>
                            Navigator.pushNamed(context, AppRoutes.chatsList),
                      ),
                    ),
                  );
                },
              ),
              SizedBox(width: 8.w),
              _buildShortcutPill(
                context,
                title: AppStringsCatalog09.emergencyHelpAction.tr(context),
                icon: FontAwesomeIcons.bolt,
                iconColor: AppColors.roadikYellow,
                onTap: () {
                  EmergencyQuickDialFab.showEmergencySheet(context);
                },
              ),
              SizedBox(width: 8.w),
              _buildShortcutPill(
                context,
                title: AppStringsCatalog09.reelsAndVideosAction.tr(context),
                icon: FontAwesomeIcons.circlePlay,
                iconColor: AppColors.roadikRed,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ReelsScreen()),
                  );
                },
              ),
              SizedBox(width: 8.w),
              _buildShortcutPill(
                context,
                title: AppStringsCatalog09.obdDiagnosticsAction.tr(context),
                icon: FontAwesomeIcons.qrcode,
                iconColor: const Color(0xFF4CAF50),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const ExploreScreen(initialFocus: 'businesses'),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShortcutPill(
    BuildContext context, {
    required String title,
    required FaIconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: isDark
                  ? AppColors.borderDark
                  : Colors.grey.withValues(alpha: 0.15),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(6.r),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: FaIcon(icon, size: 14.sp, color: iconColor),
              ),
              SizedBox(height: 5.h),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w600,
                  height: 1.15,
                  color: isDark ? Colors.white70 : AppColors.textPrimaryLight,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
