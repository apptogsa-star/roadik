import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/cart_remote_data_source.dart';
import '../models/cart_model.dart';

class CartRepositoryImpl implements CartRepository {
  final CartRemoteDataSource remoteDataSource;

  CartRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, CartResponse>> fetchCart() async {
    try {
      final response = await remoteDataSource.fetchCart();
      return Right(response);
    } catch (e) {
      return Left(_handleFailure(e));
    }
  }

  @override
  Future<Either<Failure, int>> getCartCount() async {
    try {
      final count = await remoteDataSource.getCartCount();
      return Right(count);
    } catch (e) {
      return const Right(0);
    }
  }

  @override
  Future<Either<Failure, CartResponse>> addToCart(String productId, String quantity, {String? variantId}) async {
    try {
      final response = await remoteDataSource.addToCart(productId, quantity, variantId: variantId);
      return Right(response);
    } catch (e) {
      return Left(_handleFailure(e));
    }
  }

  @override
  Future<Either<Failure, CartResponse>> updateCart(int id, String quantity) async {
    try {
      final response = await remoteDataSource.updateCart(id, quantity);
      return Right(response);
    } catch (e) {
      return Left(_handleFailure(e));
    }
  }

  @override
  Future<Either<Failure, CartResponse>> removeFromCart(int id) async {
    try {
      final response = await remoteDataSource.removeFromCart(id);
      return Right(response);
    } catch (e) {
      return Left(_handleFailure(e));
    }
  }

  @override
  Future<Either<Failure, String>> clearCart() async {
    try {
      final response = await remoteDataSource.clearCart();
      if (response['status'] == true) {
        return Right(response['message'] ?? 'Success');
      }
      return Left(ServerFailure(response['message'] ?? 'Error'));
    } catch (e) {
      return Left(_handleFailure(e));
    }
  }

  @override
  Future<Either<Failure, CartResponse>> verifyCoupon(String code) async {
    try {
      final response = await remoteDataSource.verifyCoupon(code);
      return Right(response);
    } catch (e) {
      return Left(_handleFailure(e));
    }
  }

  @override
  Future<Either<Failure, CartResponse>> removeCoupon() async {
    try {
      final response = await remoteDataSource.removeCoupon();
      return Right(response);
    } catch (e) {
      return Left(_handleFailure(e));
    }
  }

  Failure _handleFailure(Object e) {
    if (e is ApiException) {
      return ServerFailure(e.message);
    }
    if (e is DioException) {
      if (e.response?.data != null && e.response?.data is Map) {
        final message = e.response?.data['message'];
        if (message != null) return ServerFailure(message.toString());
      }
      return ServerFailure(e.message ?? 'Server connection error');
    }
    return ServerFailure(e.toString());
  }
}
