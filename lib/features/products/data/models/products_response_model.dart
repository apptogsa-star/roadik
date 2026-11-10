import 'product_model.dart';

class ProductsResponse {
  final bool status;
  final String message;
  final ProductPagination pagination;
  final ProductFilterMeta? filters;

  ProductsResponse({
    required this.status,
    required this.message,
    required this.pagination,
    this.filters,
  });

  factory ProductsResponse.fromJson(Map<String, dynamic> json) {
    final payload = json['data'];
    final meta = json['meta'] is Map ? json['meta'] as Map : null;
    final pagination = meta != null && meta['pagination'] is Map ? meta['pagination'] as Map : null;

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
      pagination: ProductPagination.fromJson(normalizedPayload),
      filters: (json['filters'] != null)
          ? ProductFilterMeta.fromJson(Map<String, dynamic>.from(json['filters'] as Map))
          : (meta != null && meta['filters'] is Map
              ? ProductFilterMeta.fromJson(Map<String, dynamic>.from(meta['filters'] as Map))
              : null),
    );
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
    final items = (json['data'] as List<dynamic>? ?? const [])
        .map((item) => HomeProduct.fromJson(item is Map ? Map<String, dynamic>.from(item) : <String, dynamic>{}))
        .toList();

    return ProductPagination(
      currentPage: json['current_page'] ?? 1,
      data: items,
      lastPage: json['last_page'] ?? 1,
      perPage: json['per_page'] ?? items.length,
      total: json['total'] ?? items.length,
      nextPageUrl: json['next_page_url']?.toString(),
      prevPageUrl: json['prev_page_url']?.toString(),
    );
  }
}

class ProductFilterMeta {
  final String? search;
  final String? sort;
  final String? locale;

  ProductFilterMeta({
    this.search,
    this.sort,
    this.locale,
  });

  factory ProductFilterMeta.fromJson(Map<String, dynamic> json) {
    return ProductFilterMeta(
      search: json['search']?.toString(),
      sort: json['sort']?.toString(),
      locale: json['locale']?.toString(),
    );
  }
}

class AvailableColor {
  final String name;
  final String code;
  final int usageCount;

  AvailableColor({
    required this.name,
    required this.code,
    required this.usageCount,
  });

  factory AvailableColor.fromJson(Map<String, dynamic> json) {
    return AvailableColor(
      name: json['name']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      usageCount: json['usage_count'] ?? 0,
    );
  }
}

class DiscountOption {
  final String label;
  final dynamic value;

  DiscountOption({
    required this.label,
    this.value,
  });

  factory DiscountOption.fromJson(Map<String, dynamic> json) {
    return DiscountOption(
      label: json['label']?.toString() ?? '',
      value: json['value'],
    );
  }
}

class PriceRange {
  final double min;
  final double max;

  PriceRange({
    required this.min,
    required this.max,
  });

  factory PriceRange.fromJson(Map<String, dynamic> json) {
    return PriceRange(
      min: double.tryParse(json['min']?.toString() ?? '0') ?? 0,
      max: double.tryParse(json['max']?.toString() ?? '0') ?? 0,
    );
  }
}

class AppliedFilters {
  final String? minPrice;
  final String? maxPrice;
  final String? isDiscounted;

  AppliedFilters({
    this.minPrice,
    this.maxPrice,
    this.isDiscounted,
  });

  factory AppliedFilters.fromJson(Map<String, dynamic> json) {
    return AppliedFilters(
      minPrice: json['min_price']?.toString(),
      maxPrice: json['max_price']?.toString(),
      isDiscounted: json['is_discounted']?.toString(),
    );
  }
}
