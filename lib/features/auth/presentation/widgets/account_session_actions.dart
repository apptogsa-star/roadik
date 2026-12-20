import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/navigation/app_navigator.dart';
import 'package:roadik/core/network/fcm_service.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:roadik/features/chat/presentation/chat_badge_coordinator.dart';
import 'package:roadik/features/notifications/presentation/notification_badge_coordinator.dart';
import 'package:roadik/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:roadik/injection_container.dart';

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

  /// Account deletion is visible ONLY for authenticated `client` accounts
  /// (hidden for guests and non-client account types).
  static bool canDeleteCurrentAccount({String? userType}) {
    final prefs = AppPreferences();
    if (!prefs.isLoggedIn) return false;
    final effectiveType =
        (userType?.trim().isNotEmpty == true ? userType! : prefs.role)
            .trim()
            .toLowerCase();
    return effectiveType == 'client';
  }

  static Future<void> openDeleteAccountScreen(BuildContext context) async {
    if (!AppPreferences().isLoggedIn) {
      await Navigator.of(context).pushNamed(AppRoutes.login);
      return;
    }
    await Navigator.of(context).pushNamed(AppRoutes.deleteAccount);
  }

  /// Clears expired session on `401` and navigates to Login.
  static Future<void> clearExpiredSessionToLogin(BuildContext context) async {
    final AuthCubit? authCubit = _maybeRead<AuthCubit>(context);
    final ProfileCubit? profileCubit = _maybeRead<ProfileCubit>(context);
    final NavigatorState? capturedRootNav =
        AppNavigator.navigatorKey.currentState ??
        Navigator.maybeOf(context, rootNavigator: true);

    await performSessionExit(
      authCubit: authCubit,
      profileCubit: profileCubit,
      wipeAllCaches: false,
    );

    final NavigatorState? nav =
        AppNavigator.navigatorKey.currentState ??
        (capturedRootNav != null && capturedRootNav.mounted
            ? capturedRootNav
            : null);
    nav?.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }

  /// Mandatory local cleanup after confirmed server account deletion
  /// (`DELETE /account` -> `deleted: true`), followed by navigating to the
  /// public Guest Shell (Home) without calling `GET /auth/me`.
  static Future<void> completeAccountDeletionExit(
    BuildContext context, {
    required String successMessage,
  }) async {
    final AuthCubit? authCubit = _maybeRead<AuthCubit>(context);
    final ProfileCubit? profileCubit = _maybeRead<ProfileCubit>(context);
    final NavigatorState? capturedRootNav =
        AppNavigator.navigatorKey.currentState ??
        Navigator.maybeOf(context, rootNavigator: true);

    if (authCubit != null) {
      await authCubit.completeDeletedAccountCleanup();
    } else {
      try {
        if (sl.isRegistered<FcmService>()) {
          await sl<FcmService>()
              .unregisterOnLogout()
              .timeout(const Duration(seconds: 2));
        }
      } catch (_) {}
      try {
        await GoogleSignIn.instance
            .signOut()
            .timeout(const Duration(seconds: 2));
      } catch (_) {}
      await AppPreferences().clearLocalAccountAndCaches();
      await AppPreferences().setGuestMode(true);
      AppBootstrapService.instance.homePayload = null;
      NotificationBadgeCoordinator.instance.markAllRead();
      ChatBadgeCoordinator.instance.markAllRead();
    }
    try {
      profileCubit?.resetSession();
    } catch (_) {}

    final NavigatorState? nav =
        AppNavigator.navigatorKey.currentState ??
        (capturedRootNav != null && capturedRootNav.mounted
            ? capturedRootNav
            : null);
    nav?.pushNamedAndRemoveUntil(AppRoutes.main, (route) => false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final targetCtx = AppNavigator.navigatorKey.currentContext;
      if (targetCtx != null && targetCtx.mounted) {
        AppToast.showSuccess(targetCtx, successMessage);
      }
    });
  }

  static Future<void> confirmAndDeleteLocalAccount(BuildContext context) =>
      openDeleteAccountScreen(context);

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
