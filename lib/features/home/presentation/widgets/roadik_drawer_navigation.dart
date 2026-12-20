import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/localization_cubit.dart';
import 'package:roadik/core/theme/theme_cubit.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/home/presentation/widgets/roadik_drawer_item.dart';
import 'package:roadik/features/main_screen/presentation/pages/main_screen.dart';
import 'package:roadik/features/reels/presentation/pages/merchant_main_shell.dart';

class RoadikDrawerNavigation extends StatelessWidget {
  final bool isDark;
  final bool isRtl;

  const RoadikDrawerNavigation({
    super.key,
    required this.isDark,
    required this.isRtl,
  });

  @override
  Widget build(BuildContext context) {
    final unifiedIconColor =
        isDark ? AppColors.secondary : Theme.of(context).colorScheme.primary;
    final unifiedDiscBg =
        (isDark ? AppColors.secondary : Theme.of(context).colorScheme.primary)
            .withValues(alpha: 0.12);

    return // 2. Navigation Items (Clean, Distinct Icons with Unified Brand Accent, Left Chevrons)
    Expanded(
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
        children: [
          RoadikDrawerItem(
            faIcon: FontAwesomeIcons.chartLine,
            iconColor: unifiedIconColor,
            discBgColor: unifiedDiscBg,
            title: AppStringsCatalog01.dashboard.tr(context),
            isDark: isDark,
            isRtl: isRtl,
            onTap: () {
              final prefs = AppPreferences();
              if (kDebugMode) {
                debugPrint(
                  '[TAP DASHBOARD - DRAWER] isLoggedIn=${prefs.isLoggedIn} '
                  'role=${prefs.role} hasBusinessProfile=${prefs.hasBusinessProfile} '
                  'isProvider=${prefs.isProvider}',
                );
              }
              final nav = Navigator.of(context);
              nav.pop();
              if (prefs.isLoggedIn) {
                nav.push(
                  MaterialPageRoute(
                    builder: (_) => const MerchantMainShell(initialIndex: 0),
                  ),
                );
              } else {
                nav.pushNamed(AppRoutes.login);
              }
            },
          ),
          RoadikDrawerItem(
            faIcon: FontAwesomeIcons.truckPickup,
            iconColor: unifiedIconColor,
            discBgColor: unifiedDiscBg,
            title: AppStringsCatalog01.roadsideAssistance.tr(context),
            trailingText: '24/7',
            isDark: isDark,
            isRtl: isRtl,
            onTap: () {
              final nav = Navigator.of(context);
              nav.pop();
              nav.pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const MainScreen(
                    initialIndex: 1,
                    initialExploreFocus: 'businesses',
                    initialExploreCategory: 'roadside-assistance',
                  ),
                ),
                (route) => false,
              );
            },
          ),

          SizedBox(height: 8.h),
          RoadikDrawerSectionHeader(
            AppStringsCatalog06.aboutPlatformAndPartners.tr(context),
            isDark,
          ),
          RoadikDrawerItem(
            faIcon: FontAwesomeIcons.crown,
            iconColor: unifiedIconColor,
            discBgColor: unifiedDiscBg,
            title: AppStringsCatalog06.ourPartnersInQuality.tr(context),
            isDark: isDark,
            isRtl: isRtl,
            onTap: () {
              final nav = Navigator.of(context);
              nav.pop();
              nav.pushNamed(AppRoutes.ourPartners);
            },
          ),
          RoadikDrawerItem(
            faIcon: FontAwesomeIcons.circleInfo,
            iconColor: unifiedIconColor,
            discBgColor: unifiedDiscBg,
            title: AppStringsCatalog06.aboutRoadik.tr(context),
            isDark: isDark,
            isRtl: isRtl,
            onTap: () {
              final nav = Navigator.of(context);
              nav.pop();
              nav.pushNamed(AppRoutes.aboutUs);
            },
          ),
          RoadikDrawerItem(
            faIcon: FontAwesomeIcons.headset,
            iconColor: unifiedIconColor,
            discBgColor: unifiedDiscBg,
            title: AppStringsCatalog10.supportCenterTitle.tr(context),
            isDark: isDark,
            isRtl: isRtl,
            onTap: () {
              final nav = Navigator.of(context);
              nav.pop();
              nav.pushNamed(AppRoutes.supportCenter);
            },
          ),
          RoadikDrawerItem(
            faIcon: FontAwesomeIcons.phoneVolume,
            iconColor: unifiedIconColor,
            discBgColor: unifiedDiscBg,
            title: AppStringsCatalog01.contactUs.tr(context),
            isDark: isDark,
            isRtl: isRtl,
            onTap: () {
              final nav = Navigator.of(context);
              nav.pop();
              nav.pushNamed(AppRoutes.contactUs);
            },
          ),
          RoadikDrawerItem(
            faIcon: FontAwesomeIcons.shieldHalved,
            iconColor: unifiedIconColor,
            discBgColor: unifiedDiscBg,
            title: AppStringsCatalog06.privacyPolicyAndTerms.tr(context),
            isDark: isDark,
            isRtl: isRtl,
            onTap: () {
              final nav = Navigator.of(context);
              nav.pop();
              nav.pushNamed(AppRoutes.privacyPolicy);
            },
          ),

          SizedBox(height: 8.h),
          RoadikDrawerSectionHeader(
            AppStringsCatalog06.preferencesAndApp.tr(context),
            isDark,
          ),

          // Dark Mode Switch
          RoadikDrawerSwitchTile(
            faIcon: FontAwesomeIcons.moon,
            iconColor: unifiedIconColor,
            discBgColor: unifiedDiscBg,
            title: AppStringsCatalog01.darkMode.tr(context),
            value: isDark,
            activeColor: AppColors.roadikRed,
            isDark: isDark,
            onChanged: (val) {
              context.read<ThemeCubit>().toggleTheme(val);
            },
          ),

          // Language Tile
          RoadikDrawerItem(
            faIcon: FontAwesomeIcons.globe,
            iconColor: unifiedIconColor,
            discBgColor: unifiedDiscBg,
            title: AppStringsCatalog01.language.tr(context),
            trailingText: Localizations.localeOf(context).languageCode == 'ar'
                ? 'العربية'
                : 'English',
            isDark: isDark,
            isRtl: isRtl,
            onTap: () {
              final current = Localizations.localeOf(context).languageCode;
              context.read<LocalizationCubit>().changeLanguage(
                current == 'ar' ? 'en' : 'ar',
              );
            },
          ),
        ],
      ),
    );
  }
}
