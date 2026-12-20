import 'package:roadik/core/localization/app_localizations.dart';

import 'app_routes_dependencies.dart';
import 'app_routes_startup.dart';
import 'app_routes_catalog.dart';
import 'app_routes_workspace.dart';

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
  static const String deleteAccount = '/delete_account';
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
  static const String billingManualPay = '/billing_manual_pay';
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

  static Route<dynamic>? onGenerateRoute(RouteSettings setting) =>
      StartupRouteBuilder.build(setting) ??
      CatalogRouteBuilder.build(setting) ??
      WorkspaceRouteBuilder.build(setting) ??
      MaterialPageRoute(
        builder: (context) => Scaffold(
          body: Center(
            child: Text(AppStringsCatalog01.noRouteFound.tr(context)),
          ),
        ),
      );
}
