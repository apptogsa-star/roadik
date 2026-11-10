import 'package:dartz/dartz.dart';
import 'package:roadik/features/home/data/models/banners_model.dart';
import 'package:roadik/features/home/data/models/home_response_model.dart';
import '../../../../core/errors/failures.dart';
import '../datasources/home_remote_data_source.dart';
import 'package:roadik/features/categories/data/models/categories_model.dart';

abstract class HomeRepository {
  Future<Either<Failure, HomeResponse>> getHomeData({
    int page = 1,
    String? category,
    String? lat,
    String? lng,
    String? sort,
    String? search,
  });

  Future<Either<Failure, List<Category>>> getCategories();
  Future<Either<Failure, BannerResponseModel>> getBanners();

  Future<Either<Failure, bool>> toggleProductFavorite(int productId);
}

class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDataSource remoteDataSource;

  HomeRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, HomeResponse>> getHomeData({
    int page = 1,
    String? category,
    String? lat,
    String? lng,
    String? sort,
    String? search,
  }) async {
    try {
      final homeData = await remoteDataSource.getHomeData(
        page: page,
        category: category,
        lat: lat,
        lng: lng,
        sort: sort,
        search: search,
      );
      return Right(homeData);
    } on Failure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Category>>> getCategories() async {
    try {
      final categories = await remoteDataSource.getCategories();
      return Right(categories);
    } on Failure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> toggleProductFavorite(int productId) async {
    try {
      final success = await remoteDataSource.toggleFavorite(productId);
      return Right(success);
    } on Failure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, BannerResponseModel>> getBanners() async {
    try {
      final banners = await remoteDataSource.getBanners();
      return Right(banners);
    } on Failure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
