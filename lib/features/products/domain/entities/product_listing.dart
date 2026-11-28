import 'home_product.dart';

class ProductPagination {
  final int currentPage;
  final List<HomeProduct> data;
  final int lastPage;
  final int perPage;
  final int total;
  final String? nextPageUrl;
  final String? prevPageUrl;

  const ProductPagination({
    required this.currentPage,
    required this.data,
    required this.lastPage,
    required this.perPage,
    required this.total,
    this.nextPageUrl,
    this.prevPageUrl,
  });
}

class ProductFilterMeta {
  final String? search;
  final String? sort;
  final String? locale;

  const ProductFilterMeta({this.search, this.sort, this.locale});
}

class ProductListingResponse {
  final bool status;
  final String message;
  final ProductPagination pagination;
  final ProductFilterMeta? filters;

  const ProductListingResponse({
    required this.status,
    required this.message,
    required this.pagination,
    this.filters,
  });
}
