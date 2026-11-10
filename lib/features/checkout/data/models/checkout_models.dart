import '../../domain/entities/checkout_entities.dart';
import '../../../../core/enums/payment_enums.dart';

class CheckoutMeta {
  final String? guestToken;

  CheckoutMeta({this.guestToken});

  factory CheckoutMeta.fromJson(Map<String, dynamic> json) {
    return CheckoutMeta(
      guestToken: json['guest_token'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'guest_token': guestToken,
    };
  }
}

class CheckoutCart {
  final num? subtotal;
  final num? discount;
  final num? total;
  final String? currency;

  CheckoutCart({
    this.subtotal,
    this.discount,
    this.total,
    this.currency,
  });

  factory CheckoutCart.fromJson(Map<String, dynamic> json) {
    return CheckoutCart(
      subtotal: json['subtotal'] as num?,
      discount: json['discount'] as num?,
      total: json['total'] as num?,
      currency: json['currency'] as String?,
    );
  }
}

class ShippingMethod {
  final int? id;
  final String? name;
  final String? type;
  final String? provider;

  ShippingMethod({
    this.id,
    this.name,
    this.type,
    this.provider,
  });

  factory ShippingMethod.fromJson(Map<String, dynamic> json) {
    return ShippingMethod(
      id: json['id'] as int?,
      name: json['name'] as String?,
      type: json['type'] as String?,
      provider: json['provider'] as String?,
    );
  }

  ShippingMethodEntity toEntity() => ShippingMethodEntity(
        id: id,
        name: name,
        type: type,
        provider: provider,
      );
}

class PaymentMethod {
  final int? id;
  final String? code;
  final String? name;
  final String? description;
  final String? imageUrl;
  final String? type;
  final bool? isOnline;
  final bool? isOffline;
  final String? uiVariant;
  final bool? isMoyasarEmbedded;
  final bool? isPaytabsEmbedded;

  PaymentMethod({
    this.id,
    this.code,
    this.name,
    this.description,
    this.imageUrl,
    this.type,
    this.isOnline,
    this.isOffline,
    this.uiVariant,
    this.isMoyasarEmbedded,
    this.isPaytabsEmbedded,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      id: json['id'] as int?,
      code: json['code'] as String?,
      name: json['name'] as String?,
      description: json['description'] as String?,
      imageUrl: json['image_url'] as String?,
      type: json['type'] as String?,
      isOnline: json['is_online'] as bool?,
      isOffline: json['is_offline'] as bool?,
      uiVariant: json['ui_variant'] as String?,
      isMoyasarEmbedded: json['is_moyasar_embedded'] as bool?,
      isPaytabsEmbedded: json['is_paytabs_embedded'] as bool?,
    );
  }

  PaymentMethodEntity toEntity() => PaymentMethodEntity(
        id: id,
        code: code,
        name: name,
        description: description,
        imageUrl: imageUrl,
        isOnline: isOnline,
        uiVariant: uiVariant,
      );
}

class City {
  final int? id;
  final String? name;

  City({this.id, this.name});

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      id: json['id'] as int?,
      name: json['name'] as String?,
    );
  }

  CityEntity toEntity() => CityEntity(id: id, name: name);
}

class Area {
  final int? id;
  final String? name;

  Area({this.id, this.name});

  factory Area.fromJson(Map<String, dynamic> json) {
    return Area(
      id: json['id'] as int?,
      name: json['name'] as String?,
    );
  }

  AreaEntity toEntity() => AreaEntity(id: id, name: name);
}

class PickupWarehouse {
  final int? id;
  final String? name;
  final String? city;
  final String? address;
  final num? lat;
  final num? lng;

  PickupWarehouse({
    this.id,
    this.name,
    this.city,
    this.address,
    this.lat,
    this.lng,
  });

  factory PickupWarehouse.fromJson(Map<String, dynamic> json) {
    return PickupWarehouse(
      id: json['id'] as int?,
      name: json['name'] as String?,
      city: json['city'] as String?,
      address: json['address'] as String?,
      lat: json['lat'] as num?,
      lng: json['lng'] as num?,
    );
  }

  PickupWarehouseEntity toEntity() => PickupWarehouseEntity(
        id: id,
        name: name,
        city: city,
        address: address,
        lat: lat?.toDouble(),
        lng: lng?.toDouble(),
      );
}

class CheckoutContextData {
  final CheckoutCart? cart;
  final List<ShippingMethod>? shippingMethods;
  final List<PaymentMethod>? paymentMethods;
  final List<City>? cities;
  final List<PickupWarehouse>? pickupWarehouses;
  final List<String>? fulfillmentTypes;

  CheckoutContextData({
    this.cart,
    this.shippingMethods,
    this.paymentMethods,
    this.cities,
    this.pickupWarehouses,
    this.fulfillmentTypes,
  });

  factory CheckoutContextData.fromJson(Map<String, dynamic> json) {
    return CheckoutContextData(
      cart: json['cart'] != null ? CheckoutCart.fromJson(json['cart']) : null,
      shippingMethods: (json['shipping_methods'] as List?)
          ?.map((e) => ShippingMethod.fromJson(e))
          .toList(),
      paymentMethods: (json['payment_methods'] as List?)
          ?.map((e) => PaymentMethod.fromJson(e))
          .toList(),
      cities: (json['cities'] as List?)?.map((e) => City.fromJson(e)).toList(),
      pickupWarehouses: (json['pickup_warehouses'] as List?)
          ?.map((e) => PickupWarehouse.fromJson(e))
          .toList(),
      fulfillmentTypes: (json['fulfillment_types'] as List?)
          ?.map((e) => e as String)
          .toList(),
    );
  }
}

class CheckoutContextResponse {
  final bool status;
  final String? message;
  final CheckoutContextData? data;
  final CheckoutMeta? meta;

  CheckoutContextResponse({
    required this.status,
    this.message,
    this.data,
    this.meta,
  });

  factory CheckoutContextResponse.fromJson(Map<String, dynamic> json) {
    return CheckoutContextResponse(
      status: json['status'] ?? false,
      message: json['message'] as String?,
      data: json['data'] != null ? CheckoutContextData.fromJson(json['data']) : null,
      meta: json['meta'] != null ? CheckoutMeta.fromJson(json['meta']) : null,
    );
  }
}

class AreasResponse {
  final bool status;
  final String? message;
  final List<Area>? data;
  final CheckoutMeta? meta;

  AreasResponse({
    required this.status,
    this.message,
    this.data,
    this.meta,
  });

  factory AreasResponse.fromJson(Map<String, dynamic> json) {
    return AreasResponse(
      status: json['status'] ?? false,
      message: json['message'] as String?,
      data: (json['data'] as List?)?.map((e) => Area.fromJson(e)).toList(),
      meta: json['meta'] != null ? CheckoutMeta.fromJson(json['meta']) : null,
    );
  }
}

class ShippingQuoteData {
  final num? shippingPrice;
  final bool? meetsMinOrder;
  final int? fulfillmentWarehouseId;
  final num? estimatedTotal;
  final String? currency;

  ShippingQuoteData({
    this.shippingPrice,
    this.meetsMinOrder,
    this.fulfillmentWarehouseId,
    this.estimatedTotal,
    this.currency,
  });

  factory ShippingQuoteData.fromJson(Map<String, dynamic> json) {
    return ShippingQuoteData(
      shippingPrice: json['shipping_price'] as num?,
      meetsMinOrder: json['meets_min_order'] as bool?,
      fulfillmentWarehouseId: json['fulfillment_warehouse_id'] as int?,
      estimatedTotal: json['estimated_total'] as num?,
      currency: json['currency'] as String?,
    );
  }
}

class ShippingQuoteResponse {
  final bool status;
  final String? message;
  final ShippingQuoteData? data;
  final Map<String, dynamic>? errors;
  final CheckoutMeta? meta;

  ShippingQuoteResponse({
    required this.status,
    this.message,
    this.data,
    this.errors,
    this.meta,
  });

  factory ShippingQuoteResponse.fromJson(Map<String, dynamic> json) {
    return ShippingQuoteResponse(
      status: json['status'] ?? false,
      message: json['message'] as String?,
      data: json['data'] != null ? ShippingQuoteData.fromJson(json['data']) : null,
      errors: json['errors'] as Map<String, dynamic>?,
      meta: json['meta'] != null ? CheckoutMeta.fromJson(json['meta']) : null,
    );
  }
}

class PlaceOrderData {
  final int? orderId;
  final String? orderNumber;
  final String? status;
  final OrderPaymentStatus paymentStatus; // Enum
  final num? total;
  final String? currency;
  final String? redirectUrl;
  final Map<String, dynamic>? moyasarInline;
  final Map<String, dynamic>? paytabsInline;

  PlaceOrderData({
    this.orderId,
    this.orderNumber,
    this.status,
    this.paymentStatus = OrderPaymentStatus.unknown,
    this.total,
    this.currency,
    this.redirectUrl,
    this.moyasarInline,
    this.paytabsInline,
  });

  factory PlaceOrderData.fromJson(Map<String, dynamic> json) {
    return PlaceOrderData(
      orderId: json['order_id'] as int?,
      orderNumber: json['order_number'] as String?,
      status: json['status'] as String?,
      paymentStatus: OrderPaymentStatus.fromString(json['payment_status']?.toString()),
      total: json['total'] as num?,
      currency: json['currency'] as String?,
      redirectUrl: json['redirect_url']?.toString() ?? json['payment_url']?.toString() ?? json['url']?.toString(),
      moyasarInline: json['moyasar_inline'] is Map
          ? Map<String, dynamic>.from(json['moyasar_inline'] as Map)
          : null,
      paytabsInline: json['paytabs_inline'] is Map
          ? Map<String, dynamic>.from(json['paytabs_inline'] as Map)
          : null,
    );
  }

  PlaceOrderEntity toEntity() => PlaceOrderEntity(
        orderId: orderId,
        orderNumber: orderNumber,
        status: status,
        paymentStatus: paymentStatus,
        total: total,
        currency: currency,
        redirectUrl: redirectUrl,
        moyasarInline: moyasarInline,
      );
}

class PlaceOrderResponse {
  final bool status;
  final String? message;
  final PlaceOrderData? data;
  final Map<String, dynamic>? errors; // Map to hold 422 errors
  final CheckoutMeta? meta;

  PlaceOrderResponse({
    required this.status,
    this.message,
    this.data,
    this.errors,
    this.meta,
  });

  factory PlaceOrderResponse.fromJson(Map<String, dynamic> json) {
    return PlaceOrderResponse(
      status: json['status'] ?? false,
      message: json['message'] as String?,
      data: json['data'] != null ? PlaceOrderData.fromJson(json['data']) : null,
      errors: json['errors'] as Map<String, dynamic>?,
      meta: json['meta'] != null ? CheckoutMeta.fromJson(json['meta']) : null,
    );
  }
}
