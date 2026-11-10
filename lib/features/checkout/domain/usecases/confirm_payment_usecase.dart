import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/checkout_entities.dart';
import '../repositories/checkout_repository.dart';

class ConfirmPaymentUseCase {
  final CheckoutRepository repository;

  ConfirmPaymentUseCase(this.repository);

  Future<Either<Failure, PlaceOrderEntity>> call(String orderNumber, {String? guestToken}) async {
    return await repository.confirmPayment(orderNumber, guestToken: guestToken);
  }
}
