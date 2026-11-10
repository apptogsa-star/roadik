import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/checkout_entities.dart';
import '../../domain/repositories/checkout_repository.dart';
import '../datasources/checkout_remote_datasource.dart';
import '../models/checkout_models.dart';

class CheckoutRepositoryImpl implements CheckoutRepository {
  final CheckoutRemoteDataSource remoteDataSource;

  CheckoutRepositoryImpl(this.remoteDataSource);

  Failure _handleError(dynamic error) {
    if (error is DioException) {
      if (error.response?.statusCode == 422) {
        final data = error.response?.data;
        if (data is Map<String, dynamic> && data['errors'] != null) {
          return ValidationFailure(
            data['message'] ?? 'Validation Error',
            errors: data['errors'],
          );
        }
      }
      return ServerFailure(error.message ?? 'Server error occurred');
    }
    return ServerFailure(error.toString());
  }

  @override
  Future<Either<Failure, CheckoutContextEntity>> getCheckoutContext({String? guestToken}) async {
    try {
      final response = await remoteDataSource.getCheckoutContext(guestToken: guestToken);
      
      final data = response.data;
      if (data == null) return const Left(ServerFailure('Data is null'));

      final entity = CheckoutContextEntity(
        cart: data.cart != null ? CartEntity(
          subtotal: data.cart?.subtotal,
          discount: data.cart?.discount,
          total: data.cart?.total,
          currency: data.cart?.currency,
        ) : null,
        shippingMethods: data.shippingMethods?.map((e) => e.toEntity()).toList(),
        paymentMethods: data.paymentMethods?.map((e) => e.toEntity()).toList(),
        cities: data.cities?.map((e) => e.toEntity()).toList(),
        pickupWarehouses: data.pickupWarehouses?.map((e) => e.toEntity()).toList(),
        fulfillmentTypes: data.fulfillmentTypes,
        guestToken: response.meta?.guestToken,
      );

      return Right(entity);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, List<AreaEntity>>> getAreasByCity(int cityId, {String? guestToken}) async {
    try {
      final response = await remoteDataSource.getAreasByCity(cityId, guestToken: guestToken);
      
      final areas = response.data?.map((e) => e.toEntity()).toList() ?? [];

      return Right(areas);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, ShippingQuoteEntity>> getShippingQuote(Map<String, dynamic> data, {String? guestToken}) async {
    try {
      final response = await remoteDataSource.getShippingQuote(data, guestToken: guestToken);
      
      final quoteData = response.data;
      if (quoteData == null) return const Left(ServerFailure('Quote Data is null'));

      final entity = ShippingQuoteEntity(
        shippingPrice: quoteData.shippingPrice,
        estimatedTotal: quoteData.estimatedTotal,
        currency: quoteData.currency,
      );

      return Right(entity);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, PlaceOrderEntity>> placeOrder(Map<String, dynamic> data, {String? guestToken, String? idempotencyKey}) async {
    try {
      final response = await remoteDataSource.placeOrder(data, guestToken: guestToken, idempotencyKey: idempotencyKey);
      return _mapPlaceOrderResponse(response);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, PlaceOrderEntity>> startPayment(String orderNumber, {String? guestToken}) async {
    try {
      final response = await remoteDataSource.startPayment(orderNumber, guestToken: guestToken);
      return _mapPlaceOrderResponse(response);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, PlaceOrderEntity>> getPaymentStatus(String orderNumber, {String? guestToken}) async {
    try {
      final response = await remoteDataSource.getPaymentStatus(orderNumber, guestToken: guestToken);
      return _mapPlaceOrderResponse(response);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, PlaceOrderEntity>> confirmPayment(String orderNumber, {String? guestToken}) async {
    try {
      final response = await remoteDataSource.confirmPayment(orderNumber, guestToken: guestToken);
      return _mapPlaceOrderResponse(response);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  Either<Failure, PlaceOrderEntity> _mapPlaceOrderResponse(PlaceOrderResponse response) {
    if (response.status == false && response.errors != null) {
      return Left(ValidationFailure(response.message ?? 'Validation Error', errors: response.errors));
    }

    final orderData = response.data;
    if (orderData == null) return const Left(ServerFailure('Order Data is null'));

    return Right(orderData.toEntity());
  }
}
