import 'package:roadik/features/products/domain/entities/product_listing.dart';
import 'package:roadik/features/products/data/models/product_model.dart';

export 'package:roadik/features/products/domain/entities/product_listing.dart';

class ProductsResponse extends ProductListingResponse {
  const ProductsResponse({
    required super.status,
    required super.message,
    required super.pagination,
    super.filters,
  });

  factory ProductsResponse.fromJson(Map<String, dynamic> json) {
    final payload = json['data'];
    final meta = json['meta'] is Map ? json['meta'] as Map : null;
    final pagination = meta != null && meta['pagination'] is Map
        ? meta['pagination'] as Map
        : null;
    final normalizedPayload = payload is List
        ? <String, dynamic>{
            'current_page': pagination?['current_page'] ?? 1,
            'data': payload,
            'last_page': pagination?['last_page'] ?? 1,
            'per_page': pagination?['per_page'] ?? payload.length,
            'total': pagination?['total'] ?? payload.length,
            'next_page_url': pagination?['next_page_url'],
            'prev_page_url': pagination?['prev_page_url'],
          }
        : (payload is Map<String, dynamic> ? payload : <String, dynamic>{});

    return ProductsResponse(
      status: json['status'] == true,
      message: json['message']?.toString() ?? '',
      pagination: ProductPaginationModel.fromJson(normalizedPayload),
      filters: _filters(json, meta),
    );
  }

  static ProductFilterMeta? _filters(Map<String, dynamic> json, Map? meta) {
    final raw = json['filters'] ?? meta?['filters'];
    if (raw is! Map) return null;
    return ProductFilterMeta(
      search: raw['search']?.toString(),
      sort: raw['sort']?.toString(),
      locale: raw['locale']?.toString(),
    );
  }
}

class ProductPaginationModel {
  static ProductPagination fromJson(Map<String, dynamic> json) {
    final raw = json['data'];
    final List<HomeProduct> items = raw is List
        ? raw
              .map<HomeProduct>(
                (item) => ProductModel.fromJson(
                  item is Map
                      ? Map<String, dynamic>.from(item)
                      : <String, dynamic>{},
                ),
              )
              .toList()
        : <HomeProduct>[];
    return ProductPagination(
      currentPage: _int(json['current_page'], 1),
      data: items,
      lastPage: _int(json['last_page'], 1),
      perPage: _int(json['per_page'], items.length),
      total: _int(json['total'], items.length),
      nextPageUrl: json['next_page_url']?.toString(),
      prevPageUrl: json['prev_page_url']?.toString(),
    );
  }

  static Map<String, dynamic> toJson(ProductPagination page) => {
    'current_page': page.currentPage,
    'data': page.data.map(ProductModel.toJson).toList(),
    'last_page': page.lastPage,
    'per_page': page.perPage,
    'total': page.total,
    'next_page_url': page.nextPageUrl,
    'prev_page_url': page.prevPageUrl,
  };

  static int _int(dynamic value, int fallback) =>
      int.tryParse(value?.toString() ?? '') ?? fallback;
}
