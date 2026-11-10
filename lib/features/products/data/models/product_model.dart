class HomeProduct {
  final int id;
  final int shopId;
  final int? defaultVariantId;
  final int? categoryId;
  final int? subCategoryId;
  final String? categoryName;
  final String name;
  final String slug;
  final String? cover;
  final String description;
  final double price;
  final double? oldPrice;
  final double discountPercentage;
  final int views;
  final bool isActive;
  final String status;
  final bool isAvailable;
  final bool isLatest;
  final String availabilityMessage;
  final bool isFavorite;
  final bool isInCart;
  final double avgRating;
  final dynamic shop;
  final String? type; // 'simple', 'variable', 'measurable'

  const HomeProduct({
    required this.id,
    required this.shopId,
    this.defaultVariantId,
    this.categoryId,
    this.subCategoryId,
    this.categoryName,
    required this.name,
    required this.slug,
    this.cover,
    required this.description,
    required this.price,
    this.oldPrice,
    required this.discountPercentage,
    required this.views,
    required this.isActive,
    required this.status,
    required this.isAvailable,
    required this.isLatest,
    required this.availabilityMessage,
    required this.isFavorite,
    required this.isInCart,
    required this.avgRating,
    this.shop,
    this.type,
  });

  factory HomeProduct.fromJson(Map<String, dynamic> json) {
    final pricing = json['pricing'] is Map<String, dynamic>
        ? json['pricing'] as Map<String, dynamic>
        : <String, dynamic>{};
    final brand = json['brand'] is Map<String, dynamic> ? json['brand'] as Map<String, dynamic> : null;
    return HomeProduct(
      id: json['id'] ?? 0,
      shopId: json['shop_id'] ?? brand?['id'] ?? 0,
      defaultVariantId: json['default_variant_id'],
      categoryId: json['category_id'],
      subCategoryId: json['sub_category_id'],
      categoryName: json['category_name'],
      name: json['name'] ?? json['title'] ?? '',
      slug: json['slug'] ?? '',
      cover: json['cover'] ?? json['image'],
      description: json['description'] ?? '',
      price: double.tryParse(json['price']?.toString() ?? pricing['price']?.toString() ?? '0') ?? 0,
      oldPrice: json['old_price'] != null
          ? double.tryParse(json['old_price'].toString())
          : (pricing['original_price'] != null ? double.tryParse(pricing['original_price'].toString()) : null),
      discountPercentage: double.tryParse(json['discount_percentage']?.toString() ?? '0') ?? 0,
      views: json['views'] ?? 0,
      isActive: json['is_active'] == true || json['is_active'] == 1,
      status: json['status'] ?? 'active',
      isAvailable: json['is_available'] == true || json['is_available'] == 1 || json['in_stock'] == true,
      isLatest: json['is_latest'] == true || json['is_latest'] == 1,
      availabilityMessage: json['availability_message'] ?? '',
      isFavorite: json['is_favorite'] == true || json['is_favorite'] == 1,
      isInCart: json['is_in_cart'] == true || json['is_in_cart'] == 1,
      avgRating: double.tryParse(json['avg_rating']?.toString() ?? '0') ?? 0,
      shop: json['shop'] is Map
          ? ProductShop.fromJson(Map<String, dynamic>.from(json['shop'] as Map))
          : (brand != null ? ProductShop.fromJson(brand) : null),
      type: json['type']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shop_id': shopId,
      'default_variant_id': defaultVariantId,
      'category_id': categoryId,
      'sub_category_id': subCategoryId,
      'category_name': categoryName,
      'name': name,
      'slug': slug,
      'cover': cover,
      'description': description,
      'price': price,
      'old_price': oldPrice,
      'discount_percentage': discountPercentage,
      'views': views,
      'is_active': isActive,
      'status': status,
      'is_available': isAvailable,
      'is_latest': isLatest,
      'availability_message': availabilityMessage,
      'is_favorite': isFavorite,
      'is_in_cart': isInCart,
      'avg_rating': avgRating,
      'shop': shop?.toJson(),
      'type': type,
    };
  }

  // Compatibility getters for old UI
  String get title => name;
  String get image => cover ?? '';
  int get storeId => shopId;
  bool get hasDiscount => discountPercentage > 0;

  HomeProduct copyWith({
    int? id,
    int? shopId,
    int? defaultVariantId,
    int? categoryId,
    int? subCategoryId,
    String? categoryName,
    String? name,
    String? slug,
    String? cover,
    String? description,
    double? price,
    double? oldPrice,
    double? discountPercentage,
    int? views,
    bool? isActive,
    String? status,
    bool? isAvailable,
    bool? isLatest,
    String? availabilityMessage,
    bool? isFavorite,
    bool? isInCart,
    double? avgRating,
    dynamic shop,
    String? type,
  }) {
    return HomeProduct(
      id: id ?? this.id,
      shopId: shopId ?? this.shopId,
      defaultVariantId: defaultVariantId ?? this.defaultVariantId,
      categoryId: categoryId ?? this.categoryId,
      subCategoryId: subCategoryId ?? this.subCategoryId,
      categoryName: categoryName ?? this.categoryName,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      cover: cover ?? this.cover,
      description: description ?? this.description,
      price: price ?? this.price,
      oldPrice: oldPrice ?? this.oldPrice,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      views: views ?? this.views,
      isActive: isActive ?? this.isActive,
      status: status ?? this.status,
      isAvailable: isAvailable ?? this.isAvailable,
      isLatest: isLatest ?? this.isLatest,
      availabilityMessage: availabilityMessage ?? this.availabilityMessage,
      isFavorite: isFavorite ?? this.isFavorite,
      isInCart: isInCart ?? this.isInCart,
      avgRating: avgRating ?? this.avgRating,
      shop: shop ?? this.shop,
      type: type ?? this.type,
    );
  }
}

class ProductShop {
  final int id;
  final String name;
  final String? logoUrl;
  final String slug;

  ProductShop({
    required this.id,
    required this.name,
    this.logoUrl,
    required this.slug,
  });

  factory ProductShop.fromJson(Map<String, dynamic> json) {
    return ProductShop(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? '',
      logoUrl: json['logo_url']?.toString() ?? json['logo']?.toString(),
      slug: json['slug']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'logo_url': logoUrl,
      'slug': slug,
    };
  }
}
