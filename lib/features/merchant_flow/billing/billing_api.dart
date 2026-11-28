import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'billing_models_checkout.dart';
import 'billing_models_core.dart';

export 'billing_models_checkout.dart';
export 'billing_models_core.dart';

Map<String, dynamic> _map(dynamic value, [String label = 'billing response']) {
  if (value is Map) return Map<String, dynamic>.from(value);
  throw FormatException('Invalid $label');
}

String? _text(dynamic value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

class BillingApi {
  BillingApi({required ApiClient apiClient}) : _client = apiClient;
  final ApiClient _client;

  dynamic _data(dynamic response) {
    final envelope = ApiResponseParser.envelope(response);
    if (!envelope.status) {
      throw ApiException(
        statusCode: response.statusCode,
        message: envelope.message.isEmpty ? 'Request failed' : envelope.message,
        errors: envelope.errors,
        meta: envelope.meta,
      );
    }
    if (envelope.data == null) {
      throw const FormatException('Missing billing data');
    }
    return envelope.data;
  }

  Future<BillingCatalog> getPlans() async => BillingCatalog.fromJson(
    _map(_data(await _client.get('billing/plans')), 'plans'),
  );

  Future<BillingSubscription> getSubscription() async =>
      BillingSubscription.fromJson(
        _map(_data(await _client.get('billing/subscription')), 'subscription'),
      );

  Future<BillingPaymentPage> getPayments({int page = 1}) async {
    final response = await _client.get(
      'billing/payments',
      queryParameters: {'page': page, 'per_page': 15},
    );
    return BillingPaymentPage.fromJson(
      _data(response),
      ApiResponseParser.envelope(response).meta,
    );
  }

  Future<BillingCheckout> startPlanCheckout(
    String slug, {
    required bool billingEnabled,
  }) async {
    if (!billingEnabled) throw StateError('Billing is unavailable');
    // Keep return_urls omitted until mobile App Links are configured; the
    // server's default checkout return path is already recognized in WebView.
    return BillingCheckout.fromJson(
      _map(
        _data(
          await _client.post(
            'billing/checkout/plans/${Uri.encodeComponent(slug)}',
          ),
        ),
      ),
    );
  }

  Future<BillingBoostOffers> getReelBoostPlans(String reelId) async =>
      BillingBoostOffers.fromJson(
        _map(
          _data(
            await _client.get(
              'billing/reels/${Uri.encodeComponent(reelId)}/boost/plans',
            ),
          ),
        ),
      );

  Future<BillingCheckout> startReelBoostCheckout(
    String reelId,
    String slug, {
    required BillingBoostOffers offers,
  }) async {
    if (!offers.enabled ||
        !offers.canPurchase ||
        offers.slots['at_limit'] == true ||
        !offers.plans.any((plan) => plan.slug == slug)) {
      throw StateError(
        offers.message.isNotEmpty ? offers.message : 'Boost is unavailable',
      );
    }
    return BillingCheckout.fromJson(
      _map(
        _data(
          await _client.post(
            'billing/reels/${Uri.encodeComponent(reelId)}/boost/checkout/plans/${Uri.encodeComponent(slug)}',
          ),
        ),
      ),
    );
  }

  Future<BillingReturnResult> syncReturn(BillingReturnSignal signal) async {
    final data = _map(
      _data(
        await _client.get(
          'billing/checkout/return',
          queryParameters: signal.query,
        ),
      ),
      'checkout return',
    );
    if (data['activated'] is! bool) {
      throw const FormatException('Checkout activation status is missing');
    }
    return BillingReturnResult(
      activated: data['activated'] == true,
      message: _text(data['message']) ?? '',
    );
  }
}
