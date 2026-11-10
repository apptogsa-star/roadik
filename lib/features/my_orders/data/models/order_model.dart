import '../../../../core/enums/payment_enums.dart';

class MyOrderResponse {
  final int currentPage;
  final List<MyOrderData> data;
  final int lastPage;
  final int total;
  final String? nextPageUrl;
  final String? prevPageUrl;

  MyOrderResponse({
    required this.currentPage,
    required this.data,
    required this.lastPage,
    required this.total,
    this.nextPageUrl,
    this.prevPageUrl,
  });

  factory MyOrderResponse.fromJson(Map<String, dynamic> json) {
    final rawItems = json['data'];
    final meta = json['meta'] is Map<String, dynamic> ? json['meta'] as Map<String, dynamic> : <String, dynamic>{};
    final pagination = meta['pagination'] is Map<String, dynamic> ? meta['pagination'] as Map<String, dynamic> : <String, dynamic>{};

    final items = rawItems is List
        ? rawItems.map((e) => MyOrderData.fromJson(Map<String, dynamic>.from(e as Map))).toList()
        : <MyOrderData>[];

    return MyOrderResponse(
      currentPage: pagination['current_page'] ?? 1,
      data: items,
      lastPage: pagination['last_page'] ?? 1,
      total: pagination['total'] ?? items.length,
      nextPageUrl: pagination['next_page_url']?.toString(),
      prevPageUrl: pagination['prev_page_url']?.toString(),
    );
  }
}

class MyOrderData {
  final int id;
  final String orderNumber;
  final String date;
  final String totalPrice;
  final String orderStatus;    // حالة الطلب (Confirmed/Pending/etc)
  final OrderPaymentStatus paymentStatus;  // Enum
  final String statusLabel;
  final String paymentMethod;
  final PaymentType paymentType; // Enum
  final String fulfillmentType;
  final String currency;
  final MyOrderShop shop;
  final List<MyOrderItemSummary> items;

  // Computed Properties (Business Logic)
  bool get isOnlinePayment => paymentType == PaymentType.online;

  bool get canResumePayment => isOnlinePayment && 
                              (paymentStatus == OrderPaymentStatus.unpaid || 
                               paymentStatus == OrderPaymentStatus.pending);

  MyOrderData({
    required this.id,
    required this.orderNumber,
    required this.date,
    required this.totalPrice,
    required this.orderStatus,
    required this.paymentStatus,
    required this.statusLabel,
    required this.paymentMethod,
    required this.paymentType,
    required this.fulfillmentType,
    required this.currency,
    required this.shop,
    required this.items,
  });

  factory MyOrderData.fromJson(Map<String, dynamic> json) {
    return MyOrderData(
      id: json['id'] ?? 0,
      orderNumber: json['order_number']?.toString() ?? json['ref_no']?.toString() ?? '',
      date: json['placed_at']?.toString() ?? json['created_at']?.toString() ?? json['date']?.toString() ?? '',
      totalPrice: json['total']?.toString() ?? json['total_price']?.toString() ?? '0.00',
      orderStatus: json['status']?.toString() ?? 'pending',
      paymentStatus: OrderPaymentStatus.fromString(json['payment_status']?.toString()),
      statusLabel: json['status_label']?.toString() ?? json['status']?.toString() ?? '',
      paymentMethod: json['payment_method_name']?.toString() ?? json['payment_method']?.toString() ?? '',
      paymentType: PaymentType.fromString(json['payment_method_name']?.toString() ?? json['payment_method']?.toString()),
      fulfillmentType: json['fulfillment_type']?.toString() ?? '',
      currency: json['currency']?.toString() ?? '',
      shop: MyOrderShop.fromJson(
        json['shop'] is Map<String, dynamic>
            ? json['shop'] as Map<String, dynamic>
            : json['store'] is Map<String, dynamic>
                ? json['store'] as Map<String, dynamic>
                : <String, dynamic>{},
      ),
      items: (json['items'] as List<dynamic>? ?? const [])
          .map((e) => MyOrderItemSummary.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }
}

class MyOrderShop {
  final int id;
  final String name;
  final String? logoUrl;
  final String? slug;

  MyOrderShop({
    required this.id,
    required this.name,
    this.logoUrl,
    this.slug,
  });

  factory MyOrderShop.fromJson(Map<String, dynamic> json) {
    return MyOrderShop(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      logoUrl: json['logo']?.toString() ?? json['logo_url']?.toString(),
      slug: json['slug']?.toString(),
    );
  }
}

class MyOrderItemSummary {
  final int quantity;
  final String? image;

  MyOrderItemSummary({
    required this.quantity,
    this.image,
  });

  factory MyOrderItemSummary.fromJson(Map<String, dynamic> json) {
    final product = json['product'] is Map<String, dynamic> ? json['product'] as Map<String, dynamic> : <String, dynamic>{};
    return MyOrderItemSummary(
      quantity: json['quantity'] ?? 0,
      image: json['image']?.toString() ?? product['image']?.toString(),
    );
  }
}
