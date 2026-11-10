import 'package:roadik/core/utils/app_strings.dart';

class OrderDetailsResponse {
  final bool status;
  final InvoiceData data;

  OrderDetailsResponse({required this.status, required this.data});

  factory OrderDetailsResponse.fromJson(Map<String, dynamic> json) {
    return OrderDetailsResponse(
      status: json['status'] == true,
      data: InvoiceData.fromJson(
        json['data'] is Map<String, dynamic> ? json['data'] as Map<String, dynamic> : <String, dynamic>{},
      ),
    );
  }
}

class InvoiceData {
  final int id;
  final String refNo;
  final String date;
  final String paymentMethod;
  final String paymentMethodCode;
  final String paymentStatus;
  final String status;
  final String statusLabel;
  final List<Milestone> milestones;
  final List<TimelineEntry> timeline;
  final InvoiceShop shop;
  final InvoiceAddress address;
  final List<InvoiceItem> items;
  final InvoiceBreakdown breakdown;
  final String fulfillmentType;
  final String? invoiceUrl;
  final String? phone;
  final String? name;
  final String? email;

  InvoiceData({
    required this.id,
    required this.refNo,
    required this.date,
    required this.paymentMethod,
    required this.paymentMethodCode,
    required this.paymentStatus,
    required this.status,
    required this.statusLabel,
    required this.milestones,
    required this.timeline,
    required this.shop,
    required this.address,
    required this.items,
    required this.breakdown,
    required this.fulfillmentType,
    this.invoiceUrl,
    this.phone,
    this.name,
    this.email,
  });

  factory InvoiceData.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List<dynamic>? ?? const [])
        .map((i) => InvoiceItem.fromJson(Map<String, dynamic>.from(i as Map)))
        .toList();

    final timelineList = (json['timeline'] as List<dynamic>? ?? const [])
        .map((t) => TimelineEntry.fromJson(Map<String, dynamic>.from(t as Map)))
        .toList();

    final total = json['total']?.toString() ?? '0.00';
    final discount = json['discount']?.toString() ?? '0.00';
    final couponDiscount = json['coupon_discount']?.toString() ?? '0';
    final delivery = json['shipping_cost']?.toString() ?? json['delivery_price']?.toString() ?? '0.00';
    final currency = json['currency']?.toString() ?? 'SAR';

    // address_snapshot takes priority for delivery address data
    final addressSnapshot = json['address_snapshot'] is Map<String, dynamic>
        ? json['address_snapshot'] as Map<String, dynamic>
        : <String, dynamic>{};

    // shop/warehouse: warehouse is used for pickup, shop/store for seller info
    final Map<String, dynamic> shopData;
    if (json['warehouse'] is Map<String, dynamic>) {
      shopData = json['warehouse'] as Map<String, dynamic>;
    } else if (json['shop'] is Map<String, dynamic>) {
      shopData = json['shop'] as Map<String, dynamic>;
    } else if (json['store'] is Map<String, dynamic>) {
      shopData = json['store'] as Map<String, dynamic>;
    } else {
      shopData = <String, dynamic>{};
    }

    return InvoiceData(
      id: json['id'] ?? 0,
      refNo: json['order_number']?.toString() ?? json['ref_no']?.toString() ?? '',
      date: json['placed_at']?.toString() ?? json['created_at']?.toString() ?? json['date']?.toString() ?? '',
      paymentMethod: json['payment_method']?.toString() ?? '',
      paymentMethodCode: json['payment_method_code']?.toString() ?? '',
      paymentStatus: json['payment_status']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      statusLabel: json['status_label']?.toString() ?? json['status']?.toString() ?? '',
      milestones: _buildMilestones(json['status']?.toString() ?? ''),
      timeline: timelineList,
      shop: InvoiceShop.fromJson(shopData),
      address: addressSnapshot.isNotEmpty
          ? InvoiceAddress.fromAddressSnapshot(addressSnapshot)
          : InvoiceAddress.fromJson(json),
      items: items,
      breakdown: InvoiceBreakdown(
        subtotal: json['subtotal']?.toString() ?? total,
        delivery: delivery,
        discount: discount,
        couponDiscount: couponDiscount,
        total: total,
        currency: currency,
      ),
      fulfillmentType: json['fulfillment_type']?.toString() ?? 'delivery',
      invoiceUrl: json['invoice_url']?.toString(),
      phone: json['phone']?.toString(),
      name: json['name']?.toString(),
      email: json['email']?.toString(),
    );
  }

  static List<Milestone> _buildMilestones(String status) {
    final normalized = status.toLowerCase();

    // Cancelled state
    if (['cancelled', 'canceled'].contains(normalized)) {
      return [
        Milestone(labelKey: AppStrings.statusPlaced, done: true),
        Milestone(labelKey: AppStrings.statusCancelled, done: true, isActive: true, isCancelled: true),
      ];
    }

    bool isConfirmed = ['confirmed', 'paid'].contains(normalized);
    bool isPreparing = ['preparing', 'processing'].contains(normalized);
    bool isReadyToShip = ['ready_to_ship'].contains(normalized);
    bool isShipped = ['shipped', 'out_for_delivery'].contains(normalized);
    bool isDelivered = ['completed', 'delivered'].contains(normalized);

    bool confirmedDone = isConfirmed || isPreparing || isReadyToShip || isShipped || isDelivered;
    bool preparingDone = isPreparing || isReadyToShip || isShipped || isDelivered;
    bool readyToShipDone = isReadyToShip || isShipped || isDelivered;
    bool shippedDone = isShipped || isDelivered;
    bool deliveredDone = isDelivered;

    return [
      Milestone(labelKey: AppStrings.statusPlaced, done: true, isActive: normalized == 'pending' || normalized == ''),
      Milestone(labelKey: AppStrings.statusConfirmed, done: confirmedDone, isActive: isConfirmed),
      Milestone(labelKey: AppStrings.statusProcessing, done: preparingDone, isActive: isPreparing),
      Milestone(labelKey: AppStrings.statusReadyToShip, done: readyToShipDone, isActive: isReadyToShip),
      Milestone(labelKey: AppStrings.statusInTransit, done: shippedDone, isActive: isShipped),
      Milestone(labelKey: AppStrings.statusDelivered, done: deliveredDone, isActive: isDelivered),
    ];
  }
}

// ── Milestone (order progress step) ───────────────────────────────────────────
class Milestone {
  final String labelKey;
  final bool done;
  final bool isActive;
  final bool isCancelled;

  Milestone({
    required this.labelKey,
    required this.done,
    this.isActive = false,
    this.isCancelled = false,
  });
}

// ── Timeline entry (activity log from backend) ─────────────────────────────────
class TimelineEntry {
  final String status;
  final String note;
  final String at;

  TimelineEntry({required this.status, required this.note, required this.at});

  factory TimelineEntry.fromJson(Map<String, dynamic> json) {
    return TimelineEntry(
      status: json['status']?.toString() ?? '',
      note: json['note']?.toString() ?? '',
      at: json['at']?.toString() ?? '',
    );
  }
}

// ── Shop / Warehouse ──────────────────────────────────────────────────────────
class InvoiceShop {
  final int id;
  final String name;
  final String? address;
  final String? city;
  final String? logoUrl;
  final String? bannerUrl;
  final String? deliveryPrice;

  InvoiceShop({
    required this.id,
    required this.name,
    this.address,
    this.city,
    this.logoUrl,
    this.bannerUrl,
    this.deliveryPrice,
  });

  factory InvoiceShop.fromJson(Map<String, dynamic> json) {
    return InvoiceShop(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      address: json['address']?.toString(),
      city: json['city']?.toString(),
      logoUrl: json['logo']?.toString() ?? json['logo_url']?.toString(),
      bannerUrl: json['banner']?.toString() ?? json['banner_url']?.toString(),
      deliveryPrice: json['delivery_price']?.toString(),
    );
  }
}

// ── Delivery Address ──────────────────────────────────────────────────────────
class InvoiceAddress {
  final String governorate;
  final String state;
  final String district;
  final String street;
  final String buildingNo;
  final String apartmentNo;
  final String? details;
  final String fullAddress;
  final String? email;
  final String? phone;

  InvoiceAddress({
    required this.governorate,
    required this.state,
    required this.district,
    required this.street,
    required this.buildingNo,
    required this.apartmentNo,
    this.details,
    required this.fullAddress,
    this.email,
    this.phone,
  });

  factory InvoiceAddress.fromJson(Map<String, dynamic> json) {
    final address = json['address']?.toString() ?? '';
    return InvoiceAddress(
      governorate: json['governorate']?.toString() ?? '',
      state: json['state']?.toString() ?? json['city']?.toString() ?? '',
      district: json['district']?.toString() ?? json['area']?.toString() ?? '',
      street: json['street']?.toString() ?? address,
      buildingNo: json['building_no']?.toString() ?? '',
      apartmentNo: json['apartment_no']?.toString() ?? '',
      details: json['delivery_instructions']?.toString() ?? json['details']?.toString(),
      fullAddress: address,
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
    );
  }

  /// Parse from the nested address_snapshot object (new API format)
  factory InvoiceAddress.fromAddressSnapshot(Map<String, dynamic> snap) {
    final address = snap['address']?.toString() ?? '';
    return InvoiceAddress(
      governorate: '',
      state: snap['city']?.toString() ?? '',
      district: snap['area']?.toString() ?? '',
      street: address,
      buildingNo: '',
      apartmentNo: '',
      details: snap['delivery_instructions']?.toString(),
      fullAddress: address,
      email: snap['email']?.toString(),
      phone: snap['phone']?.toString(),
    );
  }
}

// ── Order Item ────────────────────────────────────────────────────────────────
class InvoiceItem {
  final int id;
  final String name;
  final String price;
  final int quantity;
  final String? image;
  final String? slug;

  InvoiceItem({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
    this.image,
    this.slug,
  });

  factory InvoiceItem.fromJson(Map<String, dynamic> json) {
    final product = json['product'] is Map<String, dynamic> ? json['product'] as Map<String, dynamic> : <String, dynamic>{};
    return InvoiceItem(
      id: json['id'] ?? product['id'] ?? 0,
      // API returns product_name, fallback chain for older formats
      name: json['product_name']?.toString() ?? json['name']?.toString() ?? product['name']?.toString() ?? '',
      price: json['price']?.toString() ?? json['unit_price']?.toString() ?? '0.00',
      // API uses requested_quantity, fallback to quantity
      quantity: (json['requested_quantity'] ?? json['quantity'] ?? 0) as int,
      // API returns product_image, fallback chain
      image: json['product_image']?.toString() ?? json['image']?.toString() ?? product['image']?.toString(),
      slug: json['product_slug']?.toString() ?? json['slug']?.toString() ?? product['slug']?.toString(),
    );
  }
}

// ── Price Breakdown ───────────────────────────────────────────────────────────
class InvoiceBreakdown {
  final String subtotal;
  final String delivery;
  final String discount;
  final String couponDiscount;
  final String total;
  final String currency;

  InvoiceBreakdown({
    required this.subtotal,
    required this.delivery,
    required this.discount,
    required this.couponDiscount,
    required this.total,
    this.currency = 'SAR',
  });
}
