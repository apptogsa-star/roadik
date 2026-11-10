import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/checkout_entities.dart';
import '../repositories/checkout_repository.dart';

class GetShippingQuoteUseCase {
  final CheckoutRepository repository;

  GetShippingQuoteUseCase(this.repository);

  Future<Either<Failure, ShippingQuoteEntity>> call(Map<String, dynamic> data, {String? guestToken}) async {
    return await repository.getShippingQuote(data, guestToken: guestToken);
  }
}
