import 'package:roadik/features/products/domain/entities/home_product.dart';

export 'package:roadik/features/products/domain/entities/home_product.dart';

/// JSON adapter for product responses. The product itself stays a domain entity.
class ProductModel {
  static HomeProduct fromJson(Map<String, dynamic> json) {
    final pricing = json['pricing'] is Map<String, dynamic>
        ? json['pricing'] as Map<String, dynamic>
        : <String, dynamic>{};
    final brand = json['brand'] is Map
        ? Map<String, dynamic>.from(json['brand'] as Map)
        : null;
    final shopJson = json['shop'] is Map
        ? Map<String, dynamic>.from(json['shop'] as Map)
        : brand;

    return HomeProduct(
      id: _int(json['id']),
      shopId: _int(json['shop_id'] ?? brand?['id']),
      defaultVariantId: _nullableInt(json['default_variant_id']),
      categoryId: _nullableInt(json['category_id']),
      subCategoryId: _nullableInt(json['sub_category_id']),
      categoryName: json['category_name']?.toString(),
      name: (json['name'] ?? json['title'])?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      cover: (json['cover'] ?? json['image'])?.toString(),
      description: json['description']?.toString() ?? '',
      price: _double(json['price'] ?? pricing['price']),
      oldPrice: _nullableDouble(json['old_price'] ?? pricing['original_price']),
      discountPercentage: _double(json['discount_percentage']),
      views: _int(json['views']),
      isActive: _bool(json['is_active']),
      status: json['status']?.toString() ?? 'active',
      isAvailable: _bool(json['is_available']) || _bool(json['in_stock']),
      isLatest: _bool(json['is_latest']),
      availabilityMessage: json['availability_message']?.toString() ?? '',
      isFavorite: _bool(json['is_favorite']),
      isInCart: _bool(json['is_in_cart']),
      avgRating: _double(json['avg_rating']),
      shop: shopJson == null ? null : _shopFromJson(shopJson),
      type: json['type']?.toString(),
    );
  }

  static Map<String, dynamic> toJson(HomeProduct product) => {
    'id': product.id,
    'shop_id': product.shopId,
    'default_variant_id': product.defaultVariantId,
    'category_id': product.categoryId,
    'sub_category_id': product.subCategoryId,
    'category_name': product.categoryName,
    'name': product.name,
    'slug': product.slug,
    'cover': product.cover,
    'description': product.description,
    'price': product.price,
    'old_price': product.oldPrice,
    'discount_percentage': product.discountPercentage,
    'views': product.views,
    'is_active': product.isActive,
    'status': product.status,
    'is_available': product.isAvailable,
    'is_latest': product.isLatest,
    'availability_message': product.availabilityMessage,
    'is_favorite': product.isFavorite,
    'is_in_cart': product.isInCart,
    'avg_rating': product.avgRating,
    'shop': product.shop == null ? null : _shopToJson(product.shop!),
    'type': product.type,
  };

  static ProductShop _shopFromJson(Map<String, dynamic> json) => ProductShop(
    id: _int(json['id']),
    name: json['name']?.toString() ?? '',
    logoUrl: (json['logo_url'] ?? json['logo'])?.toString(),
    slug: json['slug']?.toString() ?? '',
  );

  static Map<String, dynamic> _shopToJson(ProductShop shop) => {
    'id': shop.id,
    'name': shop.name,
    'logo_url': shop.logoUrl,
    'slug': shop.slug,
  };

  static int _int(dynamic value) => int.tryParse(value?.toString() ?? '') ?? 0;
  static int? _nullableInt(dynamic value) =>
      value == null ? null : int.tryParse(value.toString());
  static double _double(dynamic value) =>
      double.tryParse(value?.toString() ?? '') ?? 0;
  static double? _nullableDouble(dynamic value) =>
      value == null ? null : double.tryParse(value.toString());
  static bool _bool(dynamic value) => value == true || value == 1;
}
