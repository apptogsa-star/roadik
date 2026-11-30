import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/features/notifications/presentation/notification_badge_coordinator.dart';
import 'package:roadik/features/reels/presentation/pages/merchant_main_shell.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import '../widgets/profile_guest_header.dart';
import '../widgets/profile_menu_widgets.dart';
import '../widgets/profile_user_header.dart';
import '../widgets/start_business_banner.dart';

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

  void _refreshProfileState([VoidCallback? update]) =>
      setState(update ?? () {});

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.of(context).surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          AppStringsCatalog01.logout.tr(context),
          style: TextStyle(
            color: AppColors.of(context).textPrimary,
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          AppStringsCatalog01.confirmLogout.tr(context),
          style: TextStyle(
            color: AppColors.of(context).textSecondary,
            fontSize: 13.sp,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              AppStringsCatalog02.cancel.tr(context),
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              AppStringsCatalog01.logout.tr(context),
              style: const TextStyle(
                color: AppColors.roadikRed,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await AppPreferences().logout();
      if (mounted) {
        _refreshProfileState();
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final isLoggedIn = AppPreferences().isLoggedIn;
    final profileState = context.watch<ProfileCubit>().state;
    final hasBusiness = isLoggedIn &&
        (AppPreferences().role == 'merchant' ||
            AppPreferences().role == 'seller' ||
            AppPreferences().isProvider ||
            AppPreferences().hasBusinessProfile ||
            (profileState is ProfileLoaded &&
                profileState.user.hasBusinessProfile));

    return Scaffold(
      backgroundColor: c.bg,
      appBar: MainAppbar(
        title: AppStringsCatalog01.profile.tr(context),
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
                      tooltip: AppStringsCatalog07.notifications.tr(context),
                      onPressed: () async {
                        await Navigator.pushNamed(
                          context,
                          AppRoutes.notifications,
                        );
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
              ProfileGuestHeader(
                isDark: isDark,
                onStateRefresh: () => _refreshProfileState(),
              )
            else
              ProfileUserHeader(isDark: isDark),

            SizedBox(height: 16.h),

            // 2. Start a Business Banner (For logged-in individual users without a business)
            if (isLoggedIn && !hasBusiness) ...[
              StartBusinessBanner(
                onTap: () async {
                  await Navigator.pushNamed(
                    context,
                    AppRoutes.createBusinessProfile,
                  );
                  if (!mounted) return;
                  try {
                    await this.context.read<ProfileCubit>().loadProfile();
                  } catch (_) {}
                  if (mounted) _refreshProfileState();
                },
              ),
              SizedBox(height: 16.h),
            ],

            // 3. Activity & Listings Section (For logged-in users)
            if (isLoggedIn) ...[
              ProfileSectionHeader(
                title: 'النشاط والمحتوى',
                isDark: isDark,
              ),
              SizedBox(height: 8.h),
              if (!hasBusiness)
                ProfileMenuTile(
                  title: AppStringsCatalog02.myReels.tr(context),
                  icon: FontAwesomeIcons.video,
                  isDark: isDark,
                  onTap: () => Navigator.pushNamed(context, AppRoutes.myReels),
                ),
              if (!hasBusiness)
                ProfileMenuTile(
                  title: 'استفساراتي وطلباتي',
                  icon: FontAwesomeIcons.comments,
                  isDark: isDark,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.myServiceRequests,
                  ),
                ),
              if (!hasBusiness)
                ProfileMenuTile(
                  title: 'الخطة والحدود',
                  icon: FontAwesomeIcons.chartPie,
                  isDark: isDark,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.planAndLimits,
                  ),
                ),
              ProfileMenuTile(
                title: AppStringsCatalog09.savedReels.tr(context),
                icon: FontAwesomeIcons.bookmark,
                isDark: isDark,
                onTap: () => Navigator.pushNamed(context, AppRoutes.savedReels),
              ),
              ProfileMenuTile(
                title: AppStringsCatalog07.followingBusinesses.tr(context),
                icon: FontAwesomeIcons.store,
                isDark: isDark,
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.followingBusinesses),
              ),
              SizedBox(height: 16.h),

              // 4. Account Settings & Support Section
              ProfileSectionHeader(
                title: AppStringsCatalog09.accountSettings.tr(context),
                isDark: isDark,
              ),
              SizedBox(height: 8.h),
              ProfileMenuTile(
                title: AppStringsCatalog01.editProfileTitle.tr(context),
                icon: FontAwesomeIcons.userPen,
                isDark: isDark,
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.editProfile),
              ),
              ProfileMenuTile(
                title: AppStringsCatalog10.supportCenterTitle.tr(context),
                icon: FontAwesomeIcons.headset,
                isDark: isDark,
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.supportCenter),
              ),
              SizedBox(height: 16.h),
            ],

            // 4. Merchant Options (Only for logged-in merchants)
            if (isLoggedIn && hasBusiness) ...[
              ProfileSectionHeader(
                title: AppStringsCatalog08.businessManagement.tr(context),
                isDark: isDark,
              ),
              SizedBox(height: 8.h),
              ProfileMenuTile(
                title: AppStringsCatalog01.dashboard.tr(context),
                icon: FontAwesomeIcons.chartLine,
                isDark: isDark,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MerchantMainShell(initialIndex: 0),
                  ),
                ),
              ),
              ProfileMenuTile(
                title: AppStringsCatalog08.businessManagement.tr(context),
                icon: FontAwesomeIcons.store,
                isDark: isDark,
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.businessManagement),
              ),
              SizedBox(height: 16.h),
            ],

            // 4. Logout Tile (If logged in)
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
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 2.h,
                    ),
                    leading: FaIcon(
                      FontAwesomeIcons.arrowRightFromBracket,
                      color: AppColors.roadikRed,
                      size: 18.sp,
                    ),
                    title: Text(
                      AppStringsCatalog01.logout.tr(context),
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
}
