class Category {
  final int id;
  final String name;
  final String slug;
  final String? imageUrl;
  final int depth;
  final List<SubCategory> subCategories;

  const Category({
    required this.id,
    required this.name,
    required this.slug,
    this.imageUrl,
    this.depth = 0,
    this.subCategories = const [],
  });

  String get image => imageUrl ?? '';
}

class SubCategory {
  final int id;
  final String name;
  final String slug;
  final String? imageUrl;
  final int categoryId;

  const SubCategory({
    required this.id,
    required this.name,
    required this.slug,
    this.imageUrl,
    required this.categoryId,
  });
}
