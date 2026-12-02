import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/navigation/app_navigator.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:roadik/features/chat/presentation/chat_badge_coordinator.dart';
import 'package:roadik/features/notifications/presentation/notification_badge_coordinator.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_cubit.dart';

/// Unified confirmation & session-termination actions shared by the Drawer,
/// Profile screen, and More screen so logout and local account removal never
/// fail on unmounted drawer contexts or leave stale in-memory state behind.
class AccountSessionActions {
  AccountSessionActions._();

  static Future<void> confirmAndLogout(
    BuildContext context, {
    bool closeDrawerFirst = false,
  }) {
    return _confirmAndExitSession(
      context,
      closeDrawerFirst: closeDrawerFirst,
      wipeAllCaches: false,
      title: AppStringsCatalog01.logout.tr(context),
      message: AppStringsCatalog01.confirmLogout.tr(context),
      confirmLabel: AppStringsCatalog01.logout.tr(context),
    );
  }

  static Future<void> confirmAndDeleteLocalAccount(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return _confirmAndExitSession(
      context,
      closeDrawerFirst: false,
      wipeAllCaches: true,
      title: isAr ? 'حذف حسابي' : 'Delete My Account',
      message: isAr
          ? 'سيتم مسح التوكن وبيانات الجلسة والكاش المحلي على هذا الجهاز وتحويلك إلى صفحة تسجيل الدخول وإنشاء الحساب.'
          : 'Your token, session data, and local caches on this device will be cleared and you will return to the sign-in screen.',
      confirmLabel: isAr ? 'حذف حسابي' : 'Delete Account',
    );
  }

  static Future<void> _confirmAndExitSession(
    BuildContext context, {
    required bool closeDrawerFirst,
    required bool wipeAllCaches,
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final AuthCubit? authCubit = _maybeRead<AuthCubit>(context);
    final ProfileCubit? profileCubit = _maybeRead<ProfileCubit>(context);
    final NavigatorState? capturedRootNav =
        AppNavigator.navigatorKey.currentState ??
        Navigator.maybeOf(context, rootNavigator: true);

    if (closeDrawerFirst) {
      Navigator.maybeOf(context)?.pop();
    }

    final BuildContext? dialogContext =
        AppNavigator.navigatorKey.currentContext ??
        capturedRootNav?.context ??
        (context.mounted ? context : null);
    if (dialogContext == null || !dialogContext.mounted) return;

    final c = AppColors.of(dialogContext);
    final confirmed = await showDialog<bool>(
      context: dialogContext,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: c.textPrimary,
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          message,
          style: TextStyle(
            color: c.textSecondary,
            fontSize: 13.sp,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              AppStringsCatalog02.cancel.tr(dialogContext),
              style: TextStyle(color: c.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.roadikRed,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              confirmLabel,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await performSessionExit(
      authCubit: authCubit,
      profileCubit: profileCubit,
      wipeAllCaches: wipeAllCaches,
    );

    final NavigatorState? nav =
        AppNavigator.navigatorKey.currentState ??
        (capturedRootNav != null && capturedRootNav.mounted
            ? capturedRootNav
            : null);
    nav?.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }

  /// Terminates the active session cleanly (with or without AuthCubit in tree)
  /// and resets all in-memory user/badge state.
  static Future<void> performSessionExit({
    AuthCubit? authCubit,
    ProfileCubit? profileCubit,
    required bool wipeAllCaches,
  }) async {
    if (authCubit != null) {
      if (wipeAllCaches) {
        await authCubit.deleteLocalAccount();
      } else {
        await authCubit.logout();
      }
    } else {
      try {
        await GoogleSignIn.instance
            .signOut()
            .timeout(const Duration(seconds: 2));
      } catch (_) {}
      if (wipeAllCaches) {
        await AppPreferences().clearLocalAccountAndCaches();
        AppBootstrapService.instance.homePayload = null;
      } else {
        await AppPreferences().clearAuthSession();
        await AppPreferences().setGuestMode(false);
      }
      NotificationBadgeCoordinator.instance.markAllRead();
      ChatBadgeCoordinator.instance.markAllRead();
    }
    try {
      profileCubit?.resetSession();
    } catch (_) {}
  }

  static T? _maybeRead<T>(BuildContext context) {
    try {
      return context.read<T>();
    } catch (_) {
      return null;
    }
  }
}
