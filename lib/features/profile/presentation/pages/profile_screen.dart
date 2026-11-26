import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shimmer/shimmer.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/widgets/user_avatar.dart';
import 'package:roadik/features/explore/presentation/pages/live_business_profile_screen.dart';
import 'package:roadik/features/notifications/presentation/notification_badge_coordinator.dart';
import 'package:roadik/features/reels/presentation/pages/merchant_main_shell.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    if (AppPreferences().isLoggedIn) {
      try {
        context.read<ProfileCubit>().loadProfile();
      } catch (_) {}
      NotificationBadgeCoordinator.instance.refresh();
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.of(context).surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Text(
          AppStrings.logout.tr(context),
          style: TextStyle(color: AppColors.of(context).textPrimary, fontSize: 16.sp, fontWeight: FontWeight.bold),
        ),
        content: Text(
          AppStrings.confirmLogout.tr(context),
          style: TextStyle(color: AppColors.of(context).textSecondary, fontSize: 13.sp),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppStrings.cancel.tr(context), style: const TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AppStrings.logout.tr(context), style: const TextStyle(color: AppColors.roadikRed, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await AppPreferences().logout();
      if (mounted) {
        setState(() {});
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final isLoggedIn = AppPreferences().isLoggedIn;

    return Scaffold(
      backgroundColor: c.bg,
      appBar: MainAppbar(
        title: AppStrings.profile.tr(context),
        backBtn: Navigator.canPop(context),
        showBottomBorder: true,
        actions: [
          if (isLoggedIn)
            ValueListenableBuilder<int>(
              valueListenable:
                  NotificationBadgeCoordinator.instance.unreadCount,
              builder: (context, count, _) {
                return Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      icon: FaIcon(
                        FontAwesomeIcons.bell,
                        size: 18.sp,
                        color: c.textPrimary,
                      ),
                      tooltip: AppStrings.notifications.tr(context),
                      onPressed: () async {
                        await Navigator.pushNamed(
                            context, AppRoutes.notifications);
                        NotificationBadgeCoordinator.instance.refresh();
                      },
                    ),
                    if (count > 0)
                      Positioned(
                        top: 8.h,
                        right: 8.w,
                        child: Container(
                          padding: EdgeInsets.all(3.r),
                          decoration: const BoxDecoration(
                            color: AppColors.roadikRed,
                            shape: BoxShape.circle,
                          ),
                          constraints: BoxConstraints(
                            minWidth: 16.r,
                            minHeight: 16.r,
                          ),
                          child: Center(
                            child: Text(
                              count > 99 ? '99+' : '$count',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          children: [
            // 1. Profile Header Card (Guest vs Authenticated)
            if (!isLoggedIn)
              _buildGuestHeader(context, isDark)
            else
              _buildUserHeader(context, isDark),

            SizedBox(height: 16.h),

            // 2. Account & Activity Section (For logged-in users)
            if (isLoggedIn) ...[
              _buildSectionHeader(AppStrings.accountSettings.tr(context), isDark),
              SizedBox(height: 8.h),
              _buildTile(
                context,
                title: AppStrings.editProfileTitle.tr(context),
                icon: FontAwesomeIcons.userPen,
                isDark: isDark,
                onTap: () => Navigator.pushNamed(context, AppRoutes.editProfile),
              ),
              _buildTile(
                context,
                title: AppStrings.savedReels.tr(context),
                icon: FontAwesomeIcons.bookmark,
                isDark: isDark,
                onTap: () => Navigator.pushNamed(context, AppRoutes.savedReels),
              ),
              _buildTile(
                context,
                title: AppStrings.followingBusinesses.tr(context),
                icon: FontAwesomeIcons.store,
                isDark: isDark,
                onTap: () => Navigator.pushNamed(context, AppRoutes.followingBusinesses),
              ),
              SizedBox(height: 16.h),
            ],

            // 3. Merchant Options (Only for logged-in merchants)
            if (isLoggedIn && (AppPreferences().role == 'merchant' || AppPreferences().role == 'seller' || AppPreferences().isProvider || AppPreferences().hasBusinessProfile)) ...[
              _buildSectionHeader(AppStrings.businessManagement.tr(context), isDark),
              SizedBox(height: 8.h),
              _buildTile(
                context,
                title: AppStrings.dashboard.tr(context),
                icon: FontAwesomeIcons.chartLine,
                isDark: isDark,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MerchantMainShell(initialIndex: 0),
                  ),
                ),
              ),
              _buildTile(
                context,
                title: AppStrings.businessManagement.tr(context),
                icon: FontAwesomeIcons.store,
                isDark: isDark,
                onTap: () => Navigator.pushNamed(context, AppRoutes.businessManagement),
              ),
              SizedBox(height: 16.h),
            ],

            // 6. Logout Tile (If logged in)
            if (isLoggedIn) ...[
              SizedBox(height: 20.h),
              Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF141720) : Colors.white,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(
                    color: AppColors.roadikRed.withValues(alpha: 0.3),
                    width: 1.0,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(14.r),
                  child: ListTile(
                    contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 2.h),
                    leading: FaIcon(
                      FontAwesomeIcons.arrowRightFromBracket,
                      color: AppColors.roadikRed,
                      size: 18.sp,
                    ),
                    title: Text(
                      AppStrings.logout.tr(context),
                      style: TextStyle(
                        color: AppColors.roadikRed,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    trailing: Icon(
                      Directionality.of(context) == TextDirection.rtl
                          ? Icons.chevron_left_rounded
                          : Icons.chevron_right_rounded,
                      color: Colors.grey,
                      size: 18.sp,
                    ),
                    onTap: _handleLogout,
                  ),
                ),
              ),
            ],

            SizedBox(height: 24.h),
            Center(
              child: Text(
                'Roadik v1.0.0',
                style: TextStyle(
                  color: isDark ? Colors.white30 : Colors.black38,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SizedBox(height: 16.h),
          ],
        ),
      ),
    );
  }

  Widget _buildGuestHeader(BuildContext context, bool isDark) {
    final c = AppColors.of(context);
    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: c.border,
          width: 1.0,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 56.r,
                height: 56.r,
                decoration: BoxDecoration(
                  color: AppColors.roadikYellow.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.roadikYellow.withValues(alpha: 0.4),
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.person_outline_rounded,
                    color: AppColors.roadikYellow,
                    size: 28.r,
                  ),
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.roadikGuest.tr(context),
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: c.surfaceSecondary,
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        AppStrings.guestMode.tr(context),
                        style: TextStyle(
                          color: c.textSecondary,
                          fontSize: 10.5.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          Text(
            AppStrings.guestProfilePrompt.tr(context),
            style: TextStyle(
              color: c.textSecondary,
              fontSize: 12.sp,
              height: 1.4,
            ),
          ),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            height: 44.h,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.roadikYellow,
                foregroundColor: Colors.black,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              onPressed: () async {
                await Navigator.pushNamed(context, AppRoutes.login);
                if (mounted && context.mounted && AppPreferences().isLoggedIn) {
                  setState(() {});
                  context.read<ProfileCubit>().loadProfile();
                }
              },
              child: Text(
                AppStrings.loginOrRegister.tr(context),
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserHeader(BuildContext context, bool isDark) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final prefs = AppPreferences();
        String name = prefs.name ?? '';
        String email = prefs.email ?? '';
        String phone = prefs.phone ?? '';
        String? image = prefs.image;
        bool hasBusiness = prefs.role == 'merchant' || prefs.role == 'seller' || prefs.isProvider;

        if (state is ProfileLoading && name.isEmpty) {
          return _buildProfileHeaderShimmer(context, isDark);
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
            border: Border.all(
              color: c.border,
              width: 1.0,
            ),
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
                                name.isNotEmpty ? name : AppStrings.welcomeToRoadik.tr(context),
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
                              padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                              decoration: BoxDecoration(
                                color: hasBusiness
                                    ? const Color(0xFF10B981).withValues(alpha: 0.15)
                                    : AppColors.roadikYellow.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6.r),
                                border: Border.all(
                                  color: hasBusiness
                                      ? const Color(0xFF10B981).withValues(alpha: 0.4)
                                      : AppColors.roadikYellow.withValues(alpha: 0.4),
                                  width: 0.8,
                                ),
                              ),
                              child: Text(
                                hasBusiness
                                    ? 'نشاط تجاري موثق'
                                    : AppStrings.verifiedAccount.tr(context),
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
                          icon: Icon(Icons.storefront_outlined, size: 16.sp, color: Colors.black),
                          label: Text(
                            AppStrings.viewPublicProfile.tr(context),
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 12.5.sp,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.roadikYellow,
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
                        onPressed: () => Navigator.pushNamed(context, AppRoutes.editProfile),
                        child: Icon(Icons.edit_outlined, size: 18.sp, color: c.textPrimary),
                      ),
                    ),
                  ] else ...[
                    Expanded(
                      child: SizedBox(
                        height: 40.h,
                        child: OutlinedButton.icon(
                          icon: Icon(Icons.edit_outlined, size: 16.sp),
                          label: Text(
                            AppStrings.editProfileTitle.tr(context),
                            style: TextStyle(fontSize: 12.5.sp, fontWeight: FontWeight.bold),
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
                          onPressed: () => Navigator.pushNamed(context, AppRoutes.editProfile),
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

  Widget _buildSectionHeader(String title, bool isDark) {
    final c = AppColors.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
      child: Text(
        title,
        style: TextStyle(
          color: c.textSecondary,
          fontSize: 13.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildTile(
    BuildContext context, {
    required String title,
    String? subtitle,
    required dynamic icon,
    required bool isDark,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    final c = AppColors.of(context);
    return Container(
      margin: EdgeInsets.only(bottom: 6.h),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: c.border,
          width: 0.8,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12.r),
        child: ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 0.h),
          leading: icon is FaIconData
              ? FaIcon(
                  icon,
                  color: c.textSecondary,
                  size: 16.sp,
                )
              : Icon(
                  icon as IconData,
                  color: c.textSecondary,
                  size: 18.sp,
                ),
          title: Text(
            title,
            style: TextStyle(
              color: c.textPrimary,
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: subtitle != null
              ? Text(
                  subtitle,
                  style: TextStyle(
                    color: c.textSecondary,
                    fontSize: 11.sp,
                  ),
                )
              : null,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (trailing != null) ...[
                trailing,
                SizedBox(width: 6.w),
              ],
              Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_left_rounded
                    : Icons.chevron_right_rounded,
                color: c.textMuted,
                size: 18.sp,
              ),
            ],
          ),
          onTap: onTap,
        ),
      ),
    );
  }

  Widget _buildProfileHeaderShimmer(BuildContext context, bool isDark) {
    final c = AppColors.of(context);
    final baseColor =
        isDark ? const Color(0xFF141720) : const Color(0xFFE4E7EC);
    final highlightColor =
        isDark ? const Color(0xFF262C3A) : const Color(0xFFF2F4F7);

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
