import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/checkout_entities.dart';
import '../repositories/checkout_repository.dart';

class GetAreasByCityUseCase {
  final CheckoutRepository repository;

  GetAreasByCityUseCase(this.repository);

  Future<Either<Failure, List<AreaEntity>>> call(int cityId, {String? guestToken}) async {
    return await repository.getAreasByCity(cityId, guestToken: guestToken);
  }
}
