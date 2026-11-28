import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_data_source.dart';
import '../models/product_details_model.dart';
import '../models/products_response_model.dart';
import '../models/product_filters_model.dart';
import '../../domain/entities/product_filters.dart';
import '../../domain/entities/product_listing.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;

  ProductRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, ProductDetails>> getProductDetails(
    String productId,
  ) async {
    try {
      final response = await remoteDataSource.getProductDetails(productId);
      return Right(response);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ProductListingResponse>> getProducts({
    int page = 1,
    String? category,
    String? search,
    String? brand,
    int? isLatest,
    String? minPrice,
    String? maxPrice,
    String? isDiscounted,
    String? sort,
  }) async {
    try {
      final response = await remoteDataSource.getProducts(
        page: page,
        category: category,
        search: search,
        brand: brand,
        isLatest: isLatest,
        minPrice: minPrice,
        maxPrice: maxPrice,
        isDiscounted: isDiscounted,
        sort: sort,
      );
      return Right(response);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ProductFilters>> getProductFilters({
    String? category,
  }) async {
    try {
      final filters = await remoteDataSource.getProductFilters(
        category: category,
      );
      return Right(filters);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> toggleProductFavorite(int productId) async {
    try {
      final response = await remoteDataSource.toggleProductFavorite(productId);
      return Right(response);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
