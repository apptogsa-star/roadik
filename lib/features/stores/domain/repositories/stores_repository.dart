import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/shop_details.dart';
import '../entities/shop_products.dart';
import '../entities/store_collection.dart';

abstract class StoresRepository {
  Future<Either<Failure, StoreCollection>> getStores({
    int page = 1,
    String? category,
    String? lat,
    String? lng,
    String? sort,
    String? search,
  });
  Future<Either<Failure, ShopDetails>> getShopDetails(String slug);
  Future<Either<Failure, ShopProducts>> getShopProducts(
    String slug, {
    int page,
    String? sort,
  });
  Future<Either<Failure, bool>> toggleStoreFavorite(int storeId);
}
