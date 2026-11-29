import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/user_avatar.dart';
import 'package:roadik/features/explore/presentation/pages/live_business_profile_screen.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';

class ProfileUserHeader extends StatelessWidget {
  const ProfileUserHeader({super.key, required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final prefs = AppPreferences();
        String name = prefs.name ?? '';
        String email = prefs.email ?? '';
        String phone = prefs.phone ?? '';
        String? image = prefs.image;
        bool hasBusiness =
            prefs.role == 'merchant' ||
            prefs.role == 'seller' ||
            prefs.isProvider;

        if (state is ProfileLoading && name.isEmpty) {
          return ProfileHeaderShimmer(isDark: isDark);
        }

        if (state is ProfileLoaded) {
          name = state.user.name;
          email = state.user.email;
          phone = state.user.phone;
          image = state.user.image;
          if (state.user.hasBusinessProfile) hasBusiness = true;
        }

        final c = AppColors.of(context);
        return Container(
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: c.border, width: 1.0),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.roadikYellow,
                        width: 1.5,
                      ),
                    ),
                    child: UserAvatar(imageUrl: image, radius: 28.r),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                name.isNotEmpty
                                    ? name
                                    : AppStringsCatalog06.welcomeToRoadik.tr(
                                        context,
                                      ),
                                style: TextStyle(
                                  color: c.textPrimary,
                                  fontSize: 15.5.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 7.w,
                                vertical: 2.h,
                              ),
                              decoration: BoxDecoration(
                                color: hasBusiness
                                    ? const Color(
                                        0xFF10B981,
                                      ).withValues(alpha: 0.15)
                                    : AppColors.roadikYellow.withValues(
                                        alpha: 0.15,
                                      ),
                                borderRadius: BorderRadius.circular(6.r),
                                border: Border.all(
                                  color: hasBusiness
                                      ? const Color(
                                          0xFF10B981,
                                        ).withValues(alpha: 0.4)
                                      : AppColors.roadikYellow.withValues(
                                          alpha: 0.4,
                                        ),
                                  width: 0.8,
                                ),
                              ),
                              child: Text(
                                hasBusiness
                                    ? 'نشاط تجاري موثق'
                                    : AppStringsCatalog06.verifiedAccount.tr(
                                        context,
                                      ),
                                style: TextStyle(
                                  color: hasBusiness
                                      ? const Color(0xFF10B981)
                                      : AppColors.roadikYellow,
                                  fontSize: 9.5.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (phone.isNotEmpty) ...[
                          SizedBox(height: 3.h),
                          Text(
                            phone,
                            style: TextStyle(
                              color: c.textSecondary,
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                        if (email.isNotEmpty) ...[
                          SizedBox(height: 1.h),
                          Text(
                            email,
                            style: TextStyle(
                              color: c.textMuted,
                              fontSize: 11.sp,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              Row(
                children: [
                  if (hasBusiness) ...[
                    Expanded(
                      child: SizedBox(
                        height: 40.h,
                        child: ElevatedButton.icon(
                          icon: Icon(
                            Icons.storefront_outlined,
                            size: 16.sp,
                            color: Colors.black,
                          ),
                          label: Text(
                            AppStringsCatalog11.viewPublicProfile.tr(context),
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 12.5.sp,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.primary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LiveBusinessProfileScreen(),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    SizedBox(
                      height: 40.h,
                      width: 44.w,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          foregroundColor: c.textPrimary,
                          side: BorderSide(color: c.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.editProfile),
                        child: Icon(
                          Icons.edit_outlined,
                          size: 18.sp,
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                  ] else ...[
                    Expanded(
                      child: SizedBox(
                        height: 40.h,
                        child: OutlinedButton.icon(
                          icon: Icon(Icons.edit_outlined, size: 16.sp),
                          label: Text(
                            AppStringsCatalog01.editProfileTitle.tr(context),
                            style: TextStyle(
                              fontSize: 12.5.sp,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: c.textPrimary,
                            side: BorderSide(color: c.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                          onPressed: () => Navigator.pushNamed(
                            context,
                            AppRoutes.editProfile,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class ProfileHeaderShimmer extends StatelessWidget {
  const ProfileHeaderShimmer({super.key, required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final baseColor = isDark
        ? const Color(0xFF141720)
        : const Color(0xFFE4E7EC);
    final highlightColor = isDark
        ? const Color(0xFF262C3A)
        : const Color(0xFFF2F4F7);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: c.border),
        ),
        child: Row(
          children: [
            Container(
              width: 56.r,
              height: 56.r,
              decoration: const BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 130.w,
                    height: 16.h,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Container(
                    width: 170.w,
                    height: 12.h,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(4.r),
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
}
