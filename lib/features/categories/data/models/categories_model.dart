class Category {
  final int id;
  final String name;
  final String slug;
  final String? imageUrl;
  final int depth;
  final List<SubCategory> subCategories;

  Category({
    required this.id,
    required this.name,
    required this.slug,
    this.imageUrl,
    this.depth = 0,
    required this.subCategories,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    final subData = json['sub_categories'] ?? json['children'];
    return Category(
      id: json['id'] ?? 0,
      name: json['label']?.toString() ?? json['name']?.toString() ?? '',
      slug: json['slug'] ?? '',
      imageUrl: json['image_url'] ?? json['image'],
      depth: json['depth'] ?? 0,
      subCategories: subData != null
          ? List<SubCategory>.from(
              (subData as List).map((x) => SubCategory.fromJson(x)))
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'image_url': imageUrl,
      'depth': depth,
      'sub_categories': subCategories.map((x) => x.toJson()).toList(),
    };
  }

  String get image => imageUrl ?? '';
}

class SubCategory {
  final int id;
  final String name;
  final String slug;
  final String? imageUrl;
  final int categoryId;

  SubCategory({
    required this.id,
    required this.name,
    required this.slug,
    this.imageUrl,
    required this.categoryId,
  });

  factory SubCategory.fromJson(Map<String, dynamic> json) {
    return SubCategory(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      imageUrl: json['image_url'],
      categoryId: json['category_id'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'image_url': imageUrl,
      'category_id': categoryId,
    };
  }
}
