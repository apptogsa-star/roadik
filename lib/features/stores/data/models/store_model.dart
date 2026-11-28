import 'package:roadik/features/stores/domain/entities/store.dart';
import 'package:roadik/features/stores/domain/entities/store_collection.dart';

export 'package:roadik/features/stores/domain/entities/store.dart';

class Stores extends StoreCollection {
  const Stores({
    required super.currentPage,
    required super.data,
    required super.lastPage,
    required super.perPage,
    required super.total,
    super.nextPageUrl,
    super.prevPageUrl,
  });

  factory Stores.fromJson(dynamic json) {
    if (json is List) {
      final stores = json
          .whereType<Map>()
          .map((item) => StoreModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
      return Stores(
        currentPage: 1,
        data: stores,
        lastPage: 1,
        perPage: stores.length,
        total: stores.length,
      );
    }

    final map = json is Map<String, dynamic>
        ? json
        : (json is Map ? Map<String, dynamic>.from(json) : <String, dynamic>{});
    final rawStores = map['data'];
    final stores = rawStores is List
        ? rawStores
              .whereType<Map>()
              .map(
                (item) => StoreModel.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList()
        : <Store>[];

    return Stores(
      currentPage: StoreModel._int(map['current_page'], 1),
      data: stores,
      lastPage: StoreModel._int(map['last_page'], 1),
      perPage: StoreModel._int(map['per_page'], 15),
      total: StoreModel._int(map['total'], 0),
      nextPageUrl: map['next_page_url']?.toString(),
      prevPageUrl: map['prev_page_url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'current_page': currentPage,
    'data': data.map(StoreModel.toJson).toList(),
    'last_page': lastPage,
    'per_page': perPage,
    'total': total,
    'next_page_url': nextPageUrl,
    'prev_page_url': prevPageUrl,
  };
}

class StoreModel {
  static Store fromJson(Map<String, dynamic> json) => Store(
    id: _int(json['id'], 0),
    name: json['name']?.toString() ?? '',
    slug: json['slug']?.toString() ?? '',
    logoUrl: (json['logo_url'] ?? json['logo'])?.toString(),
    description: json['description']?.toString() ?? '',
    bannerUrl: (json['banner_url'] ?? json['banner'])?.toString(),
    servicesCount: _int(json['services_count'], 0),
    productEvaluationsAvgRating: _nullableDouble(
      json['product_evaluations_avg_rating'],
    ),
    isFavorite: _bool(json['is_favorite']),
    isFollowing: _bool(json['is_following']),
    productsCount: _int(json['products_count'], 0),
    avgRating: _double(json['avg_rating']),
  );

  static Map<String, dynamic> toJson(Store store) => {
    'id': store.id,
    'name': store.name,
    'slug': store.slug,
    'logo_url': store.logoUrl,
    'description': store.description,
    'banner_url': store.bannerUrl,
    'services_count': store.servicesCount,
    'product_evaluations_avg_rating': store.productEvaluationsAvgRating,
    'is_favorite': store.isFavorite,
    'is_following': store.isFollowing,
    'products_count': store.productsCount,
    'avg_rating': store.avgRating,
  };

  static int _int(dynamic value, int fallback) =>
      int.tryParse(value?.toString() ?? '') ?? fallback;
  static double _double(dynamic value) =>
      double.tryParse(value?.toString() ?? '') ?? 0;
  static double? _nullableDouble(dynamic value) =>
      value == null ? null : double.tryParse(value.toString());
  static bool _bool(dynamic value) => value == true || value == 1;
}
