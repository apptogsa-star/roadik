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
        final args = setting.arguments;
        return MaterialPageRoute(
          builder: (_) => AppPreferences().isLoggedIn
              ? LiveReelAuthoringScreen(
                  reelId: args is Map ? args['reel_id']?.toString() : null,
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
        final billingArgs = setting.arguments is Map
            ? Map<String, dynamic>.from(setting.arguments as Map)
            : const <String, dynamic>{};
        final reelId = billingArgs['reel_id']?.toString();
        return MaterialPageRoute(
          builder: (_) => LiveBillingScreen(
            reelId: reelId,
            initialTab: reelId == null
                ? LiveBillingTab.plans
                : LiveBillingTab.reelBoost,
          ),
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
