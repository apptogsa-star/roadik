import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import 'package:roadik/features/stores/data/models/store_model.dart';

import 'package:roadik/features/stores/data/models/shop_details_model.dart';
import 'package:roadik/features/stores/data/models/shop_products_model.dart';

abstract class StoresRepository {
  Future<Either<Failure, Stores>> getStores({
    int page = 1,
    String? category,
    String? lat,
    String? lng,
    String? sort,
    String? search,
  });
  Future<Either<Failure, ShopDetails>> getShopDetails(String slug);
  Future<Either<Failure, ShopProductsResponse>> getShopProducts(String slug, {int page, String? sort});
  Future<Either<Failure, bool>> toggleStoreFavorite(int storeId);
}

