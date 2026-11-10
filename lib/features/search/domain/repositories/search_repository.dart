import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import 'package:roadik/features/stores/data/models/store_model.dart';

abstract class SearchRepository {
  Future<Either<Failure, List<Store>>> searchStores(String query);
}

