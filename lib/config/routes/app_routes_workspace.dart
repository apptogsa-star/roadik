import 'app_routes.dart';
import 'app_routes_dependencies.dart';

class WorkspaceRouteBuilder {
  static Route<dynamic>? build(RouteSettings setting) {
    switch (setting.name) {
      case AppRoutes.leads:
        final leadArgs = setting.arguments is Map
            ? Map<String, dynamic>.from(setting.arguments as Map)
            : const <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) => AppPreferences().isLoggedIn
              ? LiveOwnerPortalScreen(
                  section: OwnerPortalSection.leads,
                  initialLeadReference:
                      (leadArgs['lead_id'] ??
                              leadArgs['id'] ??
                              leadArgs['reference'])
                          ?.toString(),
                )
              : const LoginScreen(),
        );

      case AppRoutes.notifications:
        final notifArgs = setting.arguments is Map
            ? Map<String, dynamic>.from(setting.arguments as Map)
            : const <String, dynamic>{};
        return MaterialPageRoute(
          builder: (_) => NotificationsScreen(
            openPreferencesInitially: notifArgs['open_preferences'] == true,
          ),
        );

      case AppRoutes.chatsList:
        return MaterialPageRoute(builder: (_) => const ChatsListScreen());

      case AppRoutes.chatDetail:
        final args = setting.arguments as Map<String, dynamic>?;
        final reference = args?['reference']?.toString() ?? '';
        return MaterialPageRoute(
          builder: (_) => reference.isEmpty
              ? const ChatsListScreen()
              : ChatScreen(reference: reference),
        );

      case AppRoutes.sellerProfile:
        final args = setting.arguments as Map<String, dynamic>?;
        final businessSlug = args?['business_slug']?.toString();
        if (businessSlug != null && businessSlug.isNotEmpty) {
          return MaterialPageRoute(
            builder: (_) => LiveBusinessProfileScreen(
              slug: businessSlug,
              isOwnBusiness: args?['is_own'] == true,
            ),
          );
        }
        final publicId =
            args?['public_id']?.toString() ??
            args?['seller']?.toString() ??
            args?['id']?.toString() ??
            '';
        return MaterialPageRoute(
          builder: (_) => LiveSellerProfileScreen(
            publicId: publicId,
            name: args?['name']?.toString() ?? 'Roadik',
            category: args?['category']?.toString(),
            city: args?['city']?.toString(),
            phoneUrl: args?['phone_url']?.toString(),
          ),
        );

      case AppRoutes.myReels:
        return MaterialPageRoute(
          builder: (_) => AppPreferences().isLoggedIn
              ? const LiveOwnerPortalScreen(section: OwnerPortalSection.reels)
              : const LoginScreen(),
        );

      case AppRoutes.merchantReports:
      case AppRoutes.admin:
        return MaterialPageRoute(
          builder: (_) => AppPreferences().isLoggedIn
              ? const MerchantMainShell(initialIndex: 0)
              : const LoginScreen(),
        );

      case AppRoutes.followingBusinesses:
        return MaterialPageRoute(
          builder: (_) => const FollowingBusinessesScreen(),
        );

      case AppRoutes.myServiceRequests:
        return MaterialPageRoute(
          builder: (_) => const MyServiceRequestsScreen(),
        );

      case AppRoutes.deleteAccount:
        return MaterialPageRoute(
          builder: (_) => AppPreferences().isLoggedIn
              ? const DeleteAccountScreen()
              : const LoginScreen(),
        );
    }
    return null;
  }
}
