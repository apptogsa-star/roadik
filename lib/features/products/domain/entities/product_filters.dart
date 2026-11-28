import 'package:roadik/features/categories/domain/entities/category.dart';

class ProductFilters {
  final List<SortOption> sortOptions;
  final List<Category> categories;
  final List<Brand> brands;

  const ProductFilters({
    required this.sortOptions,
    required this.categories,
    required this.brands,
  });
}

class SortOption {
  final String key;
  final String label;

  const SortOption({required this.key, required this.label});
}

class Brand {
  final int id;
  final String slug;
  final String name;
  final String? logo;

  const Brand({
    required this.id,
    required this.slug,
    required this.name,
    this.logo,
  });
}
