import 'package:roadik/core/app_config/app_bootstrap_service.dart';

import 'app_routes.dart';
import 'app_routes_dependencies.dart';

class CatalogRouteBuilder {
  static Route<dynamic>? build(RouteSettings setting) {
    switch (setting.name) {
      case AppRoutes.search:
        return MaterialPageRoute(builder: (_) => const SearchScreen());

      case AppRoutes.productDetails:
        final productId = setting.arguments as String;
        return MaterialPageRoute(
          builder: (_) => BlocProvider<ProductDetailsCubit>(
            create: (_) => sl<ProductDetailsCubit>(),
            child: ProductDetailsScreen(productId: productId),
          ),
        );

      case AppRoutes.faqs:
        return MaterialPageRoute(builder: (_) => const FAQScreen());

      case AppRoutes.storeDetails:
        final storeId = setting.arguments as String;
        return MaterialPageRoute(
          builder: (_) => StoreDetailsScreen(storeId: storeId),
        );

      case AppRoutes.reelPublish:
        final args = setting.arguments is Map
            ? Map<String, dynamic>.from(setting.arguments as Map)
            : const <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) => AppPreferences().isLoggedIn
              ? LiveReelAuthoringScreen(
                  reelId: (args['reel_id'] ?? args['slug'])?.toString(),
                  initialIntent: args['intent']?.toString(),
                  initialCategory: args['category']?.toString(),
                  initialMake: args['make']?.toString(),
                )
              : const LoginScreen(),
        );

      case AppRoutes.planAndLimits:
        return MaterialPageRoute(
          builder: (_) =>
              const LiveBillingScreen(initialTab: LiveBillingTab.subscription),
        );

      case AppRoutes.paymentHistory:
        return MaterialPageRoute(builder: (_) => const PaymentHistoryScreen());

      case AppRoutes.plansAndPricing:
        if (!AppBootstrapService.instance.isInAppBillingCheckoutEnabled) {
          return MaterialPageRoute(
            builder: (_) => const LiveBillingScreen(
              initialTab: LiveBillingTab.subscription,
            ),
          );
        }
        final billingArgs = setting.arguments is Map
            ? Map<String, dynamic>.from(setting.arguments as Map)
            : const <String, dynamic>{};
        final reelId = billingArgs['reel_id']?.toString();
        final planSlug = billingArgs['plan']?.toString();
        return MaterialPageRoute(
          builder: (_) => LiveBillingScreen(
            reelId: reelId,
            initialPlanSlug: planSlug,
            initialTab: reelId == null
                ? LiveBillingTab.plans
                : LiveBillingTab.reelBoost,
          ),
        );

      case AppRoutes.billingManualPay:
        if (!AppBootstrapService.instance.isInAppBillingCheckoutEnabled ||
            AppBootstrapService.instance.isWebBillingMode) {
          return MaterialPageRoute(
            builder: (_) => AppPreferences().isLoggedIn
                ? const LiveBillingScreen(
                    initialTab: LiveBillingTab.payments,
                  )
                : const LoginScreen(),
          );
        }
        final rawArgs = setting.arguments;
        int? paymentId;
        String? amountFormatted;
        if (rawArgs is int) {
          paymentId = rawArgs;
        } else if (rawArgs is String) {
          paymentId = int.tryParse(rawArgs.trim());
        } else if (rawArgs is Map) {
          final map = Map<String, dynamic>.from(rawArgs);
          final rawId = map['payment_id'] ?? map['id'];
          paymentId = rawId is int
              ? rawId
              : int.tryParse(rawId?.toString().trim() ?? '');
          amountFormatted = map['amount_formatted']?.toString();
        }
        return MaterialPageRoute(
          builder: (_) {
            if (!AppPreferences().isLoggedIn) {
              return const LoginScreen();
            }
            if (paymentId == null) {
              return const LiveBillingScreen(
                initialTab: LiveBillingTab.payments,
              );
            }
            return BillingManualPayScreen(
              paymentId: paymentId,
              initialAmountFormatted: amountFormatted,
            );
          },
        );

      case AppRoutes.createBusinessProfile:
        return MaterialPageRoute(
          builder: (_) => AppPreferences().isLoggedIn
              ? BusinessWriteScreen(api: sl<BusinessWriteApi>())
              : const LoginScreen(),
        );

      case AppRoutes.businessVerification:
        return MaterialPageRoute(
          builder: (_) => AppPreferences().isLoggedIn
              ? BusinessWriteScreen(api: sl<BusinessWriteApi>(), initialTab: 2)
              : const LoginScreen(),
        );

      case AppRoutes.savedReels:
        return MaterialPageRoute(builder: (_) => const SavedReelsScreen());

      case AppRoutes.businessManagement:
        final bArgs = setting.arguments is Map
            ? Map<String, dynamic>.from(setting.arguments as Map)
            : const <String, dynamic>{};
        final initialTab = bArgs['tab'] is int ? bArgs['tab'] as int : 0;
        return MaterialPageRoute(
          builder: (_) => AppPreferences().isLoggedIn
              ? BusinessWriteScreen(
                  api: sl<BusinessWriteApi>(),
                  initialTab: initialTab,
                )
              : const LoginScreen(),
        );
    }
    return null;
  }
}
