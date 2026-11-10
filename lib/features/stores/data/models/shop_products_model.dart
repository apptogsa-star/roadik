import 'package:roadik/features/products/data/models/product_model.dart';

class ShopProductsResponse {
  final List<HomeProduct> featuredProducts;
  final ProductPagination products;
  final List<ShopCategory> categories;
  final List<dynamic> subCategories;

  ShopProductsResponse({
    required this.featuredProducts,
    required this.products,
    required this.categories,
    required this.subCategories,
  });

  factory ShopProductsResponse.fromJson(Map<String, dynamic> json) {
    // Handle the brand products structure: { status, data: [], meta: { pagination: {} } }
    if (json.containsKey('meta') && 
        json['meta'] is Map && 
        (json['meta'] as Map).containsKey('pagination')) {
      final meta = json['meta'] as Map<String, dynamic>;
      final pagination = meta['pagination'] as Map<String, dynamic>;
      final data = json['data'] is List ? json['data'] as List : [];

      return ShopProductsResponse(
        featuredProducts: [], // Not present in this structure
        products: ProductPagination(
          currentPage: pagination['current_page'] ?? 1,
          data: List<HomeProduct>.from(data.map((x) => HomeProduct.fromJson(x))),
          lastPage: pagination['last_page'] ?? 1,
          perPage: pagination['per_page'] ?? 15,
          total: pagination['total'] ?? 0,
          nextPageUrl: null,
          prevPageUrl: null,
        ),
        categories: [], // Not present in this structure
        subCategories: [],
      );
    }

    // Default structure: { featured_products, products, categories... }
    return ShopProductsResponse(
      featuredProducts: json['featured_products'] != null 
          ? List<HomeProduct>.from(json['featured_products'].map((x) => HomeProduct.fromJson(x))) 
          : [],
      products: ProductPagination.fromJson(json['products'] ?? {}),
      categories: json['categories'] != null 
          ? List<ShopCategory>.from(json['categories'].map((x) => ShopCategory.fromJson(x))) 
          : [],
      subCategories: json['sub_categories'] ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'featured_products': featuredProducts.map((e) => e.toJson()).toList(),
      'products': products.toJson(),
      'categories': categories.map((e) => e.toJson()).toList(),
      'sub_categories': subCategories,
    };
  }
}

class ProductPagination {
  final int currentPage;
  final List<HomeProduct> data;
  final int lastPage;
  final int perPage;
  final int total;
  final String? nextPageUrl;
  final String? prevPageUrl;

  ProductPagination({
    required this.currentPage,
    required this.data,
    required this.lastPage,
    required this.perPage,
    required this.total,
    this.nextPageUrl,
    this.prevPageUrl,
  });

  factory ProductPagination.fromJson(Map<String, dynamic> json) {
    return ProductPagination(
      currentPage: json['current_page'] ?? 1,
      data: json['data'] != null 
          ? List<HomeProduct>.from(json['data'].map((x) => HomeProduct.fromJson(x))) 
          : [],
      lastPage: json['last_page'] ?? 1,
      perPage: json['per_page'] ?? 15,
      total: json['total'] ?? 0,
      nextPageUrl: json['next_page_url'],
      prevPageUrl: json['prev_page_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current_page': currentPage,
      'data': data.map((e) => e.toJson()).toList(),
      'last_page': lastPage,
      'per_page': perPage,
      'total': total,
      'next_page_url': nextPageUrl,
      'prev_page_url': prevPageUrl,
    };
  }
}

class ShopCategory {
  final int id;
  final String name;
  final String slug;

  ShopCategory({
    required this.id,
    required this.name,
    required this.slug,
  });

  factory ShopCategory.fromJson(Map<String, dynamic> json) {
    return ShopCategory(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
    };
  }
}

