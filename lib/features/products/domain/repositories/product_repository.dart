import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/product_details.dart';
import '../entities/product_listing.dart';
import '../entities/product_filters.dart';

abstract class ProductRepository {
  Future<Either<Failure, ProductDetails>> getProductDetails(String productId);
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
  });
  Future<Either<Failure, ProductFilters>> getProductFilters({String? category});
  Future<Either<Failure, bool>> toggleProductFavorite(int productId);
}
