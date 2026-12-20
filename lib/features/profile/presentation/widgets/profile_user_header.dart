import 'package:flutter/foundation.dart';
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
import 'package:roadik/features/chat/presentation/pages/live_seller_profile_screen.dart';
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Top Verified Status Badge Row (clean standalone row — leaves full width for Edit Profile below)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: hasBusiness
                        ? const Color(0xFF10B981).withValues(alpha: 0.15)
                        : (c.isDark ? AppColors.roadikYellow : AppColors.roadikRed)
                            .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6.r),
                    border: Border.all(
                      color: hasBusiness
                          ? const Color(0xFF10B981).withValues(alpha: 0.4)
                          : (c.isDark
                                  ? AppColors.roadikYellow
                                  : AppColors.roadikRed)
                              .withValues(alpha: 0.4),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        size: 12.sp,
                        color: hasBusiness
                            ? const Color(0xFF10B981)
                            : (c.isDark
                                  ? AppColors.roadikYellow
                                  : AppColors.roadikRed),
                      ),
                      SizedBox(width: 5.w),
                      Text(
                        hasBusiness
                            ? (Localizations.localeOf(context).languageCode ==
                                      'ar'
                                  ? 'حساب نشاط تجاري'
                                  : 'Business Account')
                            : AppStringsCatalog06.verifiedAccount.tr(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: hasBusiness
                              ? const Color(0xFF10B981)
                              : (c.isDark
                                    ? AppColors.roadikYellow
                                    : AppColors.roadikRed),
                          fontSize: 10.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 14.h),

              // 2. Main Avatar and User Details Row (Full Width for Name)
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: c.isDark ? AppColors.roadikYellow : AppColors.roadikRed,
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
                        Text(
                          name.isNotEmpty
                              ? name
                              : AppStringsCatalog06.welcomeToRoadik.tr(context),
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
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

              // 3. Dedicated Full-Width Edit Profile Button (never clipped on any screen)
              SizedBox(
                width: double.infinity,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10.r),
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.editProfile),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 9.h,
                      ),
                      decoration: BoxDecoration(
                        color: c.isDark
                            ? const Color(0xFF1E222D)
                            : const Color(0xFFEFF1F4),
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(
                          color: c.border.withValues(alpha: 0.8),
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.edit_outlined,
                            size: 14.sp,
                            color: c.isDark
                                ? AppColors.roadikYellow
                                : c.iconPrimary,
                          ),
                          SizedBox(width: 6.w),
                          Flexible(
                            child: Text(
                              AppStringsCatalog01.editProfileTitle.tr(context),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: c.isDark
                                    ? AppColors.roadikYellow
                                    : c.textPrimary,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              if (hasBusiness ||
                  (state is ProfileLoaded &&
                      (state.user.publicId?.trim().isNotEmpty ?? false))) ...[
                SizedBox(height: 10.h),
                SizedBox(
                  width: double.infinity,
                  height: 38.h,
                  child: ElevatedButton.icon(
                    icon: Icon(
                      hasBusiness
                          ? Icons.storefront_outlined
                          : Icons.person_outline_rounded,
                      size: 16.sp,
                      color: Colors.black,
                    ),
                    label: Text(
                      AppStringsCatalog11.viewPublicProfile.tr(context),
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 12.sp,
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
                    onPressed: () {
                      final ownPublicId = state is ProfileLoaded
                          ? state.user.publicId?.trim()
                          : null;
                      if (kDebugMode) {
                        final stateHasBusiness =
                            state is ProfileLoaded &&
                            state.user.hasBusinessProfile;
                        debugPrint(
                          '[TAP VIEW PUBLIC PROFILE] hasBusiness=$hasBusiness '
                          'ownPublicId=$ownPublicId '
                          'prefsRole=${prefs.role} prefsIsProvider=${prefs.isProvider} '
                          'prefsHasBusiness=${prefs.hasBusinessProfile} '
                          'profileStateHasBusiness=$stateHasBusiness',
                        );
                      }
                      if (hasBusiness) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LiveBusinessProfileScreen(
                              ownPublicId: ownPublicId,
                              ownDisplayName: name,
                            ),
                          ),
                        );
                      } else if (ownPublicId != null &&
                          ownPublicId.isNotEmpty) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LiveSellerProfileScreen(
                              publicId: ownPublicId,
                              name: name,
                              isOwnProfile: true,
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ],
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
