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
  final ProductShop? shop;
  final String? type;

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
    ProductShop? shop,
    String? type,
  }) => HomeProduct(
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

class ProductShop {
  final int id;
  final String name;
  final String? logoUrl;
  final String slug;

  const ProductShop({
    required this.id,
    required this.name,
    this.logoUrl,
    required this.slug,
  });
}
