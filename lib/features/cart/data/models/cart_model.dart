import 'coupon_model.dart';

class CartResponse {
  final bool status;
  final String message;
  final List<CartShopGroup> data;
  final double subtotal;
  final double discount;
  final double total;
  final String currency;
  final Coupon? appliedCoupon;

  CartResponse({
    required this.status,
    required this.message,
    required this.data,
    required this.subtotal,
    required this.discount,
    required this.total,
    required this.currency,
    this.appliedCoupon,
  });

  factory CartResponse.fromJson(Map<String, dynamic> json) {
    final payload = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : <String, dynamic>{};
    final items = (payload['items'] as List<dynamic>? ?? [])
        .map((item) => CartProduct.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();

    return CartResponse(
      status: json['status'] == true,
      message: json['message']?.toString() ?? '',
      data: items.isEmpty
          ? const []
          : [
              CartShopGroup(
                shop: const CartShop(id: 0, name: '', slug: ''),
                products: items,
              ),
            ],
      subtotal: double.tryParse(payload['subtotal']?.toString() ?? '0') ?? 0,
      discount: double.tryParse(payload['discount']?.toString() ?? '0') ?? 0,
      total: double.tryParse(payload['total']?.toString() ?? '0') ?? 0,
      currency: payload['currency']?.toString() ?? '',
      appliedCoupon: payload['coupon'] != null && payload['coupon'] is Map<String, dynamic>
          ? Coupon.fromJson(payload['coupon'] as Map<String, dynamic>)
          : null,
    );
  }
}

class CartShopGroup {
  final CartShop shop;
  final List<CartProduct> products;

  const CartShopGroup({required this.shop, required this.products});
}

class CartShop {
  final int id;
  final String name;
  final String? logo;
  final String slug;

  const CartShop({
    required this.id,
    required this.name,
    this.logo,
    required this.slug,
  });
}

class CartProduct {
  final int id;
  final int productId;
  final int? variantId;
  final String name;
  final double price;
  final double lineTotal;
  final String? cover;
  final int quantity;
  final String slug;
  final String? sku;
  final bool isMeasurable;
  final String? sellingUnit;
  final List<CartProductAttribute> attributes;

  const CartProduct({
    required this.id,
    required this.productId,
    this.variantId,
    required this.name,
    required this.price,
    required this.lineTotal,
    this.cover,
    required this.quantity,
    required this.slug,
    this.sku,
    this.isMeasurable = false,
    this.sellingUnit,
    this.attributes = const [],
  });

  factory CartProduct.fromJson(Map<String, dynamic> json) {
    final unitPrice = double.tryParse(
          json['unit_price']?.toString() ?? json['price']?.toString() ?? '0',
        ) ??
        0;
    return CartProduct(
      id: json['id'] ?? 0,
      productId: json['product_id'] ?? 0,
      variantId: json['variant_id'],
      name: json['product_name']?.toString() ?? json['name']?.toString() ?? '',
      price: unitPrice,
      lineTotal: double.tryParse(json['line_total']?.toString() ?? '0') ?? unitPrice,
      cover: json['product_image']?.toString() ?? json['cover']?.toString(),
      quantity: json['quantity'] ?? 1,
      slug: json['product_slug']?.toString() ?? json['slug']?.toString() ?? '',
      sku: json['sku']?.toString(),
      isMeasurable: json['is_measurable'] == true || json['is_measurable'] == 1,
      sellingUnit: json['selling_unit']?.toString(),
      attributes: (json['attributes'] as List<dynamic>? ?? [])
          .map((a) => CartProductAttribute.fromJson(Map<String, dynamic>.from(a as Map)))
          .toList(),
    );
  }
}

class CartProductAttribute {
  final int attributeId;
  final String attributeName;
  final int valueId;
  final String value;

  const CartProductAttribute({
    required this.attributeId,
    required this.attributeName,
    required this.valueId,
    required this.value,
  });

  factory CartProductAttribute.fromJson(Map<String, dynamic> json) {
    return CartProductAttribute(
      attributeId: json['attribute_id'] ?? 0,
      attributeName: json['attribute_name']?.toString() ?? '',
      valueId: json['value_id'] ?? 0,
      value: json['value']?.toString() ?? '',
    );
  }
}
