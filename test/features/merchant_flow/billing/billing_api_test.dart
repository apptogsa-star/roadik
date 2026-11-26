import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/merchant_flow/billing/billing_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  BillingApi fakeApi(
    Map<String, dynamic> Function(RequestOptions options) respond,
    List<RequestOptions> requests,
  ) {
    final dio = Dio();
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      requests.add(options);
      handler.resolve(Response(
        requestOptions: options,
        statusCode: 200,
        data: {'status': true, 'data': respond(options)},
      ));
    }));
    return BillingApi(apiClient: ApiClient(dio: dio));
  }

  test('plans read sections and exclude included plans from checkout catalog', () async {
    final requests = <RequestOptions>[];
    final api = fakeApi((_) => {
      'billing': {'enabled': true, 'test_mode': true},
      'account_context': {'is_commercial': true},
      'current_subscription_plan_id': 9,
      'sections': [
        {'product_type': 'subscription', 'title': 'Monthly', 'plans': [
          {'id': 9, 'slug': 'free', 'name': 'Included', 'is_included': true},
          {'id': 10, 'slug': 'pro', 'name': 'Pro', 'price_formatted': 'EGP 100',
           'features': ['Video', 'Reports'], 'change_type': 'upgrade'},
        ]},
      ],
    }, requests);

    final catalog = await api.getPlans();
    expect(requests.single.path, 'billing/plans');
    expect(catalog.enabled, isTrue);
    expect(catalog.testMode, isTrue);
    expect(catalog.sections.single.plans.map((p) => p.slug), ['pro']);
    expect(catalog.sections.single.plans.single.features, ['Video', 'Reports']);
    expect(catalog.sections.single.plans.single.priceLabel, 'EGP 100');
  });

  test('malformed plans response is an error instead of an empty catalog', () async {
    final api = fakeApi((_) => {'unexpected': true}, []);
    expect(api.getPlans(), throwsFormatException);
  });

  test('subscription reads effective plan, usage, and boost slots', () async {
    final api = fakeApi((_) => {
      'on_included_plan': false,
      'effective_plan': {'name': 'Pro'},
      'plan_features': {'listing_limit': 10},
      'usage': {'active_listings': 7},
      'listing_boosts': {'slots': {'used': 1, 'limit': 2}},
      'active_subscription': {'status': 'active'},
      'pending_subscription': null,
    }, []);
    final subscription = await api.getSubscription();
    expect(subscription.effectivePlan?['name'], 'Pro');
    expect(subscription.usage['active_listings'], 7);
    expect(subscription.boostSlots['used'], 1);
  });

  test('payments are paginated and preserve purchase context', () async {
    final requests = <RequestOptions>[];
    final api = fakeApi((_) => {
      'data': [
        {'id': 4, 'status': 'paid', 'amount_formatted': 'EGP 50',
         'purchase_type': 'listing_boost', 'plan': {'name': 'Boost'},
         'reel': {'title': 'Car'}},
      ],
      'current_page': 1,
      'last_page': 2,
    }, requests);
    final page = await api.getPayments(page: 1);
    expect(requests.single.queryParameters, {'page': 1, 'per_page': 15});
    expect(page.items.single.purchaseType, 'listing_boost');
    expect(page.items.single.reel?['title'], 'Car');
    expect(page.hasMore, isTrue);
  });

  test('disabled billing stops checkout before any POST', () async {
    final requests = <RequestOptions>[];
    final api = fakeApi((_) => throw StateError('Should not be called'), requests);
    expect(() => api.startPlanCheckout('pro', billingEnabled: false), throwsStateError);
    expect(requests, isEmpty);
  });

  test('hosted checkout posts slug without card or unconfigured return URL', () async {
    final requests = <RequestOptions>[];
    final api = fakeApi((_) => {
      'status': 'pending', 'checkout_url': 'https://gateway.example/checkout/1',
    }, requests);
    final checkout = await api.startPlanCheckout('pro', billingEnabled: true);
    expect(requests.single.method, 'POST');
    expect(requests.single.path, 'billing/checkout/plans/pro');
    expect(requests.single.data, isNull);
    expect(checkout.url.toString(), 'https://gateway.example/checkout/1');
    expect(checkout.isPaid, isFalse);
  });

  test('return sync forwards payment identifiers and reads activation', () async {
    final requests = <RequestOptions>[];
    final api = fakeApi((_) => {'activated': true}, requests);
    final result = await api.syncReturn(BillingReturnSignal(
      payment: 'success', paymentId: 'pay_1', invoiceId: 'inv_2', invoiceKey: 'key_3',
    ));
    expect(requests.single.path, 'billing/checkout/return');
    expect(requests.single.queryParameters, {
      'payment': 'success', 'payment_id': 'pay_1',
      'invoice_id': 'inv_2', 'invoice_key': 'key_3',
    });
    expect(result.activated, isTrue);
  });

  test('reel boost respects server can_purchase gate', () async {
    final requests = <RequestOptions>[];
    final api = fakeApi((_) => {
      'billing': {'enabled': true}, 'can_purchase': false,
      'message': 'No slots available', 'slots': {'at_limit': true},
      'plans': [{'slug': 'boost_7', 'name': '7 days'}],
    }, requests);
    final offers = await api.getReelBoostPlans('reel 1');
    expect(requests.single.path, 'billing/reels/reel%201/boost/plans');
    expect(offers.canPurchase, isFalse);
    expect(offers.slots['at_limit'], isTrue);
    expect(() => api.startReelBoostCheckout('reel 1', 'boost_7', offers: offers), throwsStateError);
    expect(requests, hasLength(1));
  });
}
