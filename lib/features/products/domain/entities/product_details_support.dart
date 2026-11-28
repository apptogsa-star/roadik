class MeatType {
  final int id;
  final String name;
  final String code;
  final List<MeatTypeImage> images;
  final List<MeatCut> cuts;

  MeatType({
    required this.id,
    required this.name,
    required this.code,
    required this.images,
    required this.cuts,
  });

  List<MeatCut> get sizes => cuts;
}

class MeatTypeImage {
  final int id;
  final String url;
  final int sortOrder;

  MeatTypeImage({required this.id, required this.url, required this.sortOrder});
}

class MeatCut {
  final int cutId;
  final String name;
  final double price;
  final int stock;

  MeatCut({
    required this.cutId,
    required this.name,
    required this.price,
    required this.stock,
  });

  int get sizeId => cutId;
}

class ProductReview {
  final ProductReviewUser? user;
  final String comment;
  final int rating;
  final String at;

  ProductReview({
    this.user,
    required this.comment,
    required this.rating,
    required this.at,
  });

  factory ProductReview.fromJson(Map<String, dynamic> json) {
    return ProductReview(
      user: json['user'] != null
          ? ProductReviewUser.fromJson(
              Map<String, dynamic>.from(json['user'] as Map),
            )
          : null,
      comment: json['comment']?.toString() ?? '',
      rating: json['rating'] ?? 0,
      at: json['at']?.toString() ?? json['created_at']?.toString() ?? '',
    );
  }
}

class ProductReviewUser {
  final String name;
  final String? avatar;

  ProductReviewUser({required this.name, this.avatar});

  factory ProductReviewUser.fromJson(Map<String, dynamic> json) {
    return ProductReviewUser(
      name: json['name']?.toString() ?? '',
      avatar: json['avatar']?.toString(),
    );
  }
}

class ProductShop {
  final String name;
  final String slug;
  final String? logoUrl;

  ProductShop({required this.name, required this.slug, this.logoUrl});

  factory ProductShop.fromJson(Map<String, dynamic> json) {
    return ProductShop(
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      logoUrl: json['logo_url']?.toString() ?? json['logo']?.toString(),
    );
  }
}

class ProductCategory {
  final int id;
  final String name;
  final String slug;

  ProductCategory({required this.id, required this.name, required this.slug});

  factory ProductCategory.fromJson(Map<String, dynamic> json) {
    return ProductCategory(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
    );
  }
}

class ProductGeneralImage {
  final int id;
  final String url;
  final int sortOrder;

  ProductGeneralImage({
    required this.id,
    required this.url,
    required this.sortOrder,
  });

  factory ProductGeneralImage.fromJson(Map<String, dynamic> json) {
    return ProductGeneralImage(
      id: json['id'] ?? 0,
      url: json['url']?.toString() ?? json['image']?.toString() ?? '',
      sortOrder: json['sort_order'] ?? 0,
    );
  }
}

class MeasurableQuantity {
  final String sellingUnit;
  final double quantityStep;
  final double minOrderQty;
  final double maxOrderQty;
  final double defaultOrderQty;
  final double? pricePerUnit;

  MeasurableQuantity({
    required this.sellingUnit,
    required this.quantityStep,
    required this.minOrderQty,
    required this.maxOrderQty,
    required this.defaultOrderQty,
    this.pricePerUnit,
  });

  factory MeasurableQuantity.fromJson(Map<String, dynamic> json) {
    return MeasurableQuantity(
      sellingUnit: json['selling_unit']?.toString() ?? 'kg',
      quantityStep:
          double.tryParse(json['quantity_step']?.toString() ?? '1.0') ?? 1.0,
      minOrderQty:
          double.tryParse(json['min_order_qty']?.toString() ?? '1.0') ?? 1.0,
      maxOrderQty:
          double.tryParse(json['max_order_qty']?.toString() ?? '100.0') ??
          100.0,
      defaultOrderQty:
          double.tryParse(json['default_order_qty']?.toString() ?? '1.0') ??
          1.0,
      pricePerUnit: double.tryParse(
        json['price_per_unit']?.toString() ?? json['price']?.toString() ?? '',
      ),
    );
  }
}

class VariantAttribute {
  final int id;
  final String name;
  final String param;
  final bool isColor;
  final List<VariantAttributeValue> values;

  VariantAttribute({
    required this.id,
    required this.name,
    required this.param,
    required this.isColor,
    required this.values,
  });

  factory VariantAttribute.fromJson(Map<String, dynamic> json) {
    return VariantAttribute(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      param: json['param']?.toString() ?? '',
      isColor: json['isColor'] == true,
      values: (json['values'] as List<dynamic>? ?? [])
          .map(
            (item) => VariantAttributeValue.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
    );
  }
}

class VariantAttributeValue {
  final int id;
  final String label;
  final String? hex;
  final String slug;

  VariantAttributeValue({
    required this.id,
    required this.label,
    this.hex,
    required this.slug,
  });

  factory VariantAttributeValue.fromJson(Map<String, dynamic> json) {
    return VariantAttributeValue(
      id: json['id'] ?? 0,
      label: json['label']?.toString() ?? '',
      hex: json['hex']?.toString(),
      slug: json['slug']?.toString() ?? '',
    );
  }
}

class ProductVariant {
  final int id;
  final String sku;
  final bool isDefault;
  final double price;
  final double? originalPrice;
  final bool onSale;
  final bool inStock;
  final List<String> images;
  final List<ProductVariantAttribute> attributes;

  ProductVariant({
    required this.id,
    required this.sku,
    required this.isDefault,
    required this.price,
    this.originalPrice,
    required this.onSale,
    required this.inStock,
    required this.images,
    required this.attributes,
  });

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      id: json['id'] ?? 0,
      sku: json['sku']?.toString() ?? '',
      isDefault: json['is_default'] == true,
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0,
      originalPrice: double.tryParse(json['original_price']?.toString() ?? ''),
      onSale: json['on_sale'] == true,
      inStock: json['in_stock'] == true,
      images: (json['images'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      attributes: (json['attributes'] as List<dynamic>? ?? [])
          .map(
            (item) => ProductVariantAttribute.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
    );
  }
}

class ProductVariantAttribute {
  final int attributeId;
  final String attributeName;
  final int valueId;
  final String value;
  final String? hexColor;

  ProductVariantAttribute({
    required this.attributeId,
    required this.attributeName,
    required this.valueId,
    required this.value,
    this.hexColor,
  });

  factory ProductVariantAttribute.fromJson(Map<String, dynamic> json) {
    return ProductVariantAttribute(
      attributeId: json['attribute_id'] ?? 0,
      attributeName: json['attribute_name']?.toString() ?? '',
      valueId: json['value_id'] ?? 0,
      value: json['value']?.toString() ?? '',
      hexColor: json['hex_color']?.toString(),
    );
  }
}
