import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../models/categories_model.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_remote_data_source.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryRemoteDataSource remoteDataSource;

  CategoryRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Category>>> getCategories({
    bool flat = false,
  }) async {
    try {
      final categories = await remoteDataSource.getCategories(flat: flat);
      return Right(categories);
    } on Failure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Category>> getCategoryDetails(String slug) async {
    try {
      final category = await remoteDataSource.getCategoryDetails(slug);
      return Right(category);
    } on Failure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
