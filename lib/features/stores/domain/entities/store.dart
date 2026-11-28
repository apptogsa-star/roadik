class Store {
  final int id;
  final String name;
  final String slug;
  final String? logoUrl;
  final String description;
  final String? bannerUrl;
  final int servicesCount;
  final double? productEvaluationsAvgRating;
  final bool isFavorite;
  final bool isFollowing;
  final int productsCount;
  final double avgRating;

  const Store({
    required this.id,
    required this.name,
    required this.slug,
    this.logoUrl,
    required this.description,
    this.bannerUrl,
    required this.servicesCount,
    this.productEvaluationsAvgRating,
    required this.isFavorite,
    required this.isFollowing,
    required this.productsCount,
    required this.avgRating,
  });

  String get title => name;
  String get image => logoUrl ?? bannerUrl ?? '';

  Store copyWith({
    int? id,
    String? name,
    String? slug,
    String? logoUrl,
    String? description,
    String? bannerUrl,
    int? servicesCount,
    double? productEvaluationsAvgRating,
    bool? isFavorite,
    bool? isFollowing,
    int? productsCount,
    double? avgRating,
  }) => Store(
    id: id ?? this.id,
    name: name ?? this.name,
    slug: slug ?? this.slug,
    logoUrl: logoUrl ?? this.logoUrl,
    description: description ?? this.description,
    bannerUrl: bannerUrl ?? this.bannerUrl,
    servicesCount: servicesCount ?? this.servicesCount,
    productEvaluationsAvgRating:
        productEvaluationsAvgRating ?? this.productEvaluationsAvgRating,
    isFavorite: isFavorite ?? this.isFavorite,
    isFollowing: isFollowing ?? this.isFollowing,
    productsCount: productsCount ?? this.productsCount,
    avgRating: avgRating ?? this.avgRating,
  );
}
