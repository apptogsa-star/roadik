import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../data/models/product_details_model.dart';
import '../../data/models/products_response_model.dart';
import '../../data/models/product_filters_model.dart';

abstract class ProductRepository {
  Future<Either<Failure, ProductDetails>> getProductDetails(String productId);
  Future<Either<Failure, ProductsResponse>> getProducts({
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
  Future<Either<Failure, ProductFiltersModel>> getProductFilters({String? category});
  Future<Either<Failure, bool>> toggleProductFavorite(int productId);
}
