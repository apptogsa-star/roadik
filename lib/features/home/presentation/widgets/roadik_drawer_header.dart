import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_assets.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/user_avatar.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_state.dart';

class RoadikDrawerHeader extends StatelessWidget {
  final RoadikThemeColors colors;
  final bool darkMode;
  final bool rightToLeft;

  const RoadikDrawerHeader({
    super.key,
    required this.colors,
    required this.darkMode,
    required this.rightToLeft,
  });

  @override
  Widget build(BuildContext context) {
    final c = colors;
    final isDark = darkMode;
    return // 1. Compact Header: Avatar + Name/Status + Logo badge
    BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final prefs = AppPreferences();
        final isLoggedIn = prefs.isLoggedIn;
        bool hasBusiness =
            prefs.hasBusinessProfile ||
            prefs.role == 'merchant' ||
            prefs.role == 'seller' ||
            prefs.isProvider;
        String name = isLoggedIn
            ? (prefs.name ?? AppStringsCatalog06.roadikGuest.tr(context))
            : AppStringsCatalog06.guestMode.tr(context);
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
            border: Border(bottom: BorderSide(color: c.border, width: 1.0)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top Row: Official Roadik Yellow Brand Logo + Red Badge "روديك" + Account Status Pill
              Row(
                children: [
                  if (isDark)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(7.r),
                      child: Image.asset(
                        AppAssets.appIcon,
                        width: 26.r,
                        height: 26.r,
                        fit: BoxFit.cover,
                      ),
                    )
                  else
                    Container(
                      width: 26.r,
                      height: 26.r,
                      padding: EdgeInsets.all(4.5.r),
                      decoration: BoxDecoration(
                        color: AppColors.roadikRed,
                        borderRadius: BorderRadius.circular(7.r),
                      ),
                      child: Image.asset(
                        'assets/images/branding/roadik_emblem_white.png',
                        fit: BoxFit.contain,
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
                            color: isDark
                                ? AppColors.roadikYellow
                                : AppColors.roadikRed,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.bold,
                            height: 1.1,
                          ),
                        ),
                        Text(
                          'Roadik',
                          style: TextStyle(
                            color: isDark
                                ? AppColors.roadikYellow
                                : AppColors.roadikRed,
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
                                ? const Color(
                                    0xFF10B981,
                                  ).withValues(alpha: 0.15)
                                : (isDark
                                      ? AppColors.secondary.withValues(
                                          alpha: 0.15,
                                        )
                                      : AppColors.roadikRed.withValues(
                                          alpha: 0.10,
                                        )))
                          : (isDark
                                ? const Color(0xFF242833)
                                : Colors.grey.shade200),
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(
                        color: isLoggedIn
                            ? (hasBusiness
                                  ? const Color(
                                      0xFF10B981,
                                    ).withValues(alpha: 0.5)
                                  : (isDark
                                        ? AppColors.secondary.withValues(
                                            alpha: 0.4,
                                          )
                                        : AppColors.roadikRed.withValues(
                                            alpha: 0.35,
                                          )))
                            : Colors.white12,
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      isLoggedIn
                          ? (hasBusiness
                                ? (rightToLeft
                                      ? 'حساب نشاط تجاري'
                                      : 'Business Account')
                                : AppStringsCatalog06.verifiedAccount.tr(
                                    context,
                                  ))
                          : AppStringsCatalog06.guestMode.tr(context),
                      style: TextStyle(
                        fontSize: 9.sp,
                        color: isLoggedIn
                            ? (hasBusiness
                                  ? const Color(0xFF10B981)
                                  : (isDark
                                        ? AppColors.secondary
                                        : AppColors.roadikRed))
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
                  if (kDebugMode) {
                    final stateHasBusiness =
                        state is ProfileLoaded && state.user.hasBusinessProfile;
                    debugPrint(
                      '[TAP PROFILE - DRAWER] isLoggedIn=$isLoggedIn '
                      'hasBusinessBadge=$hasBusiness '
                      'prefsHasBusiness=${prefs.hasBusinessProfile} '
                      'prefsRole=${prefs.role} prefsIsProvider=${prefs.isProvider} '
                      'profileStateHasBusiness=$stateHasBusiness',
                    );
                  }
                  final nav = Navigator.of(context);
                  nav.pop();
                  if (isLoggedIn) {
                    nav.pushNamed(AppRoutes.profile);
                  } else {
                    nav.pushNamed(AppRoutes.login);
                  }
                },
                borderRadius: BorderRadius.circular(12.r),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 8.h,
                  ),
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
                            color: isDark
                                ? AppColors.roadikYellow
                                : AppColors.roadikRed,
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
                                  ? AppStringsCatalog06
                                        .profileAndAccountManagement
                                        .tr(context)
                                  : AppStringsCatalog01.login.tr(context),
                              style: TextStyle(
                                fontSize: 10.sp,
                                color: isLoggedIn
                                    ? (isDark
                                          ? AppColors.secondary
                                          : c.textSecondary)
                                    : Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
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
    );
  }
}
