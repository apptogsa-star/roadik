import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:roadik/features/onBoarding/on_boarding.dart';
import '../../features/categories/presentation/pages/category_screen.dart';
import '../../features/more/about_app/about_app_screen.dart';
import '../../features/more/about_us/about_us_screen.dart';
import '../../features/more/partners/our_partners_screen.dart';

import '../../features/more/contact_us/contact_us_screen.dart';
import '../../features/more/privacy/privacy_screen.dart';
import '../../features/reels/presentation/pages/merchant_main_shell.dart';
import '../../features/more/settings/settings_screen.dart';
import '../../features/main_screen/pages/main_screen.dart';
import '../../features/auth/presentation/pages/login_screen.dart';
import '../../features/auth/presentation/pages/register_screen.dart';
import '../../features/stores/presentation/pages/store_details_screen.dart';

import '../../features/auth/presentation/pages/verify_email_screen.dart';
import '../../features/auth/data/models/auth_challenge.dart';
import '../../features/search/presentation/pages/search_screen.dart';

import '../../features/checkout/presentation/pages/checkout_screen.dart';
import '../../features/checkout/presentation/pages/payment_webview_screen.dart';
import '../../features/checkout/presentation/pages/order_success_screen.dart';
import '../../features/products/presentation/pages/product_details_screen.dart';
import '../../core/utils/app_strings.dart';
import '../../features/onBoarding/splash.dart';
import '../../features/checkout/presentation/pages/location_picker_screen.dart';
import '../../features/checkout/domain/entities/checkout_entities.dart';
import '../../features/checkout/presentation/cubit/checkout_cubit.dart';
import '../../features/more/terms_of_use/terms_of_use_screen.dart';
import '../../features/products/presentation/cubit/product_details_cubit.dart';
import '../../injection_container.dart';

import '../../features/more/presentation/pages/faq_screen.dart';
import '../../features/reels/presentation/pages/reel_publish_screen.dart';
import '../../features/reels/presentation/pages/plan_and_limits_screen.dart';
import '../../features/reels/presentation/pages/payment_history_screen.dart';
import '../../features/reels/presentation/pages/plans_and_pricing_screen.dart';
import '../../features/reels/presentation/pages/create_business_profile_screen.dart';
import '../../features/reels/presentation/pages/business_verification_screen.dart';
import '../../features/reels/presentation/pages/leads_screen.dart';
import '../../features/notifications/presentation/pages/notifications_screen.dart';
import '../../features/chat/presentation/pages/chats_list_screen.dart';
import '../../features/chat/presentation/pages/chat_screen.dart';
import '../../features/chat/presentation/pages/seller_profile_screen.dart';
import '../../features/merchant_flow/presentation/pages/my_reels_screen.dart';
import '../../features/merchant_flow/presentation/pages/merchant_reports_screen.dart';
import '../../features/merchant_flow/presentation/pages/my_service_requests_screen.dart';

class AppRoutes {
  static const String initial = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String splash = '/splash';
  static const String onBoarding = '/onBoarding';
  static const String main = '/main';
  static const String admin = '/admin';
  static const String categoryScreen = '/category_screen';
  static const String settings = '/settings';
  static const String myOrders = '/my_orders';
  static const String profile = '/profile';
  static const String privacyPolicy = '/privacy_policy';
  static const String aboutUs = '/about_us';
  static const String ourPartners = '/our_partners';
  static const String aboutApp = '/about_app';
  static const String splashScreen = '/splashScreen';
  static const String verifyEmail = '/verify_email';
  static const String verifyOtp = '/verify_otp';
  static const String contactUs = '/contact_us';
  static const String search = '/search';
  static const String termsOfUse = '/terms_of_use';
  static const String checkout = '/checkout';
  static const String productDetails = '/product_details';
  static const String faqs = '/faqs';
  static const String orderSuccess = '/order_success';
  static const String paymentWebview = '/payment_webview';
  static const String storeDetails = '/store_details';
  static const String locationPicker = '/location_picker';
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
  static const String myServiceRequests = '/my_service_requests';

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

      case settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case locationPicker:
        final args = setting.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => LocationPickerScreen(
            initialLat: args?['lat'],
            initialLng: args?['lng'],
          ),
        );
      case main:
        final args = setting.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => MainScreen(
            initialIndex: args?['initialIndex'] is int
                ? args!['initialIndex'] as int
                : 0,
            initialExploreFocus:
                args?['initialExploreFocus']?.toString() ?? 'reels',
            initialExploreCategory: args?['initialExploreCategory']?.toString(),
          ),
        );

      case categoryScreen:
        return MaterialPageRoute(builder: (_) => const CategoryScreen());

      case profile:
        return MaterialPageRoute(
          builder: (_) => const MerchantMainShell(initialIndex: 0),
        );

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

      case checkout:
        return MaterialPageRoute(
          builder: (_) => BlocProvider<CheckoutCubit>(
            create: (_) => sl<CheckoutCubit>(),
            child: const CheckoutScreen(),
          ),
        );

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

      case orderSuccess:
        final order = setting.arguments as PlaceOrderEntity;
        return MaterialPageRoute(
          builder: (_) => OrderSuccessScreen(order: order),
        );

      case paymentWebview:
        final url = setting.arguments as String;
        return MaterialPageRoute(
          builder: (_) => PaymentWebViewScreen(url: url),
        );

      case storeDetails:
        final storeId = setting.arguments as String;
        return MaterialPageRoute(
          builder: (_) => StoreDetailsScreen(storeId: storeId),
        );

      case reelPublish:
        return MaterialPageRoute(builder: (_) => const ReelPublishScreen());

      case planAndLimits:
        return MaterialPageRoute(builder: (_) => const PlanAndLimitsScreen());

      case paymentHistory:
        return MaterialPageRoute(builder: (_) => const PaymentHistoryScreen());

      case plansAndPricing:
        return MaterialPageRoute(builder: (_) => const PlansAndPricingScreen());

      case createBusinessProfile:
        return MaterialPageRoute(
          builder: (_) => const CreateBusinessProfileScreen(),
        );

      case businessVerification:
        final args = setting.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => BusinessVerificationScreen(
            businessType: args?['businessType'] ?? 'مركز تلميع وبوليش',
            businessName: args?['businessName'] ?? 'مركزك التجاري',
          ),
        );

      case leads:
        return MaterialPageRoute(builder: (_) => const LeadsScreen());

      case notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());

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
        final publicId =
            args?['public_id']?.toString() ??
            args?['seller']?.toString() ??
            args?['id']?.toString() ??
            '';
        return MaterialPageRoute(
          builder: (_) => SellerProfileScreen(
            publicId: publicId,
            sellerName: args?['name']?.toString(),
            category: args?['category']?.toString(),
            categoryId: args?['category_id']?.toString(),
            city: args?['city']?.toString(),
            rating: args?['rating']?.toString(),
            reviews: args?['reviews']?.toString(),
            isVerified:
                args?['is_verified'] == true ||
                args?['is_verified']?.toString().toLowerCase() == 'true',
          ),
        );

      case myReels:
        return MaterialPageRoute(builder: (_) => const MyReelsScreen());

      case merchantReports:
        return MaterialPageRoute(builder: (_) => const MerchantReportsScreen());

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
