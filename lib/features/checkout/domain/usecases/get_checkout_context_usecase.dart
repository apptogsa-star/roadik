import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/checkout_entities.dart';
import '../repositories/checkout_repository.dart';

class GetCheckoutContextUseCase {
  final CheckoutRepository repository;

  GetCheckoutContextUseCase(this.repository);

  Future<Either<Failure, CheckoutContextEntity>> call({String? guestToken}) async {
    return await repository.getCheckoutContext(guestToken: guestToken);
  }
}
