import 'package:dartz/dartz.dart';
import 'package:roadik/core/errors/failures.dart';
import 'package:roadik/features/products/domain/entities/home_product.dart';

abstract class FavoritesRepository {
  Future<Either<Failure, List<HomeProduct>>> getFavorites();
  Future<Either<Failure, bool>> toggleFavorite(int productId);
}
