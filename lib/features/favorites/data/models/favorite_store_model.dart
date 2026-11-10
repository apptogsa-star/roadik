class FavoritesResponse {
  final List<FavoriteStore> favorites;

  FavoritesResponse({required this.favorites});

  factory FavoritesResponse.fromJson(Map<String, dynamic> json) {
    return FavoritesResponse(
      favorites: (json['favorites'] as List)
          .map((e) => FavoriteStore.fromJson(e))
          .toList(),
    );
  }
}

class FavoriteStore {
  final int id;
  final int userId;
  final int storeId;
  final bool isFavorite = true;
  final String storeName;
  final String storeImage;
  final DateTime createdAt;

  FavoriteStore({
    required this.id,
    required this.userId,
    required this.storeId,
    required this.storeName,
    required this.storeImage,
    required this.createdAt,
  });

  factory FavoriteStore.fromJson(Map<String, dynamic> json) {
    return FavoriteStore(
      id: json['id'],
      userId: json['user_id'],
      storeId: json['store_id'],
      storeName: json['store_name'],
      storeImage: json['store_image'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  FavoriteStore copyWith({
    int? id,
    int? userId,
    int? storeId,
    String? storeName,
    String? storeImage,
    DateTime? createdAt,
  }) {
    return FavoriteStore(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      storeId: storeId ?? this.storeId,
      storeName: storeName ?? this.storeName,
      storeImage: storeImage ?? this.storeImage,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
