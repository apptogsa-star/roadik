import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:roadik/features/onBoarding/on_boarding.dart';
import '../../features/explore/presentation/pages/explore_screen.dart';
import '../../features/more/about_app/about_app_screen.dart';
import '../../features/more/about_us/about_us_screen.dart';
import '../../features/more/partners/our_partners_screen.dart';

import '../../features/more/contact_us/contact_us_screen.dart';
import '../../features/more/privacy/privacy_screen.dart';
import '../../features/main_screen/pages/main_screen.dart';
import '../../features/auth/presentation/pages/login_screen.dart';
import '../../features/auth/presentation/pages/register_screen.dart';
import '../../features/stores/presentation/pages/store_details_screen.dart';

import '../../features/auth/presentation/pages/verify_email_screen.dart';
import '../../features/auth/data/models/auth_challenge.dart';
import '../../features/search/presentation/pages/search_screen.dart';
import '../../features/products/presentation/pages/product_details_screen.dart';
import '../../core/utils/app_strings.dart';
import '../../features/onBoarding/splash.dart';
import '../../features/more/terms_of_use/terms_of_use_screen.dart';
import '../../features/products/presentation/cubit/product_details_cubit.dart';
import '../../injection_container.dart';

import '../../features/more/presentation/pages/faq_screen.dart';
import '../../features/reels/presentation/pages/payment_history_screen.dart';
import '../../features/notifications/presentation/pages/notifications_screen.dart';
import '../../features/chat/presentation/pages/chats_list_screen.dart';
import '../../features/chat/presentation/pages/chat_screen.dart';
import '../../features/chat/presentation/pages/live_seller_profile_screen.dart';
import '../../features/explore/presentation/pages/live_business_profile_screen.dart';
import '../../features/explore/presentation/pages/following_businesses_screen.dart';
import '../../features/merchant_flow/presentation/pages/live_owner_portal_screen.dart';
import '../../features/reels/presentation/pages/merchant_main_shell.dart';
import '../../features/merchant_flow/billing/live_billing_screen.dart';
import '../../features/merchant_flow/business_write/business_write_api.dart';
import '../../features/merchant_flow/business_write/business_write_screen.dart';
import '../../features/reels/authoring/live_reel_authoring_screen.dart';
import '../../features/reels/presentation/pages/saved_reels_screen.dart';
import '../../features/profile/presentation/pages/profile_screen.dart';
import '../../features/profile/presentation/pages/edit_profile_screen.dart';
import '../../features/merchant_flow/presentation/pages/my_service_requests_screen.dart';
import '../../features/support/data/support_api.dart';
import '../../features/support/presentation/pages/support_center_screen.dart';
import '../../features/support/presentation/pages/new_support_request_screen.dart';
import '../../features/support/presentation/pages/support_ticket_detail_screen.dart';
import '../../features/support/data/models/support_ticket_model.dart';
import '../../features/notifications/data/notification_api.dart';
import '../../config/shared_preference/shared_preference.dart';

class AppRoutes {
  static const String initial = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String splash = '/splash';
  static const String onBoarding = '/onBoarding';
  static const String main = '/main';
  static const String admin = '/admin';
  static const String categoryScreen = '/category_screen';
  static const String profile = '/profile';
  static const String editProfile = '/edit_profile';
  static const String privacyPolicy = '/privacy_policy';
  static const String aboutUs = '/about_us';
  static const String ourPartners = '/our_partners';
  static const String aboutApp = '/about_app';
  static const String splashScreen = '/splashScreen';
  static const String verifyEmail = '/verify_email';
  static const String verifyOtp = '/verify_otp';
  static const String contactUs = '/contact_us';
  static const String supportCenter = '/support_center';
  static const String newSupportRequest = '/new_support_request';
  static const String supportTicketDetail = '/support_ticket_detail';
  static const String search = '/search';
  static const String termsOfUse = '/terms_of_use';
  static const String productDetails = '/product_details';
  static const String faqs = '/faqs';
  static const String storeDetails = '/store_details';
  static const String reelPublish = '/reel_publish';
  static const String planAndLimits = '/plan_and_limits';
  static const String paymentHistory = '/payment_history';
  static const String plansAndPricing = '/plans_and_pricing';
  static const String createBusinessProfile = '/create_business_profile';
  static const String businessVerification = '/business_verification';
  static const String leads = '/leads';
  static const String notifications = '/notifications';
  static const String chatsList = '/chats_list';
  static const String chatDetail = '/chat';
  static const String sellerProfile = '/seller';
  static const String myReels = '/my_reels';
  static const String merchantReports = '/merchant_reports';
  static const String followingBusinesses = '/following_businesses';
  static const String myServiceRequests = '/my_service_requests';
  static const String savedReels = '/saved_reels';
  static const String businessManagement = '/business_management';

  static Route<dynamic>? onGenerateRoute(RouteSettings setting) {
    switch (setting.name) {
      case initial:
        return MaterialPageRoute(builder: (_) => SplashScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case onBoarding:
        return MaterialPageRoute(builder: (_) => const OnBoardingScreen());

      case main:
        final args = setting.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => MainScreen(
            initialIndex: args?['initialIndex'] is int
                ? args!['initialIndex'] as int
                : 1,
            initialExploreFocus:
                args?['initialExploreFocus']?.toString() ?? 'all',
            initialExploreCategory: args?['initialExploreCategory']?.toString(),
            initialReelSlug: args?['initialReelSlug']?.toString(),
          ),
        );

      case categoryScreen:
        final catArgs = setting.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ExploreScreen(
            initialFocus: 'businesses',
            initialCategorySlug: catArgs?['category_slug']?.toString() ??
                catArgs?['category']?.toString(),
          ),
        );

      case profile:
        return MaterialPageRoute(
          builder: (_) => const ProfileScreen(),
        );

      case editProfile:
        return MaterialPageRoute(builder: (_) => const EditProfileScreen());

      case aboutApp:
        return MaterialPageRoute(builder: (_) => const AboutAppScreen());
      case privacyPolicy:
        return MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen());

      case aboutUs:
        return MaterialPageRoute(builder: (_) => const AboutUsScreen());
      case ourPartners:
        return MaterialPageRoute(builder: (_) => const OurPartnersScreen());

      case contactUs:
        return MaterialPageRoute(builder: (_) => const ContactUsScreen());

      case supportCenter:
        return MaterialPageRoute(
          builder: (_) => SupportCenterScreen(api: sl<SupportApi>()),
        );

      case newSupportRequest:
        return MaterialPageRoute(
          builder: (_) => NewSupportRequestScreen(api: sl<SupportApi>()),
        );

      case supportTicketDetail:
        final argument = setting.arguments;
        if (argument is SupportTicket) {
          return MaterialPageRoute(
            builder: (_) => SupportTicketDetailScreen(
              initialTicket: argument,
              api: sl<SupportApi>(),
            ),
          );
        } else if (argument is String) {
          return MaterialPageRoute(
            builder: (_) => SupportTicketDetailScreen(
              ticketReference: argument,
              api: sl<SupportApi>(),
            ),
          );
        }
        return MaterialPageRoute(
          builder: (_) => SupportTicketDetailScreen(
            api: sl<SupportApi>(),
          ),
        );
      case splashScreen:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case termsOfUse:
        return MaterialPageRoute(builder: (_) => const TermsOfUseScreen());

      case verifyEmail:
      case verifyOtp:
        final argument = setting.arguments;
        final challenge = argument is AuthChallenge
            ? argument
            : AuthChallenge.email(argument?.toString() ?? '');
        return MaterialPageRoute(
          builder: (_) => VerifyOtpScreen(challenge: challenge),
        );

      case search:
        return MaterialPageRoute(builder: (_) => const SearchScreen());

      case productDetails:
        final productId = setting.arguments as String;
        return MaterialPageRoute(
          builder: (_) => BlocProvider<ProductDetailsCubit>(
            create: (_) => sl<ProductDetailsCubit>(),
            child: ProductDetailsScreen(productId: productId),
          ),
        );

      case faqs:
        return MaterialPageRoute(builder: (_) => const FAQScreen());

      case storeDetails:
        final storeId = setting.arguments as String;
        return MaterialPageRoute(
          builder: (_) => StoreDetailsScreen(storeId: storeId),
        );

      case reelPublish:
        final args = setting.arguments;
        return MaterialPageRoute(
          builder: (_) => AppPreferences().isLoggedIn
              ? LiveReelAuthoringScreen(
                  reelId: args is Map ? args['reel_id']?.toString() : null,
                )
              : const LoginScreen(),
        );

      case planAndLimits:
        return MaterialPageRoute(
          builder: (_) =>
              const LiveBillingScreen(initialTab: LiveBillingTab.plans),
        );

      case paymentHistory:
        return MaterialPageRoute(builder: (_) => const PaymentHistoryScreen());

      case plansAndPricing:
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

      case createBusinessProfile:
        return MaterialPageRoute(
          builder: (_) => AppPreferences().isLoggedIn
              ? BusinessWriteScreen(api: sl<BusinessWriteApi>())
              : const LoginScreen(),
        );

      case businessVerification:
        return MaterialPageRoute(
          builder: (_) => AppPreferences().isLoggedIn
              ? BusinessWriteScreen(
                  api: sl<BusinessWriteApi>(),
                  initialTab: 2,
                )
              : const LoginScreen(),
        );

      case savedReels:
        return MaterialPageRoute(builder: (_) => const SavedReelsScreen());

      case businessManagement:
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

      case leads:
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

      case notifications:
        return MaterialPageRoute(
          builder: (_) => NotificationsScreen(api: sl<NotificationApi>()),
        );

      case chatsList:
        return MaterialPageRoute(builder: (_) => const ChatsListScreen());

      case chatDetail:
        final args = setting.arguments as Map<String, dynamic>?;
        final reference = args?['reference']?.toString() ?? '';
        return MaterialPageRoute(
          builder: (_) => reference.isEmpty
              ? const ChatsListScreen()
              : ChatScreen(reference: reference),
        );

      case sellerProfile:
        final args = setting.arguments as Map<String, dynamic>?;
        final businessSlug = args?['business_slug']?.toString();
        if (businessSlug != null && businessSlug.isNotEmpty) {
          return MaterialPageRoute(
            builder: (_) => LiveBusinessProfileScreen(slug: businessSlug),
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

      case myReels:
        return MaterialPageRoute(
          builder: (_) => AppPreferences().isLoggedIn
              ? const LiveOwnerPortalScreen(section: OwnerPortalSection.reels)
              : const LoginScreen(),
        );

      case merchantReports:
        return MaterialPageRoute(
          builder: (_) => AppPreferences().isLoggedIn
              ? const MerchantMainShell(initialIndex: 0)
              : const LoginScreen(),
        );

      case followingBusinesses:
        return MaterialPageRoute(
          builder: (_) => const FollowingBusinessesScreen(),
        );

      case myServiceRequests:
        return MaterialPageRoute(
          builder: (_) => const MyServiceRequestsScreen(),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text(AppStrings.noRouteFound)),
          ),
        );
    }
  }
}
