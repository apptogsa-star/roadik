import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/checkout_entities.dart';

abstract class CheckoutRepository {
  Future<Either<Failure, CheckoutContextEntity>> getCheckoutContext({String? guestToken});
  
  Future<Either<Failure, List<AreaEntity>>> getAreasByCity(int cityId, {String? guestToken});
  
  Future<Either<Failure, ShippingQuoteEntity>> getShippingQuote(Map<String, dynamic> data, {String? guestToken});
  
  Future<Either<Failure, PlaceOrderEntity>> placeOrder(Map<String, dynamic> data, {String? guestToken, String? idempotencyKey});
  Future<Either<Failure, PlaceOrderEntity>> startPayment(String orderNumber, {String? guestToken});
  Future<Either<Failure, PlaceOrderEntity>> getPaymentStatus(String orderNumber, {String? guestToken});
  Future<Either<Failure, PlaceOrderEntity>> confirmPayment(String orderNumber, {String? guestToken});
}
