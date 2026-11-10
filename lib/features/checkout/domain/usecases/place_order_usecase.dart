import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/checkout_entities.dart';
import '../repositories/checkout_repository.dart';

class PlaceOrderUseCase {
  final CheckoutRepository repository;

  PlaceOrderUseCase(this.repository);

  Future<Either<Failure, PlaceOrderEntity>> call(Map<String, dynamic> data, {String? guestToken, String? idempotencyKey}) async {
    return await repository.placeOrder(data, guestToken: guestToken, idempotencyKey: idempotencyKey);
  }
}
