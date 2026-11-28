import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/stores_repository.dart';
import '../datasources/stores_remote_data_source.dart';
import 'package:roadik/features/stores/data/models/shop_details_model.dart';
import 'package:roadik/features/stores/data/models/shop_products_model.dart';
import 'package:roadik/features/stores/domain/entities/store_collection.dart';
import 'package:roadik/features/stores/domain/entities/shop_products.dart';

class StoresRepositoryImpl implements StoresRepository {
  final StoresRemoteDataSource remoteDataSource;

  StoresRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, StoreCollection>> getStores({
    int page = 1,
    String? category,
    String? lat,
    String? lng,
    String? sort,
    String? search,
  }) async {
    try {
      final shops = await remoteDataSource.getStores(
        page: page,
        category: category,
        lat: lat,
        lng: lng,
        sort: sort,
        search: search,
      );
      return Right(shops);
    } on ServerFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ShopDetails>> getShopDetails(String slug) async {
    try {
      final details = await remoteDataSource.getShopDetails(slug);
      return Right(details);
    } on ServerFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ShopProducts>> getShopProducts(
    String slug, {
    int page = 1,
    String? sort,
  }) async {
    try {
      final products = await remoteDataSource.getShopProducts(
        slug,
        page: page,
        sort: sort,
      );
      return Right(products);
    } on ServerFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> toggleStoreFavorite(int storeId) async {
    try {
      final result = await remoteDataSource.toggleStoreFavorite(storeId);
      return Right(result);
    } on ServerFailure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
