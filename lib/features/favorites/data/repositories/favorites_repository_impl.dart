import 'package:dartz/dartz.dart';
import 'package:roadik/features/products/data/models/product_model.dart';
import '../../../../core/errors/failures.dart';
import '../datasources/favorites_remote_data_source.dart';

abstract class FavoritesRepository {
  Future<Either<Failure, List<HomeProduct>>> getFavorites();
  Future<Either<Failure, bool>> toggleFavorite(int productId);
}

class FavoritesRepositoryImpl implements FavoritesRepository {
  final FavoritesRemoteDataSource remoteDataSource;

  FavoritesRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<HomeProduct>>> getFavorites() async {
    try {
      final favorites = await remoteDataSource.getFavorites();
      return Right(favorites);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> toggleFavorite(int productId) async {
    try {
      final newStatus = await remoteDataSource.toggleFavorite(productId);
      return Right(newStatus);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
