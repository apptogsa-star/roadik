import 'app_routes.dart';
import 'app_routes_dependencies.dart';

class StartupRouteBuilder {
  static Route<dynamic>? build(RouteSettings setting) {
    switch (setting.name) {
      case AppRoutes.initial:
        return MaterialPageRoute(builder: (_) => SplashScreen());
      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case AppRoutes.register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case AppRoutes.onBoarding:
        return MaterialPageRoute(builder: (_) => const OnBoardingScreen());

      case AppRoutes.main:
        final args = setting.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => MainScreen(
            initialIndex: args?['initialIndex'] is int
                ? args!['initialIndex'] as int
                : 0,
            initialExploreFocus:
                args?['initialExploreFocus']?.toString() ?? 'all',
            initialExploreCategory: args?['initialExploreCategory']?.toString(),
            initialExploreVehicleMake:
                args?['initialExploreVehicleMake']?.toString(),
            initialExploreIntent: args?['initialExploreIntent']?.toString(),
            initialExploreSearch: args?['initialExploreSearch']?.toString(),
            initialReelSlug: args?['initialReelSlug']?.toString(),
            initialMapNear: args?['initialMapNear'] == true,
          ),
        );

      case AppRoutes.categoryScreen:
        final catArgs = setting.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ExploreScreen(
            initialFocus:
                catArgs?['initialExploreFocus']?.toString() ?? 'businesses',
            initialCategorySlug:
                catArgs?['category_slug']?.toString() ??
                catArgs?['category']?.toString(),
            initialVehicleBrand:
                (catArgs?['make'] ?? catArgs?['initialVehicleBrand'])
                    ?.toString(),
            initialIntent:
                (catArgs?['intent'] ?? catArgs?['initialIntent'])?.toString(),
            initialSearch:
                (catArgs?['search'] ?? catArgs?['initialSearch'])?.toString(),
            openFiltersInitially: catArgs?['openFilters'] == true,
          ),
        );

      case AppRoutes.profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());

      case AppRoutes.editProfile:
        return MaterialPageRoute(builder: (_) => const EditProfileScreen());

      case AppRoutes.aboutApp:
        return MaterialPageRoute(builder: (_) => const AboutAppScreen());
      case AppRoutes.privacyPolicy:
        return MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen());

      case AppRoutes.aboutUs:
        return MaterialPageRoute(builder: (_) => const AboutUsScreen());
      case AppRoutes.ourPartners:
        return MaterialPageRoute(builder: (_) => const OurPartnersScreen());

      case AppRoutes.contactUs:
        return MaterialPageRoute(builder: (_) => const ContactUsScreen());

      case AppRoutes.supportCenter:
        return MaterialPageRoute(
          builder: (_) =>
              SupportCenterScreen(repository: sl<SupportRepository>()),
        );

      case AppRoutes.newSupportRequest:
        return MaterialPageRoute(
          builder: (_) =>
              NewSupportRequestScreen(repository: sl<SupportRepository>()),
        );

      case AppRoutes.supportTicketDetail:
        final argument = setting.arguments;
        if (argument is SupportTicket) {
          return MaterialPageRoute(
            builder: (_) => SupportTicketDetailScreen(
              initialTicket: argument,
              repository: sl<SupportRepository>(),
            ),
          );
        } else if (argument is String) {
          return MaterialPageRoute(
            builder: (_) => SupportTicketDetailScreen(
              ticketReference: argument,
              repository: sl<SupportRepository>(),
            ),
          );
        }
        return MaterialPageRoute(
          builder: (_) =>
              SupportTicketDetailScreen(repository: sl<SupportRepository>()),
        );
      case AppRoutes.splashScreen:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case AppRoutes.termsOfUse:
        return MaterialPageRoute(builder: (_) => const TermsOfUseScreen());

      case AppRoutes.verifyEmail:
      case AppRoutes.verifyOtp:
        final argument = setting.arguments;
        final challenge = argument is AuthChallenge
            ? argument
            : AuthChallenge.email(argument?.toString() ?? '');
        return MaterialPageRoute(
          builder: (_) => VerifyOtpScreen(challenge: challenge),
        );
    }
    return null;
  }
}
