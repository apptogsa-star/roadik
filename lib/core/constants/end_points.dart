class AppEndPoints {
  static const String baseUrl = 'https://www.goroadik.com/api/v1/';

  static const String requestOtpEndPoint = 'auth/request-otp';
  static const String verifyOtpEndPoint = 'auth/verify-otp';
  static const String requestPhoneOtpEndPoint = 'auth/request-phone-otp';
  static const String verifyPhoneOtpEndPoint = 'auth/verify-phone-otp';
  static const String googleLoginEndPoint = 'auth/google';
  static const String appleLoginEndPoint = 'auth/apple';
  static const String logoutEndPoint = 'auth/logout';
  static const String meEndPoint = 'auth/me';
  static const String accountDeletionRequestOtpEndPoint =
      'account/deletion/request-otp';
  static const String accountDeleteEndPoint = 'account';
  static const String pushStatusEndPoint = 'push/status';
  static const String pushTokensEndPoint = 'push/tokens';
  static const String notificationsEndPoint = 'notifications';
  static const String notificationUnreadCountEndPoint =
      'notifications/unread-count';
  static const String notificationPreferencesEndPoint =
      'notification-preferences';
  static const String supportCategoriesEndPoint = 'support/categories';
  static const String supportTicketsEndPoint = 'support/tickets';

  static const String profileEndPoint = 'profile';
  static const String profileAvatarEndPoint = 'profile/avatar';

  static const String languagesEndPoint = 'languages';
  static const String settingsEndPoint = 'settings';
  static const String homeEndPoint = 'home';
  static const String categoriesEndPoint = 'categories';
  static const String productsEndPoint = 'products';
  static const String productFiltersEndPoint = 'products/filters';

  // Roadik Specific Endpoints
  static const String exploreEndPoint = 'explore';
  static const String reelsEndPoint = 'reels';
  static const String reelCategoryOptionsEndPoint = 'reels/category-options';
  static const String businessesEndPoint = 'businesses';
  static const String roadsideEndPoint = 'roadside-assistance';
  static const String vehiclesEndPoint = 'vehicles';
  static const String vehicleMakesEndPoint = 'vehicle/makes';
  static const String vehicleModelsEndPoint = 'vehicle/models';
  static const String vehicleGenerationsEndPoint = 'vehicle/generations';
  static const String vehicleTrimsEndPoint = 'vehicle/trims';
  static const String vehicleYearsEndPoint = 'vehicle/years';
  static const String vehicleMileageBandsEndPoint = 'vehicle/mileage-bands';
  static const String chatsEndPoint = 'chats';

  static const String cartEndPoint = 'cart';
  static const String cartCountEndPoint = 'cart/count';
  static const String cartItemsEndPoint = 'cart/items';
  static const String cartCouponEndPoint = 'cart/coupon';

  static const String checkoutContextEndPoint = 'checkout/context';
  static const String checkoutQuoteEndPoint = 'checkout/quote';
  static const String checkoutPlaceOrderEndPoint = 'checkout/place-order';
  static const String checkoutCitiesEndPoint = 'checkout/cities';

  static const String ordersEndPoint = 'orders';
  static const String paymentsEndPoint = 'payments';

  static const String brandsEndPoint = 'brands';
  static const String updateTokenEndPoint = 'update-fcm-token';

  static const String reportReasonsEndPoint = 'report-reasons';
  static const String sellersEndPoint = 'sellers';
}
