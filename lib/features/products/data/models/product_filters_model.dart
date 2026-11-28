import 'package:roadik/features/categories/data/models/categories_model.dart';
import 'package:roadik/features/products/domain/entities/product_filters.dart';

export 'package:roadik/features/products/domain/entities/product_filters.dart';

class ProductFiltersModel extends ProductFilters {
  ProductFiltersModel({
    required super.sortOptions,
    required super.categories,
    required super.brands,
  });

  factory ProductFiltersModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    return ProductFiltersModel(
      sortOptions: (data['sort_options'] as List<dynamic>? ?? [])
          .map(
            (item) =>
                _sortOptionFromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
      categories: (data['categories'] as List<dynamic>? ?? [])
          .map(
            (item) =>
                CategoryModel.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
      brands: (data['brands'] as List<dynamic>? ?? [])
          .map((item) => _brandFromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
    );
  }
}

SortOption _sortOptionFromJson(Map<String, dynamic> json) => SortOption(
  key: json['key']?.toString() ?? '',
  label: json['label']?.toString() ?? '',
);

Brand _brandFromJson(Map<String, dynamic> json) {
  return Brand(
    id: json['id'] ?? 0,
    slug: json['slug']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    logo: json['logo']?.toString(),
  );
}
