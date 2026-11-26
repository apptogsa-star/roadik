import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/core/theme/theme_cubit.dart';
import 'package:roadik/core/localization/localization_cubit.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/widgets/user_avatar.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_state.dart';
import 'package:roadik/features/reels/presentation/pages/merchant_main_shell.dart';
import 'package:roadik/features/main_screen/pages/main_screen.dart';

class RoadikDrawer extends StatelessWidget {
  const RoadikDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Drawer(
      backgroundColor: c.bg,
      child: SafeArea(
        child: Column(
          children: [
            // 1. Compact Header: Avatar + Name/Status + Logo badge
            BlocBuilder<ProfileCubit, ProfileState>(
              builder: (context, state) {
                final prefs = AppPreferences();
                final isLoggedIn = prefs.isLoggedIn;
                bool hasBusiness = prefs.hasBusinessProfile || prefs.role == 'merchant' || prefs.role == 'seller' || prefs.isProvider;
                String name = isLoggedIn
                    ? (prefs.name ?? AppStrings.roadikGuest.tr(context))
                    : AppStrings.guestMode.tr(context);
                String? imageUrl = prefs.image;

                if (state is ProfileLoaded) {
                  name = state.user.name;
                  imageUrl = state.user.image;
                  if (state.user.hasBusinessProfile) hasBusiness = true;
                }

                return Container(
                  padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 14.h),
                  decoration: BoxDecoration(
                    color: c.surfaceSecondary,
                    border: Border(
                      bottom: BorderSide(color: c.border, width: 1.0),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Top Row: Official Roadik Yellow Brand Logo + Red Badge "روديك" + Account Status Pill
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(7.r),
                            child: Image.asset(
                              'assets/images/roadik_official_logo.png',
                              width: 26.r,
                              height: 26.r,
                              fit: BoxFit.cover,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'روديك',
                                  style: TextStyle(
                                    color: AppColors.roadikYellow,
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.bold,
                                    height: 1.1,
                                  ),
                                ),
                                Text(
                                  'Roadik',
                                  style: TextStyle(
                                    color: AppColors.roadikYellow,
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5,
                                    height: 1.1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 7.w,
                              vertical: 2.5.h,
                            ),
                            decoration: BoxDecoration(
                              color: isLoggedIn
                                  ? (hasBusiness
                                      ? const Color(0xFF10B981).withValues(alpha: 0.15)
                                      : (isDark
                                          ? const Color(0xFF242833)
                                          : Colors.grey.shade200))
                                  : (isDark
                                      ? const Color(0xFF242833)
                                      : Colors.grey.shade200),
                              borderRadius: BorderRadius.circular(10.r),
                              border: Border.all(
                                color: isLoggedIn
                                    ? (hasBusiness
                                        ? const Color(0xFF10B981).withValues(alpha: 0.5)
                                        : AppColors.roadikYellow.withValues(alpha: 0.4))
                                    : Colors.white12,
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              isLoggedIn
                                  ? (hasBusiness
                                      ? 'نشاط تجاري موثق'
                                      : AppStrings.verifiedAccount.tr(context))
                                  : AppStrings.guestMode.tr(context),
                              style: TextStyle(
                                fontSize: 9.sp,
                                color: isLoggedIn
                                    ? (hasBusiness
                                        ? const Color(0xFF10B981)
                                        : AppColors.roadikYellow)
                                    : Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),

                      // User profile clickable card
                      InkWell(
                        onTap: () {
                          Navigator.pop(context);
                          if (isLoggedIn) {
                            Navigator.pushNamed(context, AppRoutes.profile);
                          } else {
                            Navigator.pushNamed(context, AppRoutes.login);
                          }
                        },
                        borderRadius: BorderRadius.circular(12.r),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                          decoration: BoxDecoration(
                            color: c.surface,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: c.border, width: 0.8),
                          ),
                          child: Row(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.roadikYellow,
                                    width: 1.5,
                                  ),
                                ),
                                child: UserAvatar(imageUrl: imageUrl, radius: 18.r),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      name,
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.bold,
                                        color: c.textPrimary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: 1.h),
                                    Text(
                                      isLoggedIn
                                          ? AppStrings.profileAndAccountManagement.tr(context)
                                          : AppStrings.login.tr(context),
                                      style: TextStyle(
                                        fontSize: 10.sp,
                                        color: isLoggedIn ? AppColors.roadikYellow : Colors.grey,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                                size: 16.sp,
                                color: c.textMuted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            // 2. Navigation Items (Clean, Distinct Icons with Soft Colored Discs, Left Chevrons)
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
                children: [
                  _buildDrawerItem(
                    context,
                    faIcon: FontAwesomeIcons.chartLine,
                    iconColor: AppColors.roadikYellow,
                    discBgColor: AppColors.roadikYellow.withValues(alpha: 0.14),
                    title: AppStrings.dashboard.tr(context),
                    isDark: isDark,
                    isRtl: isRtl,
                    onTap: () {
                      Navigator.pop(context);
                      if (AppPreferences().isLoggedIn) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const MerchantMainShell(initialIndex: 0),
                          ),
                        );
                      } else {
                        Navigator.pushNamed(context, AppRoutes.login);
                      }
                    },
                  ),
                  _buildDrawerItem(
                    context,
                    faIcon: FontAwesomeIcons.truckPickup,
                    iconColor: isDark ? AppColors.roadikYellow : const Color(0xFFE52E2E),
                    discBgColor: (isDark ? AppColors.roadikYellow : const Color(0xFFE52E2E)).withValues(alpha: 0.14),
                    title: AppStrings.roadsideAssistance.tr(context),
                    trailingText: '24/7',
                    isDark: isDark,
                    isRtl: isRtl,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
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
                  _buildSectionHeader(AppStrings.aboutPlatformAndPartners.tr(context), isDark),
                  _buildDrawerItem(
                    context,
                    faIcon: FontAwesomeIcons.crown,
                    iconColor: Colors.amber,
                    discBgColor: Colors.amber.withValues(alpha: 0.14),
                    title: AppStrings.ourPartnersInQuality.tr(context),
                    isDark: isDark,
                    isRtl: isRtl,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.ourPartners);
                    },
                  ),
                  _buildDrawerItem(
                    context,
                    faIcon: FontAwesomeIcons.circleInfo,
                    iconColor: Colors.purpleAccent,
                    discBgColor: Colors.purple.withValues(alpha: 0.14),
                    title: AppStrings.aboutRoadik.tr(context),
                    isDark: isDark,
                    isRtl: isRtl,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.aboutUs);
                    },
                  ),
                  _buildDrawerItem(
                    context,
                    faIcon: FontAwesomeIcons.headset,
                    iconColor: Colors.tealAccent,
                    discBgColor: Colors.teal.withValues(alpha: 0.14),
                    title: AppStrings.supportCenterTitle.tr(context),
                    isDark: isDark,
                    isRtl: isRtl,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.supportCenter);
                    },
                  ),
                  _buildDrawerItem(
                    context,
                    faIcon: FontAwesomeIcons.phoneVolume,
                    iconColor: Colors.greenAccent,
                    discBgColor: Colors.green.withValues(alpha: 0.14),
                    title: AppStrings.contactUs.tr(context),
                    isDark: isDark,
                    isRtl: isRtl,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.contactUs);
                    },
                  ),
                  _buildDrawerItem(
                    context,
                    faIcon: FontAwesomeIcons.shieldHalved,
                    iconColor: Colors.lightBlueAccent,
                    discBgColor: Colors.blue.withValues(alpha: 0.14),
                    title: AppStrings.privacyPolicyAndTerms.tr(context),
                    isDark: isDark,
                    isRtl: isRtl,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.privacyPolicy);
                    },
                  ),

                  SizedBox(height: 8.h),
                  _buildSectionHeader(AppStrings.preferencesAndApp.tr(context), isDark),

                  // Dark Mode Switch
                  _buildSwitchTile(
                    faIcon: FontAwesomeIcons.moon,
                    iconColor: Colors.orangeAccent,
                    discBgColor: Colors.orange.withValues(alpha: 0.14),
                    title: AppStrings.darkMode.tr(context),
                    value: isDark,
                    activeColor: AppColors.roadikRed,
                    isDark: isDark,
                    onChanged: (val) {
                      context.read<ThemeCubit>().toggleTheme(val);
                    },
                  ),

                  // Language Tile
                  _buildDrawerItem(
                    context,
                    faIcon: FontAwesomeIcons.globe,
                    iconColor: isDark ? AppColors.roadikYellow : const Color(0xFF2563EB),
                    discBgColor: (isDark ? AppColors.roadikYellow : const Color(0xFF2563EB)).withValues(alpha: 0.14),
                    title: AppStrings.language.tr(context),
                    trailingText:
                        Localizations.localeOf(context).languageCode == 'ar'
                        ? 'العربية'
                        : 'English',
                    isDark: isDark,
                    isRtl: isRtl,
                    onTap: () {
                      final current = Localizations.localeOf(
                        context,
                      ).languageCode;
                      context.read<LocalizationCubit>().changeLanguage(
                        current == 'ar' ? 'en' : 'ar',
                      );
                    },
                  ),
                ],
              ),
            ),

            // 3. Compact Footer with Login / Profile Action
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: c.border,
                    width: 1.0,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        Navigator.pop(context);
                        if (AppPreferences().isLoggedIn) {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              backgroundColor: c.surface,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              title: Text(
                                AppStrings.logout.tr(context),
                                style: TextStyle(
                                  color: c.textPrimary,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              content: Text(
                                AppStrings.confirmLogout.tr(context),
                                style: TextStyle(
                                  color: c.textSecondary,
                                  fontSize: 13.sp,
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: Text(
                                    AppStrings.cancel.tr(context),
                                    style: TextStyle(color: c.textSecondary),
                                  ),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.roadikRed,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                  ),
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: Text(AppStrings.logout.tr(context)),
                                ),
                              ],
                            ),
                          );
                          if (confirmed == true && context.mounted) {
                            await AppPreferences().clearAuthSession();
                            if (context.mounted) {
                              Navigator.pushNamedAndRemoveUntil(
                                context,
                                AppRoutes.main,
                                (route) => false,
                              );
                            }
                          }
                        } else {
                          Navigator.pushNamed(context, AppRoutes.login);
                        }
                      },
                      borderRadius: BorderRadius.circular(12.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 10.h),
                        decoration: BoxDecoration(
                          color: c.surfaceSecondary,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: AppColors.roadikRed.withValues(alpha: 0.3),
                            width: 1.0,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FaIcon(
                              AppPreferences().isLoggedIn
                                  ? FontAwesomeIcons.arrowRightFromBracket
                                  : FontAwesomeIcons.arrowRightToBracket,
                              color: AppColors.roadikRed,
                              size: 15.r,
                            ),
                            SizedBox(width: 8.w),
                            Flexible(
                              child: Text(
                                AppPreferences().isLoggedIn
                                    ? AppStrings.logout.tr(context)
                                    : AppStrings.login.tr(context),
                                style: TextStyle(
                                  color: AppColors.roadikRed,
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: EdgeInsets.only(top: 8.h, bottom: 4.h, right: 8.w, left: 8.w),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.bold,
          color: isDark ? Colors.white38 : Colors.grey.shade500,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required FaIconData faIcon,
    required Color iconColor,
    required Color discBgColor,
    required String title,
    String? trailingText,
    required bool isDark,
    required bool isRtl,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
        child: Row(
          children: [
            // Soft-colored Icon Disc
            Container(
              width: 32.r,
              height: 32.r,
              decoration: BoxDecoration(
                color: discBgColor,
                borderRadius: BorderRadius.circular(9.r),
                border: Border.all(
                  color: iconColor.withValues(alpha: 0.25),
                  width: 1.0,
                ),
              ),
              child: Center(
                child: FaIcon(faIcon, color: iconColor, size: 14.r),
              ),
            ),
            SizedBox(width: 8.w),

            // Item Title
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: (title.length > 15 || (trailingText != null && title.length > 12))
                      ? 11.5.sp
                      : 12.5.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.of(context).textPrimary,
                ),
              ),
            ),

            if (trailingText != null)
              Container(
                margin: EdgeInsets.symmetric(horizontal: 4.w),
                padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF242833)
                      : AppColors.roadikRed.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6.r),
                  border: Border.all(
                    color: isDark
                        ? AppColors.roadikYellow.withValues(alpha: 0.3)
                        : AppColors.roadikRed.withValues(alpha: 0.25),
                    width: 0.8,
                  ),
                ),
                child: Text(
                  trailingText,
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            // Directional Chevron: In RTL (Arabic) points LEFT (<), in LTR points RIGHT (>)
            Icon(
              isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
              size: 16.sp,
              color: AppColors.of(context).textMuted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required FaIconData faIcon,
    required Color iconColor,
    required Color discBgColor,
    required String title,
    required bool value,
    required Color activeColor,
    required bool isDark,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      child: Row(
        children: [
          Container(
            width: 34.r,
            height: 34.r,
            decoration: BoxDecoration(
              color: discBgColor,
              borderRadius: BorderRadius.circular(9.r),
              border: Border.all(
                color: iconColor.withValues(alpha: 0.25),
                width: 1.0,
              ),
            ),
            child: Center(
              child: FaIcon(faIcon, color: iconColor, size: 15.r),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white : const Color(0xFF111827),
              ),
            ),
          ),
          Transform.scale(
            scale: 0.8,
            child: Switch(
              value: value,
              activeThumbColor: activeColor,
              activeTrackColor: activeColor.withValues(alpha: 0.4),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
