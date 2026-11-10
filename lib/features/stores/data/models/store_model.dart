class Stores {
  final int currentPage;
  final List<Store> data;
  final int lastPage;
  final int perPage;
  final int total;
  final String? nextPageUrl;
  final String? prevPageUrl;

  Stores({
    required this.currentPage,
    required this.data,
    required this.lastPage,
    required this.perPage,
    required this.total,
    this.nextPageUrl,
    this.prevPageUrl,
  });

  factory Stores.fromJson(dynamic json) {
    if (json is List) {
      return Stores(
        currentPage: 1,
        data: json.map((x) => Store.fromJson(x)).toList(),
        lastPage: 1,
        perPage: json.length,
        total: json.length,
      );
    }

    final Map<String, dynamic> map = json is Map<String, dynamic> 
        ? json 
        : (json is Map ? Map<String, dynamic>.from(json) : {});

    return Stores(
      currentPage: map['current_page'] ?? 1,
      data: map['data'] != null
          ? List<Store>.from(map['data'].map((x) => Store.fromJson(x)))
          : [],
      lastPage: map['last_page'] ?? 1,
      perPage: map['per_page'] ?? 15,
      total: map['total'] ?? 0,
      nextPageUrl: map['next_page_url'],
      prevPageUrl: map['prev_page_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current_page': currentPage,
      'data': data.map((e) => e.toJson()).toList(),
      'last_page': lastPage,
      'per_page': perPage,
      'total': total,
      'next_page_url': nextPageUrl,
      'prev_page_url': prevPageUrl,
    };
  }
}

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

  Store({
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

  factory Store.fromJson(Map<String, dynamic> json) {
    return Store(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      logoUrl: json['logo_url'] ?? json['logo'],
      description: json['description'] ?? '',
      bannerUrl: json['banner_url'] ?? json['banner'],
      servicesCount: json['services_count'] ?? 0,
      productEvaluationsAvgRating: json['product_evaluations_avg_rating'] != null 
          ? double.tryParse(json['product_evaluations_avg_rating'].toString()) 
          : null,
      isFavorite: json['is_favorite'] == true || json['is_favorite'] == 1,
      isFollowing: json['is_following'] == true || json['is_following'] == 1,
      productsCount: json['products_count'] ?? 0,
      avgRating: double.tryParse(json['avg_rating']?.toString() ?? '0') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'logo_url': logoUrl,
      'description': description,
      'banner_url': bannerUrl,
      'services_count': servicesCount,
      'product_evaluations_avg_rating': productEvaluationsAvgRating,
      'is_favorite': isFavorite,
      'is_following': isFollowing,
      'products_count': productsCount,
      'avg_rating': avgRating,
    };
  }

  // Compatibility getters for old UI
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
  }) {
    return Store(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      logoUrl: logoUrl ?? this.logoUrl,
      description: description ?? this.description,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      servicesCount: servicesCount ?? this.servicesCount,
      productEvaluationsAvgRating: productEvaluationsAvgRating ?? this.productEvaluationsAvgRating,
      isFavorite: isFavorite ?? this.isFavorite,
      isFollowing: isFollowing ?? this.isFollowing,
      productsCount: productsCount ?? this.productsCount,
      avgRating: avgRating ?? this.avgRating,
    );
  }
}
