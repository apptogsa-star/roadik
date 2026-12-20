import 'package:flutter/foundation.dart';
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
import 'package:roadik/core/widgets/notification_bell_button.dart';
import 'package:roadik/features/auth/presentation/widgets/account_session_actions.dart';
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
    final prefs = AppPreferences();
    if (kDebugMode) {
      debugPrint(
        '[OPEN PROFILE SCREEN] isLoggedIn=${prefs.isLoggedIn} '
        'role=${prefs.role} hasBusinessProfile=${prefs.hasBusinessProfile} '
        'isProvider=${prefs.isProvider}',
      );
    }
    if (prefs.isLoggedIn) {
      try {
        context.read<ProfileCubit>().loadProfile();
      } catch (_) {}
      NotificationBadgeCoordinator.instance.refresh();
    }
  }

  void _refreshProfileState([VoidCallback? update]) =>
      setState(update ?? () {});

  Future<void> _handleLogout() =>
      AccountSessionActions.confirmAndLogout(context);

  Future<void> _handleDeleteAccount() =>
      AccountSessionActions.openDeleteAccountScreen(context);

  Widget _buildDestructiveAccountTile({
    required bool isDark,
    required FaIconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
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
            icon,
            color: AppColors.roadikRed,
            size: 18.sp,
          ),
          title: Text(
            title,
            style: TextStyle(
              color: AppColors.roadikRed,
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          trailing: Icon(
            Icons.chevron_right_rounded,
            color: Colors.grey,
            size: 18.sp,
          ),
          onTap: onTap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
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
            Padding(
              padding: EdgeInsetsDirectional.only(end: 10.w),
              child: Center(
                child: NotificationBellButton(
                  iconColor: c.textPrimary,
                ),
              ),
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
                title: isAr ? 'النشاط والمحتوى' : 'Activity & Content',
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
                  title: isAr
                      ? 'استفساراتي وطلباتي'
                      : 'My Inquiries & Requests',
                  icon: FontAwesomeIcons.comments,
                  isDark: isDark,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.myServiceRequests,
                  ),
                ),
              if (!hasBusiness)
                ProfileMenuTile(
                  title: isAr ? 'الخطة والحدود' : 'Plan & Limits',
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

              // 4. Support Section
              ProfileSectionHeader(
                title: isAr ? 'المساعدة والدعم' : 'Help & Support',
                isDark: isDark,
              ),
              SizedBox(height: 8.h),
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
                onTap: () {
                  if (kDebugMode) {
                    final prefs = AppPreferences();
                    debugPrint(
                      '[TAP DASHBOARD - PROFILE] hasBusiness=$hasBusiness '
                      'role=${prefs.role} hasBusinessProfile=${prefs.hasBusinessProfile} '
                      'isProvider=${prefs.isProvider}',
                    );
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MerchantMainShell(initialIndex: 0),
                    ),
                  );
                },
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

            // 4. Logout & Delete Account Tiles (If logged in)
            if (isLoggedIn) ...[
              SizedBox(height: 20.h),
              _buildDestructiveAccountTile(
                isDark: isDark,
                icon: FontAwesomeIcons.arrowRightFromBracket,
                title: AppStringsCatalog01.logout.tr(context),
                onTap: _handleLogout,
              ),
              if (AccountSessionActions.canDeleteCurrentAccount(
                userType: profileState is ProfileLoaded
                    ? profileState.user.role
                    : null,
              )) ...[
                SizedBox(height: 10.h),
                _buildDestructiveAccountTile(
                  isDark: isDark,
                  icon: FontAwesomeIcons.trashCan,
                  title: AppStringsCatalog02.deleteAccount.tr(context),
                  onTap: _handleDeleteAccount,
                ),
              ],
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
