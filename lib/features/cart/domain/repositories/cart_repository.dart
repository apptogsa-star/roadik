import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../data/models/cart_model.dart';

abstract class CartRepository {
  Future<Either<Failure, CartResponse>> fetchCart();
  Future<Either<Failure, int>> getCartCount();
  Future<Either<Failure, CartResponse>> addToCart(String productId, String quantity, {String? variantId});
  Future<Either<Failure, CartResponse>> updateCart(int id, String quantity);
  Future<Either<Failure, CartResponse>> removeFromCart(int id);
  Future<Either<Failure, String>> clearCart();
  Future<Either<Failure, CartResponse>> verifyCoupon(String code);
  Future<Either<Failure, CartResponse>> removeCoupon();
}
