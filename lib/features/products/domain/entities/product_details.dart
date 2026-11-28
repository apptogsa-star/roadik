import 'product_details_support.dart';
import 'product_details_variant_parser.dart';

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
    final pricing = json['pricing'] is Map<String, dynamic>
        ? json['pricing'] as Map<String, dynamic>
        : <String, dynamic>{};
    final imagesList =
        (json['images'] as List<dynamic>? ??
        json['gallery'] as List<dynamic>? ??
        const []);
    final images = imagesList.map((item) {
      if (item is String) {
        return ProductGeneralImage(id: 0, url: item, sortOrder: 0);
      }
      return ProductGeneralImage.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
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
                  defaultVariantPrice ??
                  '0',
            ) ??
            0;
      }(),
      views: json['views'] ?? 0,
      isAvailable:
          json['is_available'] == true ||
          json['is_available'] == 1 ||
          json['in_stock'] == true ||
          (json['default_variant'] != null &&
              json['default_variant']['in_stock'] == true),
      availabilityMessage: json['availability_message']?.toString() ?? '',
      avgRating: double.tryParse(json['avg_rating']?.toString() ?? '0') ?? 0,
      isFavorite: json['is_favorite'] == true || json['is_favorite'] == 1,
      isInCart: json['is_in_cart'] == true || json['is_in_cart'] == 1,
      shop: json['brand'] != null
          ? ProductShop.fromJson(
              Map<String, dynamic>.from(json['brand'] as Map),
            )
          : (json['shop'] != null
                ? ProductShop.fromJson(
                    Map<String, dynamic>.from(json['shop'] as Map),
                  )
                : null),
      category: json['category'] != null
          ? ProductCategory.fromJson(
              Map<String, dynamic>.from(json['category'] as Map),
            )
          : (json['categories'] is List &&
                    (json['categories'] as List).isNotEmpty
                ? ProductCategory.fromJson(
                    Map<String, dynamic>.from(
                      (json['categories'] as List).first as Map,
                    ),
                  )
                : null),
      generalImages: images,
      meatTypes: parseProductVariants(json), // Legacy compatibility
      evaluations:
          (json['reviews'] as List<dynamic>? ??
                  json['product_evaluations'] as List<dynamic>? ??
                  const [])
              .map(
                (item) => ProductReview.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
              )
              .toList(),
      defaultVariantId: json['default_variant_id'],
      type: json['type']?.toString() ?? 'simple',
      measurableMode: json['measurable_mode']?.toString(),
      measurableQuantity: json['measurable_quantity'] != null
          ? MeasurableQuantity.fromJson(
              Map<String, dynamic>.from(json['measurable_quantity'] as Map),
            )
          : null,
      variantAttributes:
          json['variant_picker'] != null &&
              json['variant_picker']['attributes'] != null
          ? (json['variant_picker']['attributes'] as List<dynamic>)
                .map(
                  (e) => VariantAttribute.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList()
          : const [],
      productVariants: (json['variants'] as List<dynamic>? ?? [])
          .map(
            (e) => ProductVariant.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList(),
    );
  }

  List<MeatType> get colors => meatTypes;
}
