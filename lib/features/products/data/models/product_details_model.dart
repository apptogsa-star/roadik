class ProductDetailsResponse {
  final bool status;
  final String message;
  final ProductDetails data;

  ProductDetailsResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ProductDetailsResponse.fromJson(Map<String, dynamic> json) {
    return ProductDetailsResponse(
      status: json['status'] == true,
      message: json['message']?.toString() ?? '',
      data: ProductDetails.fromJson(
        json['data'] is Map<String, dynamic> ? json['data'] as Map<String, dynamic> : <String, dynamic>{},
      ),
    );
  }
}

class ProductDetails {
  final int id;
  final String name;
  final String slug;
  final String? cover;
  final String description;
  final double price;
  final int views;
  final bool isAvailable;
  final String availabilityMessage;
  final double avgRating;
  final bool isFavorite;
  final bool isInCart;
  final ProductShop? shop;
  final ProductCategory? category;
  final List<ProductGeneralImage> generalImages;
  final List<MeatType> meatTypes;
  final List<ProductReview> evaluations;
  final int? defaultVariantId;
  final String type; // 'simple', 'variable', 'measurable'
  final String? measurableMode;
  final MeasurableQuantity? measurableQuantity;
  final List<VariantAttribute> variantAttributes;
  final List<ProductVariant> productVariants;

  ProductDetails({
    required this.id,
    required this.name,
    required this.slug,
    this.cover,
    required this.description,
    required this.price,
    required this.views,
    required this.isAvailable,
    required this.availabilityMessage,
    required this.avgRating,
    required this.isFavorite,
    required this.isInCart,
    this.shop,
    this.category,
    required this.generalImages,
    required this.meatTypes, // Legacy, keeping for compatibility if needed elsewhere
    required this.evaluations,
    this.defaultVariantId,
    this.type = 'simple',
    this.measurableMode,
    this.measurableQuantity,
    this.variantAttributes = const [],
    this.productVariants = const [],
  });

  factory ProductDetails.fromJson(Map<String, dynamic> json) {
    final pricing = json['pricing'] is Map<String, dynamic> ? json['pricing'] as Map<String, dynamic> : <String, dynamic>{};
    final imagesList = (json['images'] as List<dynamic>? ?? json['gallery'] as List<dynamic>? ?? const []);
    final images = imagesList.map((item) {
      if (item is String) {
        return ProductGeneralImage(id: 0, url: item, sortOrder: 0);
      }
      return ProductGeneralImage.fromJson(Map<String, dynamic>.from(item as Map));
    }).toList();

    return ProductDetails(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      cover: json['cover']?.toString() ?? json['image']?.toString(),
      description: json['description']?.toString() ?? '',
      price: () {
        // Top-level price first, then default_variant.price (measurable products)
        final defaultVariantPrice = json['default_variant'] is Map
            ? (json['default_variant'] as Map)['price']?.toString()
            : null;
        return double.tryParse(
              json['price']?.toString() ??
              json['price_per_unit']?.toString() ??
              json['unit_price']?.toString() ??
              pricing['price']?.toString() ??
              pricing['price_per_unit']?.toString() ??
              defaultVariantPrice ?? '0') ?? 0;
      }(),
      views: json['views'] ?? 0,
      isAvailable: json['is_available'] == true ||
          json['is_available'] == 1 ||
          json['in_stock'] == true ||
          (json['default_variant'] != null && json['default_variant']['in_stock'] == true),
      availabilityMessage: json['availability_message']?.toString() ?? '',
      avgRating: double.tryParse(json['avg_rating']?.toString() ?? '0') ?? 0,
      isFavorite: json['is_favorite'] == true || json['is_favorite'] == 1,
      isInCart: json['is_in_cart'] == true || json['is_in_cart'] == 1,
      shop: json['brand'] != null
          ? ProductShop.fromJson(Map<String, dynamic>.from(json['brand'] as Map))
          : (json['shop'] != null ? ProductShop.fromJson(Map<String, dynamic>.from(json['shop'] as Map)) : null),
      category: json['category'] != null
          ? ProductCategory.fromJson(Map<String, dynamic>.from(json['category'] as Map))
          : (json['categories'] is List && (json['categories'] as List).isNotEmpty
              ? ProductCategory.fromJson(Map<String, dynamic>.from((json['categories'] as List).first as Map))
              : null),
      generalImages: images,
      meatTypes: _parseVariants(json), // Legacy compatibility
      evaluations: (json['reviews'] as List<dynamic>? ?? json['product_evaluations'] as List<dynamic>? ?? const [])
          .map((item) => ProductReview.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      defaultVariantId: json['default_variant_id'],
      type: json['type']?.toString() ?? 'simple',
      measurableMode: json['measurable_mode']?.toString(),
      measurableQuantity: json['measurable_quantity'] != null 
          ? MeasurableQuantity.fromJson(Map<String, dynamic>.from(json['measurable_quantity'] as Map))
          : null,
      variantAttributes: json['variant_picker'] != null && json['variant_picker']['attributes'] != null
          ? (json['variant_picker']['attributes'] as List<dynamic>)
              .map((e) => VariantAttribute.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList()
          : const [],
      productVariants: (json['variants'] as List<dynamic>? ?? [])
          .map((e) => ProductVariant.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  List<MeatType> get colors => meatTypes;

  static List<MeatType> _parseVariants(Map<String, dynamic> json) {
    final variants = (json['variants'] as List<dynamic>? ?? const [])
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();

    if (variants.isEmpty) {
      final defaultVariantId = json['default_variant_id'];
      return [
        MeatType(
          id: 0,
          name: '',
          code: '#FFFFFF',
          images: const [],
          cuts: [
            MeatCut(
              cutId: defaultVariantId is int ? defaultVariantId : 0,
              name: '',
              price: double.tryParse(
                    json['price']?.toString() ??
                        (json['pricing'] is Map ? json['pricing']['price']?.toString() : '0') ??
                        '0',
                  ) ??
                  0,
              stock: json['in_stock'] == true ? 1 : 0,
            ),
          ],
        ),
      ];
    }

    final variantPicker = json['variant_picker'];
    if (variantPicker != null && variantPicker['attributes'] != null && (variantPicker['attributes'] as List).isNotEmpty) {
      final attributes = (variantPicker['attributes'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      
      final firstAttr = attributes.first;
      final firstAttrValues = (firstAttr['values'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      
      Map<String, dynamic>? secondAttr;
      if (attributes.length > 1) {
        secondAttr = attributes[1];
      }

      List<MeatType> types = [];
      for (var val in firstAttrValues) {
        final matchingVariants = variants.where((v) {
          final attrs = (v['attributes'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
          return attrs.any((a) => a['attribute_id'] == firstAttr['id'] && a['value_id'] == val['id']);
        }).toList();

        if (matchingVariants.isNotEmpty) {
          List<MeatCut> cuts = matchingVariants.map((v) {
             String cutName = '';
             if (secondAttr != null) {
                final attrs = (v['attributes'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
                final matchingAttr = attrs.firstWhere((a) => a['attribute_id'] == secondAttr!['id'], orElse: () => <String, dynamic>{});
                cutName = matchingAttr['value']?.toString() ?? v['name']?.toString() ?? '';
             } else {
                cutName = val['label']?.toString() ?? '';
             }

             return MeatCut(
                cutId: v['id'] ?? 0,
                name: cutName.isNotEmpty ? cutName : (v['name']?.toString() ?? ''),
                price: double.tryParse(v['price']?.toString() ?? '0') ?? 0,
                stock: v['in_stock'] == true ? 1 : 0,
             );
          }).toList();

          // Try to get images from the first matching variant
          List<MeatTypeImage> typeImages = [];
          if (matchingVariants.first['images'] != null && (matchingVariants.first['images'] as List).isNotEmpty) {
             typeImages = (matchingVariants.first['images'] as List).asMap().entries.map((e) => MeatTypeImage(
                id: e.key,
                url: e.value.toString(),
                sortOrder: e.key
             )).toList();
          }

          types.add(MeatType(
            id: val['id'] ?? 0,
            name: val['label']?.toString() ?? '',
            code: val['hex']?.toString() ?? '#FFFFFF',
            images: typeImages,
            cuts: cuts,
          ));
        }
      }
      return types;
    }

    // Fallback if no variant_picker but variants exist
    return [
      MeatType(
        id: 0,
        name: '',
        code: '#FFFFFF',
        images: const [],
        cuts: variants
            .map(
              (variant) => MeatCut(
                cutId: variant['id'] ?? 0,
                name: variant['name']?.toString() ?? '',
                price: double.tryParse(variant['price']?.toString() ?? '0') ?? 0,
                stock: variant['stock'] ?? (variant['in_stock'] == true ? 1 : 0),
              ),
            )
            .toList(),
      ),
    ];
  }
}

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

  ProductReview({this.user, required this.comment, required this.rating, required this.at});

  factory ProductReview.fromJson(Map<String, dynamic> json) {
    return ProductReview(
      user: json['user'] != null ? ProductReviewUser.fromJson(Map<String, dynamic>.from(json['user'] as Map)) : null,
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
      quantityStep: double.tryParse(json['quantity_step']?.toString() ?? '1.0') ?? 1.0,
      minOrderQty: double.tryParse(json['min_order_qty']?.toString() ?? '1.0') ?? 1.0,
      maxOrderQty: double.tryParse(json['max_order_qty']?.toString() ?? '100.0') ?? 100.0,
      defaultOrderQty: double.tryParse(json['default_order_qty']?.toString() ?? '1.0') ?? 1.0,
      pricePerUnit: double.tryParse(
        json['price_per_unit']?.toString() ??
        json['price']?.toString() ?? ''),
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
          .map((item) => VariantAttributeValue.fromJson(Map<String, dynamic>.from(item as Map)))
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
      images: (json['images'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      attributes: (json['attributes'] as List<dynamic>? ?? [])
          .map((item) => ProductVariantAttribute.fromJson(Map<String, dynamic>.from(item as Map)))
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
