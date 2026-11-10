import 'package:equatable/equatable.dart';
import '../../../../core/enums/payment_enums.dart';

class CheckoutContextEntity extends Equatable {
  final CartEntity? cart;
  final List<ShippingMethodEntity>? shippingMethods;
  final List<PaymentMethodEntity>? paymentMethods;
  final List<CityEntity>? cities;
  final List<PickupWarehouseEntity>? pickupWarehouses;
  final List<String>? fulfillmentTypes;
  final String? guestToken;

  const CheckoutContextEntity({
    this.cart,
    this.shippingMethods,
    this.paymentMethods,
    this.cities,
    this.pickupWarehouses,
    this.fulfillmentTypes,
    this.guestToken,
  });

  @override
  List<Object?> get props => [
        cart,
        shippingMethods,
        paymentMethods,
        cities,
        pickupWarehouses,
        fulfillmentTypes,
        guestToken,
      ];
}

class CartEntity extends Equatable {
  final num? subtotal;
  final num? discount;
  final num? total;
  final String? currency;

  const CartEntity({this.subtotal, this.discount, this.total, this.currency});

  @override
  List<Object?> get props => [subtotal, discount, total, currency];
}

class ShippingMethodEntity extends Equatable {
  final int? id;
  final String? name;
  final String? type;
  final String? provider; // Added

  const ShippingMethodEntity({this.id, this.name, this.type, this.provider});

  @override
  List<Object?> get props => [id, name, type, provider];
}

class PaymentMethodEntity extends Equatable {
  final int? id;
  final String? code;
  final String? name;
  final String? description; // Added
  final String? imageUrl;
  final bool? isOnline;
  final String? uiVariant;

  const PaymentMethodEntity({
    this.id,
    this.code,
    this.name,
    this.description,
    this.imageUrl,
    this.isOnline,
    this.uiVariant,
  });

  @override
  List<Object?> get props => [id, code, name, description, imageUrl, isOnline, uiVariant];
}

class CityEntity extends Equatable {
  final int? id;
  final String? name;

  const CityEntity({this.id, this.name});

  @override
  List<Object?> get props => [id, name];
}

class AreaEntity extends Equatable {
  final int? id;
  final String? name;

  const AreaEntity({this.id, this.name});

  @override
  List<Object?> get props => [id, name];
}

class PickupWarehouseEntity extends Equatable {
  final int? id;
  final String? name;
  final String? city;
  final String? address;
  final double? lat;
  final double? lng;

  const PickupWarehouseEntity({
    this.id,
    this.name,
    this.city,
    this.address,
    this.lat,
    this.lng,
  });

  @override
  List<Object?> get props => [id, name, city, address, lat, lng];
}

class ShippingQuoteEntity extends Equatable {
  final num? shippingPrice;
  final num? estimatedTotal;
  final String? currency;

  const ShippingQuoteEntity({
    this.shippingPrice,
    this.estimatedTotal,
    this.currency,
  });

  @override
  List<Object?> get props => [shippingPrice, estimatedTotal, currency];
}

class PlaceOrderEntity extends Equatable {
  final int? orderId;
  final String? orderNumber;
  final String? status;
  final OrderPaymentStatus paymentStatus; // Added
  final num? total;
  final String? currency;
  final String? redirectUrl;
  final Map<String, dynamic>? moyasarInline;

  const PlaceOrderEntity({
    this.orderId,
    this.orderNumber,
    this.status,
    this.paymentStatus = OrderPaymentStatus.unknown,
    this.total,
    this.currency,
    this.redirectUrl,
    this.moyasarInline,
  });

  @override
  List<Object?> get props => [
        orderId,
        orderNumber,
        status,
        paymentStatus,
        total,
        currency,
        redirectUrl,
        moyasarInline,
      ];
}
