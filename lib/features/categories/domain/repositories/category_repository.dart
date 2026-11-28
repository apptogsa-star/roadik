import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/category.dart';

abstract class CategoryRepository {
  Future<Either<Failure, List<Category>>> getCategories({bool flat = false});
  Future<Either<Failure, Category>> getCategoryDetails(String slug);
}
