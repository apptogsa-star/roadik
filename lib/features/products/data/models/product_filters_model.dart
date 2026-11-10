import 'package:roadik/features/categories/data/models/categories_model.dart';

class ProductFiltersModel {
  final List<SortOption> sortOptions;
  final List<Category> categories;
  final List<Brand> brands;

  ProductFiltersModel({
    required this.sortOptions,
    required this.categories,
    required this.brands,
  });

  factory ProductFiltersModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic> ? json['data'] as Map<String, dynamic> : json;
    return ProductFiltersModel(
      sortOptions: (data['sort_options'] as List<dynamic>? ?? [])
          .map((item) => SortOption.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      categories: (data['categories'] as List<dynamic>? ?? [])
          .map((item) => Category.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      brands: (data['brands'] as List<dynamic>? ?? [])
          .map((item) => Brand.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
    );
  }
}

class SortOption {
  final String key;
  final String label;

  SortOption({required this.key, required this.label});

  factory SortOption.fromJson(Map<String, dynamic> json) {
    return SortOption(
      key: json['key']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
    );
  }
}

class Brand {
  final int id;
  final String slug;
  final String name;
  final String? logo;

  Brand({
    required this.id,
    required this.slug,
    required this.name,
    this.logo,
  });

  factory Brand.fromJson(Map<String, dynamic> json) {
    return Brand(
      id: json['id'] ?? 0,
      slug: json['slug']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      logo: json['logo']?.toString(),
    );
  }
}
