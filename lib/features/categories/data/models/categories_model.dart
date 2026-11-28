import 'package:roadik/features/categories/domain/entities/category.dart';

export 'package:roadik/features/categories/domain/entities/category.dart';

/// Converts the categories API representation into domain entities.
class CategoryModel {
  static Category fromJson(Map<String, dynamic> json) {
    final children = json['sub_categories'] ?? json['children'];
    return Category(
      id: _int(json['id']),
      name: (json['label'] ?? json['name'])?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      imageUrl: (json['image_url'] ?? json['image'])?.toString(),
      depth: _int(json['depth']),
      subCategories: children is List
          ? children
                .whereType<Map>()
                .map(
                  (item) => SubCategoryModel.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
          : const [],
    );
  }

  static Map<String, dynamic> toJson(Category category) => {
    'id': category.id,
    'name': category.name,
    'slug': category.slug,
    'image_url': category.imageUrl,
    'depth': category.depth,
    'sub_categories': category.subCategories
        .map(SubCategoryModel.toJson)
        .toList(),
  };

  static int _int(dynamic value) => int.tryParse(value?.toString() ?? '') ?? 0;
}

class SubCategoryModel {
  static SubCategory fromJson(Map<String, dynamic> json) => SubCategory(
    id: _int(json['id']),
    name: json['name']?.toString() ?? '',
    slug: json['slug']?.toString() ?? '',
    imageUrl: json['image_url']?.toString(),
    categoryId: _int(json['category_id']),
  );

  static Map<String, dynamic> toJson(SubCategory category) => {
    'id': category.id,
    'name': category.name,
    'slug': category.slug,
    'image_url': category.imageUrl,
    'category_id': category.categoryId,
  };

  static int _int(dynamic value) => int.tryParse(value?.toString() ?? '') ?? 0;
}
