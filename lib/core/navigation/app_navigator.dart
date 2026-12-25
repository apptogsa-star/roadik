import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/routes/app_routes.dart';
import '../../config/shared_preference/shared_preference.dart';
import '../app_config/app_bootstrap_service.dart';
import '../constants/end_points.dart';
import '../localization/app_localizations.dart';
import '../utils/app_strings.dart';
import '../../features/main_screen/presentation/pages/main_screen.dart';
import '../../features/reels/data/feed_contract.dart';
import '../../features/reels/presentation/pages/reels_screen.dart';

class AppNavigator {
  AppNavigator._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static final RouteObserver<ModalRoute<void>> routeObserver =
      RouteObserver<ModalRoute<void>>();

  /// Optional external URL launcher override used in tests for web-backed
  /// deep links (`blog`, `blog_post`, `cms_page`).
  @visibleForTesting
  static Future<bool> Function(Uri uri)? externalUrlLauncher;

  static Map<String, dynamic>? _pendingDeepLinkAfterLogin;

  static bool get hasPendingDeepLinkAfterLogin =>
      _pendingDeepLinkAfterLogin != null;

  static void clearPendingDeepLinkAfterLogin() {
    _pendingDeepLinkAfterLogin = null;
  }

  /// Resumes a protected deep link captured before login once authentication succeeds.
  static bool consumePendingDeepLinkAfterLogin({BuildContext? context}) {
    final pending = _pendingDeepLinkAfterLogin;
    if (pending == null) return false;
    _pendingDeepLinkAfterLogin = null;
    return openDeepLink(pending, context: context, replaceRoot: false);
  }

  static const Set<String> _authRequiredScreens = {
    'workspace',
    'settings',
    'notifications',
    'notification_preferences',
    'saved_reels',
    'following',
    'portal_reels',
    'portal_reel',
    'reel_create',
    'reel_edit',
    'billing_reel_boost',
    'business_portal_profile',
    'business_portal_create',
    'create_business',
    'business_publish',
    'business_branches',
    'business_verification',
    'business_portal_leads',
    'seller_portal_leads',
    'portal_lead',
    'chat',
    'support',
    'support_create',
    'support_ticket',
    'billing_subscription',
    'billing_checkout',
    'billing_manual_pay',
  };

  static void goToLogin() {
    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      return;
    }

    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }

  /// Unified deep link router shared by Home/Slider, Notifications Inbox, and FCM Push.
  ///
  /// Returns `true` when the deep link matched a supported screen and navigation
  /// (or an intentional same-screen no-op like `notifications` inside Inbox) was handled.
  static bool openDeepLink(
    Map<String, dynamic>? deepLink, {
    BuildContext? context,
    bool replaceRoot = true,
    bool allowNotificationsRoute = true,
  }) {
    if (deepLink == null || deepLink['type']?.toString() != 'screen') {
      return false;
    }

    final navigator = context != null
        ? Navigator.maybeOf(context)
        : navigatorKey.currentState;
    if (navigator == null) {
      return false;
    }

    final screen = deepLink['screen']?.toString().trim();
    if (screen == null || screen.isEmpty) {
      return false;
    }

    final rawParams = deepLink['params'];
    final params = rawParams is Map
        ? Map<String, dynamic>.from(rawParams)
        : <String, dynamic>{};
    final switcher = context != null ? MainTabSwitcher.of(context) : null;

    if (_authRequiredScreens.contains(screen) && !AppPreferences().isLoggedIn) {
      _pendingDeepLinkAfterLogin = Map<String, dynamic>.from(deepLink);
      navigator.pushNamed(AppRoutes.login);
      return true;
    }

    void pushRoute(String routeName, {Object? arguments}) {
      if (replaceRoot) {
        navigator.pushNamedAndRemoveUntil(AppRoutes.main, (route) => false);
      }
      navigator.pushNamed(routeName, arguments: arguments);
    }

    void openMainTab(Map<String, dynamic> mainArgs) {
      if (replaceRoot) {
        navigator.pushNamedAndRemoveUntil(
          AppRoutes.main,
          (route) => false,
          arguments: mainArgs,
        );
      } else {
        navigator.pushNamed(AppRoutes.main, arguments: mainArgs);
      }
    }

    void launchExternalUri(Uri uri) {
      final launcher = externalUrlLauncher;
      if (launcher != null) {
        launcher(uri);
      } else {
        launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }

    void launchWebPath(String path) {
      final origin = Uri.parse(AppEndPoints.baseUrl).origin;
      launchExternalUri(Uri.parse('$origin$path'));
    }

    switch (screen) {
      case 'home':
        if (switcher != null) {
          switcher.switchToTab(0);
        } else {
          openMainTab({'initialIndex': 0});
        }
        return true;

      case 'explore':
        final focus =
            params['focus']?.toString() ??
            (params['tab']?.toString() == 'businesses' ? 'businesses' : 'all');
        final category = _nonEmpty(params['category']);
        final make = _nonEmpty(params['make']);
        final intent = _nonEmpty(params['intent']);
        final search = _nonEmpty(params['search']);
        if (switcher != null) {
          switcher.switchToTab(
            1,
            focus: focus,
            categorySlug: category,
            vehicleMake: make,
            intent: intent,
            search: search,
          );
        } else if (replaceRoot) {
          openMainTab({
            'initialIndex': 1,
            'initialExploreFocus': focus,
            if (category != null) 'initialExploreCategory': category,
            if (make != null) 'initialExploreVehicleMake': make,
            if (intent != null) 'initialExploreIntent': intent,
            if (search != null) 'initialExploreSearch': search,
          });
        } else {
          navigator.pushNamed(
            AppRoutes.categoryScreen,
            arguments: {
              'initialExploreFocus': focus,
              if (category != null) 'category_slug': category,
              if (make != null) 'make': make,
              if (intent != null) 'intent': intent,
              if (search != null) 'search': search,
            },
          );
        }
        return true;

      case 'feed':
        final reelSlug = _nonEmpty(
          params['reel'] ?? params['reel_slug'] ?? params['slug'],
        );
        final businessSlug = _nonEmpty(
          params['business'] ?? params['business_slug'],
        );
        final sellerPublicId = _nonEmpty(
          params['seller'] ?? params['seller_public_id'],
        );
        if (businessSlug != null || sellerPublicId != null) {
          navigator.push(
            MaterialPageRoute(
              builder: (_) => ReelsScreen(
                initialReelSlug: reelSlug,
                initialFilters: FeedQuery(
                  business: businessSlug,
                  seller: sellerPublicId,
                ),
                scopeTitle: _nonEmpty(params['title'] ?? params['name']),
              ),
            ),
          );
          return true;
        }
        if (switcher != null) {
          switcher.switchToTab(3, reelSlug: reelSlug);
        } else {
          openMainTab({
            'initialIndex': 3,
            if (reelSlug != null) 'initialReelSlug': reelSlug,
          });
        }
        return true;

      case 'map':
        final near =
            params['near'] == true ||
            params['near']?.toString() == '1' ||
            params['near']?.toString() == 'true';
        if (switcher != null) {
          switcher.switchToTab(4, mapNear: near);
        } else {
          openMainTab({
            'initialIndex': 4,
            if (near) 'initialMapNear': true,
          });
        }
        return true;

      case 'business':
        final slug = _nonEmpty(params['slug']);
        final publicId = _nonEmpty(params['public_id'] ?? params['id'] ?? slug);
        if (slug == null && publicId == null) return false;
        final fallbackName = context != null
            ? AppStringsCatalog10.businessActivity.tr(context)
            : AppStringsCatalog10.businessActivity;
        pushRoute(
          AppRoutes.sellerProfile,
          arguments: {
            'public_id': publicId ?? '',
            'name':
                params['name'] ??
                params['seller_name'] ??
                slug ??
                fallbackName,
            'category':
                params['category'] ??
                params['category_name'] ??
                params['business_type'],
            'city': params['city'],
            'rating': params['rating']?.toString(),
            'reviews': params['reviews']?.toString(),
            'is_verified':
                params['is_verified'] == true || params['verified'] == true,
            'phone_url': params['phone_url']?.toString(),
            'is_demo': params['is_demo'] == true,
            if (slug != null) 'business_slug': slug,
          },
        );
        return true;

      case 'seller':
        final publicId = _nonEmpty(
          params['public_id'] ?? params['seller'] ?? params['id'],
        );
        if (publicId == null) return false;
        pushRoute(
          AppRoutes.sellerProfile,
          arguments: {'public_id': publicId, 'name': params['name']},
        );
        return true;

      case 'workspace':
        pushRoute(AppRoutes.profile, arguments: params);
        return true;

      case 'settings':
        pushRoute(AppRoutes.editProfile, arguments: params);
        return true;

      case 'notifications':
        if (allowNotificationsRoute) {
          pushRoute(AppRoutes.notifications);
        }
        return true;

      case 'notification_preferences':
        pushRoute(
          AppRoutes.notifications,
          arguments: const {'open_preferences': true},
        );
        return true;

      case 'saved_reels':
        pushRoute(AppRoutes.savedReels, arguments: params);
        return true;

      case 'following':
        pushRoute(AppRoutes.followingBusinesses, arguments: params);
        return true;

      case 'portal_reels':
      case 'portal_reel':
        pushRoute(AppRoutes.myReels, arguments: params);
        return true;

      case 'reel_create':
        final intent = _nonEmpty(params['intent']);
        final category = _nonEmpty(params['category']);
        final make = _nonEmpty(params['make']);
        pushRoute(
          AppRoutes.reelPublish,
          arguments: {
            if (intent != null) 'intent': intent,
            if (category != null) 'category': category,
            if (make != null) 'make': make,
          },
        );
        return true;

      case 'reel_edit':
        final slug = _nonEmpty(params['slug'] ?? params['reel_id'] ?? params['id']);
        if (slug == null) return false;
        pushRoute(AppRoutes.reelPublish, arguments: {'reel_id': slug});
        return true;

      case 'billing_reel_boost':
        if (!AppBootstrapService.instance.isInAppBillingCheckoutEnabled) {
          pushRoute(AppRoutes.planAndLimits, arguments: params);
          return true;
        }
        final reel = _nonEmpty(params['reel'] ?? params['reel_id']);
        pushRoute(
          AppRoutes.plansAndPricing,
          arguments: {if (reel != null) 'reel_id': reel},
        );
        return true;

      case 'business_portal_profile':
      case 'business_publish':
        final mode = _nonEmpty(params['mode']);
        pushRoute(
          AppRoutes.businessManagement,
          arguments: {
            'tab': 0,
            if (mode != null) 'mode': mode,
            if (screen == 'business_publish') 'action': 'publish',
          },
        );
        return true;

      case 'business_portal_create':
      case 'create_business':
        pushRoute(AppRoutes.createBusinessProfile, arguments: params);
        return true;

      case 'business_branches':
        pushRoute(AppRoutes.businessManagement, arguments: const {'tab': 1});
        return true;

      case 'business_verification':
        pushRoute(AppRoutes.businessVerification, arguments: params);
        return true;

      case 'business_portal_leads':
      case 'seller_portal_leads':
      case 'portal_lead':
        pushRoute(AppRoutes.leads, arguments: params);
        return true;

      case 'chat':
        final reference = _nonEmpty(
          params['reference'] ?? params['lead_reference'],
        );
        if (reference == null) return false;
        pushRoute(AppRoutes.chatDetail, arguments: {'reference': reference});
        return true;

      case 'support':
        pushRoute(AppRoutes.supportCenter, arguments: params);
        return true;

      case 'support_create':
        pushRoute(AppRoutes.newSupportRequest, arguments: params);
        return true;

      case 'support_ticket':
        final reference = _nonEmpty(
          params['reference'] ?? params['ticket_reference'],
        );
        if (reference != null) {
          pushRoute(AppRoutes.supportTicketDetail, arguments: reference);
        } else {
          pushRoute(AppRoutes.supportCenter, arguments: params);
        }
        return true;

      case 'billing_plans':
        pushRoute(
          AppBootstrapService.instance.isInAppBillingCheckoutEnabled
              ? AppRoutes.plansAndPricing
              : AppRoutes.planAndLimits,
          arguments: params,
        );
        return true;

      case 'billing_subscription':
        pushRoute(AppRoutes.planAndLimits, arguments: params);
        return true;

      case 'billing_checkout':
        if (!AppBootstrapService.instance.isInAppBillingCheckoutEnabled) {
          pushRoute(AppRoutes.planAndLimits, arguments: params);
          return true;
        }
        if (AppBootstrapService.instance.isWebBillingMode) {
          final webUri = AppBootstrapService.instance.billingPayWebUri;
          if (webUri != null) {
            launchExternalUri(webUri);
            return true;
          }
          pushRoute(AppRoutes.planAndLimits, arguments: params);
          return true;
        }
        final plan = _nonEmpty(params['plan'] ?? params['plan_slug']);
        pushRoute(
          AppRoutes.plansAndPricing,
          arguments: {if (plan != null) 'plan': plan},
        );
        return true;

      case 'billing_manual_pay':
        if (!AppBootstrapService.instance.isInAppBillingCheckoutEnabled) {
          pushRoute(AppRoutes.planAndLimits, arguments: params);
          return true;
        }
        if (AppBootstrapService.instance.isWebBillingMode) {
          final webUri = AppBootstrapService.instance.billingPayWebUri;
          if (webUri != null) {
            launchExternalUri(webUri);
            return true;
          }
          pushRoute(AppRoutes.planAndLimits, arguments: params);
          return true;
        }
        final rawPaymentId = params['payment_id'] ?? params['id'];
        final paymentId = rawPaymentId is int
            ? rawPaymentId
            : int.tryParse(rawPaymentId?.toString().trim() ?? '');
        if (paymentId == null) return false;
        pushRoute(
          AppRoutes.billingManualPay,
          arguments: {
            'payment_id': paymentId,
            if (params['review_status'] != null)
              'review_status': params['review_status'],
          },
        );
        return true;

      case 'legal':
        final page = _nonEmpty(params['page'])?.toLowerCase();
        if (page == 'terms') {
          pushRoute(AppRoutes.termsOfUse);
          return true;
        }
        if (page == 'privacy' || page == null) {
          pushRoute(AppRoutes.privacyPolicy);
          return true;
        }
        return false;

      case 'contact':
        pushRoute(AppRoutes.contactUs);
        return true;

      case 'blog':
        launchWebPath('/blogs');
        return true;

      case 'blog_post':
        final slug = _nonEmpty(params['slug']);
        if (slug == null) return false;
        launchWebPath('/blogs/${Uri.encodeComponent(slug)}');
        return true;

      case 'cms_page':
        final slug = _nonEmpty(params['slug']);
        if (slug == null) return false;
        launchWebPath('/page/${Uri.encodeComponent(slug)}');
        return true;

      default:
        // Unknown or unimplemented screens (e.g. review_invite) are safe no-ops.
        return false;
    }
  }

  static String? _nonEmpty(dynamic value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }
}
