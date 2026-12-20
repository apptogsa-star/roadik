import 'billing_models_core.dart';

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
    this.reel = const {},
    this.activeBoost,
    this.billing = const BillingPlatformConfig(),
  });
  final bool enabled;
  final bool canPurchase;
  final bool testMode;
  final String message;
  final Map<String, dynamic> slots;
  final List<BillingPlan> plans;
  final Map<String, dynamic> reel;
  final Map<String, dynamic>? activeBoost;
  final BillingPlatformConfig billing;

  factory BillingBoostOffers.fromJson(Map<String, dynamic> json) {
    final billingConfig = BillingPlatformConfig.fromJson(
      _optionalMap(json['billing']),
    );
    return BillingBoostOffers(
      enabled: billingConfig.enabled,
      canPurchase: json['can_purchase'] == true,
      testMode: billingConfig.testMode,
      message: _text(json['message']) ?? '',
      slots: _optionalMap(json['slots']),
      reel: _optionalMap(json['reel']),
      activeBoost: json['active_boost'] is Map
          ? Map<String, dynamic>.from(json['active_boost'] as Map)
          : null,
      billing: billingConfig,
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
}

class BillingCheckout {
  const BillingCheckout({
    required this.status,
    required this.url,
    this.flow = 'hosted',
    this.paymentId,
    this.reviewStatus,
    this.amountFormatted,
    this.currency,
  });

  final String status;
  final Uri? url;
  final String flow;
  final int? paymentId;
  final String? reviewStatus;
  final String? amountFormatted;
  final String? currency;

  bool get isPaid => status == 'paid';
  bool get isManual => flow.toLowerCase() == 'manual';

  factory BillingCheckout.fromJson(Map<String, dynamic> json) {
    final status = _text(json['status']) ?? '';
    final flow = (_text(json['flow']) ?? 'hosted').toLowerCase();
    final rawUrl = _text(json['checkout_url']);
    final url = rawUrl == null ? null : Uri.tryParse(rawUrl);
    final deepLinkParams = json['deep_link'] is Map
        ? _optionalMap((json['deep_link'] as Map)['params'])
        : const <String, dynamic>{};
    final paymentId = _intOrNull(
      json['payment_id'] ?? deepLinkParams['payment_id'],
    );
    final amountMap = _optionalMap(json['amount']);
    final amountFormatted = _text(
      amountMap['formatted'] ?? json['amount_formatted'],
    );

    if (flow == 'manual') {
      if (status != 'paid' && paymentId == null) {
        throw const FormatException('Manual checkout payment_id is missing');
      }
      return BillingCheckout(
        status: status,
        url: null,
        flow: 'manual',
        paymentId: paymentId,
        reviewStatus: _text(json['review_status']),
        amountFormatted: amountFormatted,
        currency: _text(json['currency']),
      );
    }

    if (status != 'paid' &&
        (url == null ||
            !url.hasScheme ||
            url.host.isEmpty ||
            url.scheme != 'https')) {
      throw const FormatException('Hosted checkout URL is missing');
    }
    return BillingCheckout(
      status: status,
      url: url,
      flow: flow,
      paymentId: paymentId,
      reviewStatus: _text(json['review_status']),
      amountFormatted: amountFormatted,
      currency: _text(json['currency']),
    );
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
            path.endsWith('/billing/checkout/return'))) {
      return null;
    }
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

int? _intOrNull(dynamic value) =>
    value is int ? value : int.tryParse(value?.toString().trim() ?? '');
