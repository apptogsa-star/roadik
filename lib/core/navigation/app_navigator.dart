import 'package:flutter/material.dart';

import '../../config/routes/app_routes.dart';

class AppNavigator {
  AppNavigator._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static void goToLogin() {
    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      return;
    }

    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }

  static bool openDeepLink(Map<String, dynamic> deepLink) {
    final navigator = navigatorKey.currentState;
    if (navigator == null ||
        (deepLink['type'] != null && deepLink['type'] != 'screen')) {
      return false;
    }

    final screen = deepLink['screen']?.toString();
    final rawParams = deepLink['params'];
    final params = rawParams is Map
        ? Map<String, dynamic>.from(rawParams)
        : <String, dynamic>{};
    final reference = params['reference']?.toString();

    if (screen == 'chat' && (reference?.isNotEmpty ?? false)) {
      navigator.pushNamedAndRemoveUntil(AppRoutes.main, (route) => false);
      navigator.pushNamed(
        AppRoutes.chatDetail,
        arguments: {'reference': reference},
      );
      return true;
    }

    if (screen == 'portal_lead' && (reference?.isNotEmpty ?? false)) {
      navigator.pushNamedAndRemoveUntil(AppRoutes.main, (route) => false);
      navigator.pushNamed(AppRoutes.leads, arguments: params);
      return true;
    }

    if (screen == 'support_ticket' || screen == 'support') {
      navigator.pushNamedAndRemoveUntil(AppRoutes.main, (route) => false);
      navigator.pushNamed(AppRoutes.supportCenter, arguments: params);
      return true;
    }

    if (screen == 'billing_subscription') {
      navigator.pushNamedAndRemoveUntil(AppRoutes.main, (route) => false);
      navigator.pushNamed(AppRoutes.planAndLimits, arguments: params);
      return true;
    }

    if (screen == 'business_verification') {
      navigator.pushNamedAndRemoveUntil(AppRoutes.main, (route) => false);
      navigator.pushNamed(AppRoutes.businessVerification, arguments: params);
      return true;
    }

    if (screen == 'notifications') {
      navigator.pushNamed(AppRoutes.notifications);
      return true;
    }

    return false;
  }
}
