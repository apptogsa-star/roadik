import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/core/theme/theme_cubit.dart';
import 'package:roadik/core/localization/localization_cubit.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/widgets/user_avatar.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_state.dart';
import 'package:roadik/features/reels/presentation/pages/merchant_main_shell.dart';

class RoadikDrawer extends StatelessWidget {
  const RoadikDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Drawer(
      backgroundColor: isDark ? const Color(0xFF101217) : Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            // 1. Luxury Roadik Brand & User Profile Header
            BlocBuilder<ProfileCubit, ProfileState>(
              builder: (context, state) {
                final prefs = AppPreferences();
                final isLoggedIn = prefs.isLoggedIn;
                String name = prefs.name ?? 'ضيف روديك';
                String? imageUrl = prefs.image;

                if (state is ProfileLoaded) {
                  name = state.user.name;
                  imageUrl = state.user.image;
                }

                return Container(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 14.h),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF161920)
                        : const Color(0xFFF7F8FA),
                    border: Border(
                      bottom: BorderSide(
                        color: isDark
                            ? const Color(0xFF262A34)
                            : Colors.grey.withValues(alpha: 0.15),
                        width: 1.0,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Row: Roadik Official Emblem + ROADIK + Red Badge "روديك" + Account Status Pill
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Official Roadik Yellow Brand Logo (Yellow R Emblem + Bilingual Roadik / روديك)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Yellow R Emblem
                              Container(
                                width: 32.r,
                                height: 32.r,
                                decoration: BoxDecoration(
                                  color: AppColors.roadikYellow,
                                  borderRadius: BorderRadius.circular(7.r),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.roadikYellow.withValues(
                                        alpha: 0.25,
                                      ),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    'R',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 20.sp,
                                      fontFamily: 'sans-serif',
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 9.w),

                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'روديك',
                                    style: TextStyle(
                                      color: AppColors.roadikYellow,
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.bold,
                                      height: 1.1,
                                    ),
                                  ),
                                  Text(
                                    'Roadik',
                                    style: TextStyle(
                                      color: AppColors.roadikYellow,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.5,
                                      height: 1.1,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          // Account Status Badge
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 3.h,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF242833)
                                  : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Text(
                              isLoggedIn ? 'حساب موثق' : 'وضع الزائر',
                              style: TextStyle(
                                fontSize: 9.5.sp,
                                color: isLoggedIn
                                    ? AppColors.roadikYellow
                                    : Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 14.h),

                      // User Profile Quick Card (Opens Profile / Merchant Shell)
                      InkWell(
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const MerchantMainShell(initialIndex: 0),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(12.r),
                        child: Container(
                          padding: EdgeInsets.all(10.r),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1E222C)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: isDark
                                  ? const Color(0xFF2B313F)
                                  : Colors.grey.withValues(alpha: 0.2),
                              width: 1.0,
                            ),
                          ),
                          child: Row(
                            children: [
                              // Avatar with Golden Ring
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.roadikYellow,
                                    width: 1.5,
                                  ),
                                ),
                                child: UserAvatar(
                                  imageUrl: imageUrl,
                                  radius: 22.r,
                                ),
                              ),
                              SizedBox(width: 10.w),

                              // Name & Profile Action
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: TextStyle(
                                        fontSize: 13.5.sp,
                                        fontWeight: FontWeight.bold,
                                        color: isDark
                                            ? Colors.white
                                            : Colors.black87,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: 2.h),
                                    Text(
                                      'الملف الشخصي وإدارة الحساب',
                                      style: TextStyle(
                                        fontSize: 10.5.sp,
                                        color: AppColors.roadikYellow,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Forward Chevron (pointing LEFT in Arabic)
                              Icon(
                                isRtl
                                    ? Icons.chevron_left_rounded
                                    : Icons.chevron_right_rounded,
                                color: AppColors.roadikYellow,
                                size: 18.sp,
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
                    faIcon: FontAwesomeIcons.clockRotateLeft,
                    iconColor: Colors.cyanAccent,
                    discBgColor: Colors.cyan.withValues(alpha: 0.14),
                    title: 'طلباتي ومعاملاتي',
                    isDark: isDark,
                    isRtl: isRtl,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.myOrders);
                    },
                  ),

                  SizedBox(height: 8.h),
                  _buildSectionHeader('عن المنصة والشراكات', isDark),
                  _buildDrawerItem(
                    context,
                    faIcon: FontAwesomeIcons.crown,
                    iconColor: Colors.amber,
                    discBgColor: Colors.amber.withValues(alpha: 0.14),
                    title: 'شركاؤنا في الجودة',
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
                    title: 'عن روديك',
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
                    title: 'تواصل معنا والدعم',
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
                    title: 'سياسة الخصوصية والشروط',
                    isDark: isDark,
                    isRtl: isRtl,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.privacyPolicy);
                    },
                  ),

                  SizedBox(height: 8.h),
                  _buildSectionHeader('التفضيلات والتطبيق', isDark),

                  // Dark Mode Switch
                  _buildSwitchTile(
                    faIcon: FontAwesomeIcons.moon,
                    iconColor: Colors.orangeAccent,
                    discBgColor: Colors.orange.withValues(alpha: 0.14),
                    title: 'الوضع الليلي',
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
                    iconColor: AppColors.roadikYellow,
                    discBgColor: AppColors.roadikYellow.withValues(alpha: 0.14),
                    title: 'اللغة',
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
                    color: isDark
                        ? const Color(0xFF262A34)
                        : Colors.grey.withValues(alpha: 0.15),
                    width: 1.0,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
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
                      borderRadius: BorderRadius.circular(12.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 10.h),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1C1F27)
                              : const Color(0xFFF1F3F5),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: AppColors.roadikRed.withValues(alpha: 0.3),
                            width: 1.0,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FaIcon(
                              AppPreferences().isLoggedIn
                                  ? FontAwesomeIcons.arrowRightFromBracket
                                  : FontAwesomeIcons.arrowRightToBracket,
                              color: AppColors.roadikRed,
                              size: 15.r,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              AppPreferences().isLoggedIn
                                  ? 'الملف الشخصي'
                                  : 'تسجيل الدخول',
                              style: TextStyle(
                                color: AppColors.roadikRed,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.bold,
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

            // Item Title
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.9)
                      : Colors.black87,
                ),
              ),
            ),

            if (trailingText != null)
              Container(
                margin: EdgeInsets.only(left: 4.w, right: 4.w),
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF242833)
                      : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  trailingText,
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: AppColors.roadikYellow,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            // Directional Chevron: In RTL (Arabic) points LEFT (<), in LTR points RIGHT (>)
            Icon(
              isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
              size: 16.sp,
              color: isDark ? Colors.white24 : Colors.grey.shade400,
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
                color: isDark
                    ? Colors.white.withValues(alpha: 0.9)
                    : Colors.black87,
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
