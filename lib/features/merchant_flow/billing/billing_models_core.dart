import 'package:roadik/core/app_config/models/billing_platform_config.dart';

export 'package:roadik/core/app_config/models/billing_platform_config.dart';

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
    if (slug == null) {
      throw const FormatException('Billing plan slug is missing');
    }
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
    this.accountContext = const {},
    this.billing = const BillingPlatformConfig(),
  });
  final bool enabled;
  final bool testMode;
  final bool isCommercial;
  final List<BillingSection> sections;
  final String? currentSubscriptionPlanId;
  final Map<String, dynamic> activeAccountBoost;
  final Map<String, dynamic> accountContext;
  final BillingPlatformConfig billing;

  factory BillingCatalog.fromJson(Map<String, dynamic> json) {
    final billingMap = _map(json['billing'], 'billing settings');
    final billingConfig = BillingPlatformConfig.fromJson(billingMap);
    final accountContext = _optionalMap(json['account_context']);
    return BillingCatalog(
      enabled: billingConfig.enabled,
      testMode: billingConfig.testMode,
      isCommercial: accountContext['is_commercial'] == true,
      sections: _list(json['sections'], 'billing sections')
          .map((item) => BillingSection.fromJson(_map(item, 'billing section')))
          .toList(),
      currentSubscriptionPlanId: _text(json['current_subscription_plan_id']),
      activeAccountBoost: _optionalMap(json['active_account_boost']),
      accountContext: accountContext,
      billing: billingConfig,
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
    this.billing,
  });
  final bool onIncludedPlan;
  final Map<String, dynamic>? effectivePlan;
  final dynamic planFeatures;
  final Map<String, dynamic> usage;
  final Map<String, dynamic> activeSubscription;
  final Map<String, dynamic> pendingSubscription;
  final Map<String, dynamic> boostSlots;
  final Map<String, dynamic> activeAccountBoost;
  final BillingPlatformConfig? billing;

  factory BillingSubscription.fromJson(Map<String, dynamic> json) {
    if (!json.containsKey('on_included_plan') &&
        !json.containsKey('effective_plan')) {
      throw const FormatException('Invalid subscription response');
    }
    final listingBoosts = _optionalMap(json['listing_boosts']);
    final boostSlots = _optionalMap(
      listingBoosts['slots'] ?? json['boost_slots'] ?? json['slots'],
    );
    final rawBilling = json['billing'];
    final billingConfig = rawBilling is Map
        ? BillingPlatformConfig.fromJson(Map<String, dynamic>.from(rawBilling))
        : null;
    return BillingSubscription(
      onIncludedPlan: json['on_included_plan'] == true,
      effectivePlan: json['effective_plan'] is Map
          ? _map(json['effective_plan'])
          : null,
      planFeatures:
          json['plan_features'] ??
          (json['effective_plan'] is Map
              ? (json['effective_plan'] as Map)['features']
              : null),
      usage: _optionalMap(json['usage']),
      activeSubscription: _optionalMap(json['active_subscription']),
      pendingSubscription: _optionalMap(json['pending_subscription']),
      boostSlots: boostSlots,
      activeAccountBoost: _optionalMap(json['active_account_boost']),
      billing: billingConfig,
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
    this.id,
    this.flow,
    this.reviewStatus,
    this.reviewStatusLabel,
    this.date,
  });
  final int? id;
  final String status;
  final String? flow;
  final String? reviewStatus;
  final String? reviewStatusLabel;
  final String purchaseType;
  final String amountLabel;
  final Map<String, dynamic>? plan;
  final Map<String, dynamic>? reel;
  final String? date;

  bool get canResumeManualPay =>
      id != null &&
      status.toLowerCase() == 'pending' &&
      (flow?.toLowerCase() == 'manual' ||
          (reviewStatus != null && reviewStatus!.isNotEmpty));

  factory BillingPayment.fromJson(Map<String, dynamic> json) => BillingPayment(
    id: json['id'] is int
        ? json['id'] as int
        : int.tryParse(json['id']?.toString().trim() ?? ''),
    status: _text(json['status']) ?? '',
    flow: _text(json['flow'] ?? json['gateway']),
    reviewStatus: _text(json['review_status']),
    reviewStatusLabel: _text(json['review_status_label']),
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
