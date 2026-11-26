import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';

Map<String, dynamic> _map(dynamic value, [String label = 'billing response']) {
  if (value is Map) return Map<String, dynamic>.from(value);
  throw FormatException('Invalid $label');
}

List<dynamic> _list(dynamic value, String label) {
  if (value is List) return value;
  throw FormatException('Invalid $label');
}

Map<String, dynamic> _optionalMap(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

String? _text(dynamic value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

int _int(dynamic value, [int fallback = 1]) =>
    value is int ? value : int.tryParse(value?.toString() ?? '') ?? fallback;

class BillingPlan {
  const BillingPlan({
    required this.slug,
    required this.name,
    required this.productType,
    required this.features,
    required this.priceLabel,
    this.id,
    this.changeType,
  });

  final String slug;
  final String name;
  final String productType;
  final List<String> features;
  final String priceLabel;
  final String? id;
  final String? changeType;

  factory BillingPlan.fromJson(Map<String, dynamic> json, String productType) {
    final slug = _text(json['slug']);
    if (slug == null)
      throw const FormatException('Billing plan slug is missing');
    final rawFeatures = json['features'];
    final features = rawFeatures is List
        ? rawFeatures.map((item) {
            if (item is Map) {
              final feature = _map(item);
              return _text(
                    feature['label'] ?? feature['name'] ?? feature['title'],
                  ) ??
                  item.toString();
            }
            return item.toString();
          }).toList()
        : rawFeatures is Map
        ? rawFeatures.entries
              .map((entry) => '${entry.key}: ${entry.value}')
              .toList()
        : <String>[];
    final formatted = _text(
      json['price_formatted'] ??
          json['formatted_price'] ??
          json['price_display'],
    );
    final amount = _text(json['price_amount'] ?? json['price']);
    final currency = _text(json['currency'] ?? json['price_currency']);
    return BillingPlan(
      slug: slug,
      name: _text(json['name'] ?? json['title']) ?? slug,
      productType: _text(json['product_type']) ?? productType,
      features: features,
      priceLabel: formatted ?? [amount, currency].whereType<String>().join(' '),
      id: _text(json['id']),
      changeType: _text(json['change_type']),
    );
  }
}

class BillingSection {
  const BillingSection({
    required this.title,
    required this.productType,
    required this.plans,
  });
  final String title;
  final String productType;
  final List<BillingPlan> plans;

  factory BillingSection.fromJson(Map<String, dynamic> json) {
    final productType = _text(json['product_type']) ?? '';
    return BillingSection(
      title: _text(json['title'] ?? json['name']) ?? productType,
      productType: productType,
      plans: _list(json['plans'], 'billing plans')
          .map((item) => _map(item, 'billing plan'))
          .where((item) => item['is_included'] != true)
          .map((item) => BillingPlan.fromJson(item, productType))
          .toList(),
    );
  }
}

class BillingCatalog {
  const BillingCatalog({
    required this.enabled,
    required this.testMode,
    required this.isCommercial,
    required this.sections,
    this.currentSubscriptionPlanId,
    required this.activeAccountBoost,
  });
  final bool enabled;
  final bool testMode;
  final bool isCommercial;
  final List<BillingSection> sections;
  final String? currentSubscriptionPlanId;
  final Map<String, dynamic> activeAccountBoost;

  factory BillingCatalog.fromJson(Map<String, dynamic> json) {
    final billing = _map(json['billing'], 'billing settings');
    return BillingCatalog(
      enabled: billing['enabled'] == true,
      testMode: billing['test_mode'] == true,
      isCommercial:
          _optionalMap(json['account_context'])['is_commercial'] == true,
      sections: _list(json['sections'], 'billing sections')
          .map((item) => BillingSection.fromJson(_map(item, 'billing section')))
          .toList(),
      currentSubscriptionPlanId: _text(json['current_subscription_plan_id']),
      activeAccountBoost: _optionalMap(json['active_account_boost']),
    );
  }
}

class BillingSubscription {
  const BillingSubscription({
    required this.onIncludedPlan,
    required this.effectivePlan,
    required this.planFeatures,
    required this.usage,
    required this.activeSubscription,
    required this.pendingSubscription,
    required this.boostSlots,
    required this.activeAccountBoost,
  });
  final bool onIncludedPlan;
  final Map<String, dynamic>? effectivePlan;
  final dynamic planFeatures;
  final Map<String, dynamic> usage;
  final Map<String, dynamic> activeSubscription;
  final Map<String, dynamic> pendingSubscription;
  final Map<String, dynamic> boostSlots;
  final Map<String, dynamic> activeAccountBoost;

  factory BillingSubscription.fromJson(Map<String, dynamic> json) {
    if (!json.containsKey('on_included_plan') &&
        !json.containsKey('effective_plan')) {
      throw const FormatException('Invalid subscription response');
    }
    final listingBoosts = _optionalMap(json['listing_boosts']);
    final boostSlots = _optionalMap(
      listingBoosts['slots'] ?? json['boost_slots'] ?? json['slots'],
    );
    return BillingSubscription(
      onIncludedPlan: json['on_included_plan'] == true,
      effectivePlan: json['effective_plan'] is Map
          ? _map(json['effective_plan'])
          : null,
      planFeatures: json['plan_features'] ??
          (json['effective_plan'] is Map
              ? (json['effective_plan'] as Map)['features']
              : null),
      usage: _optionalMap(json['usage']),
      activeSubscription: _optionalMap(json['active_subscription']),
      pendingSubscription: _optionalMap(json['pending_subscription']),
      boostSlots: boostSlots,
      activeAccountBoost: _optionalMap(json['active_account_boost']),
    );
  }
}

class BillingPayment {
  const BillingPayment({
    required this.status,
    required this.purchaseType,
    required this.amountLabel,
    required this.plan,
    required this.reel,
    this.date,
  });
  final String status;
  final String purchaseType;
  final String amountLabel;
  final Map<String, dynamic>? plan;
  final Map<String, dynamic>? reel;
  final String? date;

  factory BillingPayment.fromJson(Map<String, dynamic> json) => BillingPayment(
    status: _text(json['status']) ?? '',
    purchaseType: _text(json['purchase_type']) ?? '',
    amountLabel:
        _text(json['amount_formatted'] ?? json['formatted_amount']) ??
        [
          _text(json['amount']),
          _text(json['currency']),
        ].whereType<String>().join(' '),
    plan: json['plan'] is Map ? _map(json['plan']) : null,
    reel: json['reel'] is Map ? _map(json['reel']) : null,
    date: _text(json['paid_at'] ?? json['created_at']),
  );
}

class BillingPaymentPage {
  const BillingPaymentPage({
    required this.items,
    required this.page,
    required this.hasMore,
  });
  final List<BillingPayment> items;
  final int page;
  final bool hasMore;

  factory BillingPaymentPage.fromJson(
    dynamic data,
    Map<String, dynamic>? meta,
  ) {
    final wrapper = data is List
        ? <String, dynamic>{'data': data}
        : _map(data, 'payments');
    final items = _list(
      wrapper['data'] ?? wrapper['items'] ?? wrapper['payments'],
      'payments',
    );
    final page = _int(wrapper['current_page'] ?? meta?['current_page']);
    final lastPage = _int(wrapper['last_page'] ?? meta?['last_page'], page);
    return BillingPaymentPage(
      items: items
          .map((item) => BillingPayment.fromJson(_map(item, 'payment')))
          .toList(),
      page: page,
      hasMore:
          wrapper['next_page_url'] != null ||
          meta?['next_page_url'] != null ||
          page < lastPage,
    );
  }
}

class BillingBoostOffers {
  const BillingBoostOffers({
    required this.enabled,
    required this.canPurchase,
    required this.testMode,
    required this.message,
    required this.slots,
    required this.plans,
  });
  final bool enabled;
  final bool canPurchase;
  final bool testMode;
  final String message;
  final Map<String, dynamic> slots;
  final List<BillingPlan> plans;

  factory BillingBoostOffers.fromJson(Map<String, dynamic> json) =>
      BillingBoostOffers(
        enabled: _optionalMap(json['billing'])['enabled'] == true,
        canPurchase: json['can_purchase'] == true,
        testMode: _optionalMap(json['billing'])['test_mode'] == true,
        message: _text(json['message']) ?? '',
        slots: _optionalMap(json['slots']),
        plans: _list(json['plans'], 'boost plans')
            .map(
              (item) => BillingPlan.fromJson(
                _map(item, 'boost plan'),
                'listing_boost',
              ),
            )
            .toList(),
      );
}

class BillingCheckout {
  const BillingCheckout({required this.status, required this.url});
  final String status;
  final Uri? url;
  bool get isPaid => status == 'paid';

  factory BillingCheckout.fromJson(Map<String, dynamic> json) {
    final status = _text(json['status']) ?? '';
    final rawUrl = _text(json['checkout_url']);
    final url = rawUrl == null ? null : Uri.tryParse(rawUrl);
    if (status != 'paid' &&
        (url == null ||
            !url.hasScheme ||
            url.host.isEmpty ||
            url.scheme != 'https')) {
      throw const FormatException('Hosted checkout URL is missing');
    }
    return BillingCheckout(status: status, url: url);
  }
}

class BillingReturnSignal {
  const BillingReturnSignal({
    required this.payment,
    this.paymentId,
    this.invoiceId,
    this.invoiceKey,
  });
  final String payment;
  final String? paymentId;
  final String? invoiceId;
  final String? invoiceKey;

  static BillingReturnSignal? fromUrl(Uri url) {
    final payment = url.queryParameters['payment'];
    final path = url.path.toLowerCase();
    if (!{'success', 'pending', 'failed'}.contains(payment) ||
        !(path.endsWith('/app-return') ||
            path.endsWith('/billing/checkout/return')))
      return null;
    return BillingReturnSignal(
      payment: payment!,
      paymentId: url.queryParameters['payment_id'],
      invoiceId: url.queryParameters['invoice_id'],
      invoiceKey: url.queryParameters['invoice_key'],
    );
  }

  Map<String, dynamic> get query => {
    'payment': payment,
    if (paymentId != null) 'payment_id': paymentId,
    if (invoiceId != null) 'invoice_id': invoiceId,
    if (invoiceKey != null) 'invoice_key': invoiceKey,
  };
}

class BillingReturnResult {
  const BillingReturnResult({required this.activated, required this.message});
  final bool activated;
  final String message;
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
    if (envelope.data == null)
      throw const FormatException('Missing billing data');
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
    if (data['activated'] is! bool)
      throw const FormatException('Checkout activation status is missing');
    return BillingReturnResult(
      activated: data['activated'] == true,
      message: _text(data['message']) ?? '',
    );
  }
}
