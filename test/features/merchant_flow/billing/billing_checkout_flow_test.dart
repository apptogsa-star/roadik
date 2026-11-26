import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/merchant_flow/billing/billing_api.dart';
import 'package:roadik/features/merchant_flow/billing/billing_checkout_flow.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  BillingCheckoutFlow flowFor(
    Map<String, dynamic> Function(RequestOptions options) respond,
    List<String> requests,
  ) {
    final dio = Dio();
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      requests.add('${options.method} ${options.path}');
      handler.resolve(Response(requestOptions: options, statusCode: 200,
        data: {'status': true, 'data': respond(options)}));
    }));
    return BillingCheckoutFlow(BillingApi(apiClient: ApiClient(dio: dio)));
  }

  test('browser return requires server activation before subscription refresh', () async {
    final requests = <String>[];
    final flow = flowFor((options) {
      if (options.path == 'billing/checkout/return') return {'activated': true};
      return {'on_included_plan': false, 'effective_plan': {'name': 'Pro'}};
    }, requests);
    final outcome = await flow.handleReturnUrl(Uri.parse(
      'https://www.goroadik.com/billing/checkout/return?payment=success&payment_id=7'));
    expect(outcome!.activated, isTrue);
    expect(outcome.subscription?.effectivePlan?['name'], 'Pro');
    expect(requests, [
      'GET billing/checkout/return', 'GET billing/subscription',
    ]);
  });

  test('non-activated return stays pending and does not refresh subscription', () async {
    final requests = <String>[];
    final flow = flowFor((_) => {'activated': false}, requests);
    final outcome = await flow.handleReturnUrl(Uri.parse(
      'https://www.goroadik.com/app-return?payment=pending'));
    expect(outcome!.activated, isFalse);
    expect(outcome.subscription, isNull);
    expect(requests, ['GET billing/checkout/return']);
  });

  test('unrecognized web page is not interpreted as a payment return', () async {
    final requests = <String>[];
    final flow = flowFor((_) => throw StateError('No request expected'), requests);
    final outcome = await flow.handleReturnUrl(Uri.parse(
      'https://gateway.example/checkout?payment=success'));
    expect(outcome, isNull);
    expect(requests, isEmpty);
  });

  test('test-mode paid checkout refreshes subscription without browser navigation', () async {
    final requests = <String>[];
    final flow = flowFor((_) => {
      'on_included_plan': false, 'effective_plan': {'name': 'Pro'},
    }, requests);
    final outcome = await flow.handleCheckout(
      const BillingCheckout(status: 'paid', url: null), testMode: true);
    expect(outcome.activated, isTrue);
    expect(outcome.subscription?.effectivePlan?['name'], 'Pro');
    expect(requests, ['GET billing/subscription']);
  });

  test('paid status outside test mode remains pending', () async {
    final requests = <String>[];
    final flow = flowFor((_) => throw StateError('No request expected'), requests);
    final outcome = await flow.handleCheckout(
      const BillingCheckout(status: 'paid', url: null), testMode: false);
    expect(outcome.activated, isFalse);
    expect(requests, isEmpty);
  });
}
