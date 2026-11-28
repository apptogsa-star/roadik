import 'package:roadik/features/products/data/models/product_model.dart';
import 'package:roadik/features/products/data/models/products_response_model.dart';
import 'package:roadik/features/stores/domain/entities/shop_products.dart';

export 'package:roadik/features/stores/domain/entities/shop_products.dart';

class ShopProductsResponse extends ShopProducts {
  const ShopProductsResponse({
    required super.featuredProducts,
    required super.products,
    required super.categories,
    required super.subCategories,
  });

  factory ShopProductsResponse.fromJson(Map<String, dynamic> json) {
    if (json['meta'] is Map &&
        (json['meta'] as Map).containsKey('pagination')) {
      final meta = Map<String, dynamic>.from(json['meta'] as Map);
      final pagination = Map<String, dynamic>.from(meta['pagination'] as Map);
      final data = json['data'] is List ? json['data'] as List : const [];
      return ShopProductsResponse(
        featuredProducts: const [],
        products: ProductPagination(
          currentPage: _int(pagination['current_page'], 1),
          data: data
              .whereType<Map>()
              .map(
                (item) =>
                    ProductModel.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList(),
          lastPage: _int(pagination['last_page'], 1),
          perPage: _int(pagination['per_page'], 15),
          total: _int(pagination['total'], 0),
        ),
        categories: const [],
        subCategories: const [],
      );
    }

    final featured = json['featured_products'];
    final categories = json['categories'];
    return ShopProductsResponse(
      featuredProducts: featured is List
          ? featured
                .whereType<Map>()
                .map(
                  (item) =>
                      ProductModel.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : const <HomeProduct>[],
      products: ProductPaginationModel.fromJson(
        json['products'] is Map
            ? Map<String, dynamic>.from(json['products'] as Map)
            : const <String, dynamic>{},
      ),
      categories: categories is List
          ? categories
                .whereType<Map>()
                .map(
                  (item) => ShopCategoryModel.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
          : const <ShopCategory>[],
      subCategories: json['sub_categories'] is List
          ? json['sub_categories'] as List
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'featured_products': featuredProducts.map(ProductModel.toJson).toList(),
    'products': ProductPaginationModel.toJson(products),
    'categories': categories.map(ShopCategoryModel.toJson).toList(),
    'sub_categories': subCategories,
  };

  static int _int(dynamic value, int fallback) =>
      int.tryParse(value?.toString() ?? '') ?? fallback;
}

class ShopCategoryModel {
  static ShopCategory fromJson(Map<String, dynamic> json) => ShopCategory(
    id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
    name: json['name']?.toString() ?? '',
    slug: json['slug']?.toString() ?? '',
  );

  static Map<String, dynamic> toJson(ShopCategory category) => {
    'id': category.id,
    'name': category.name,
    'slug': category.slug,
  };
}
