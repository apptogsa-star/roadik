import 'package:roadik/features/products/data/models/product_model.dart';

import '../../../../core/network/api_client.dart';

abstract class FavoritesRemoteDataSource {
  Future<List<HomeProduct>> getFavorites();
  Future<bool> toggleFavorite(int productId);
}

class FavoritesRemoteDataSourceImpl implements FavoritesRemoteDataSource {
  final ApiClient apiClient;

  FavoritesRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<HomeProduct>> getFavorites() async {
    return const [];
  }

  @override
  Future<bool> toggleFavorite(int productId) async {
    return false;
  }
}
