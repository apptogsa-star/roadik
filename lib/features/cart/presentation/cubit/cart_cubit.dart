import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/cart_model.dart';
import '../../domain/repositories/cart_repository.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  final CartRepository repository;

  CartCubit({required this.repository}) : super(const CartState());

  Future<void> getCart() async {
    emit(state.copyWith(isLoading: true, errorMessage: null, successMessage: null));
    final result = await repository.fetchCart();
    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.message)),
      (response) => emit(state.copyWith(
        isLoading: false,
        cartGroups: response.data,
        cartBadgeCount: _calculateTotalCount(response.data),
      )),
    );
  }

  Future<void> getCartBadgeCount() async {
    final result = await repository.getCartCount();
    result.fold(
      (failure) => null,
      (count) => emit(state.copyWith(cartBadgeCount: count)),
    );
  }

  int _calculateTotalCount(List<CartShopGroup> groups) {
    return groups.fold(0, (sum, group) {
      return sum + group.products.fold(0, (pCount, p) => pCount + p.quantity);
    });
  }

  Future<void> addToCart({required int productId, double quantity = 1.0, int? variantId}) async {
    emit(state.copyWith(isOperationLoading: true, errorMessage: null, successMessage: null));
    final result = await repository.addToCart(
      productId.toString(),
      quantity.toString(),
      variantId: variantId?.toString(),
    );
    result.fold(
      (failure) => emit(state.copyWith(isOperationLoading: false, errorMessage: failure.message)),
      (response) {
        emit(state.copyWith(
          isOperationLoading: false,
          successMessage: response.message,
          cartGroups: response.data,
          cartBadgeCount: _calculateTotalCount(response.data),
        ));
      },
    );
  }

  Future<void> updateQuantity(int id, int quantity) async {
    emit(state.copyWith(isOperationLoading: true, errorMessage: null, successMessage: null));
    final result = await repository.updateCart(id, quantity.toString());
    result.fold(
      (failure) => emit(state.copyWith(isOperationLoading: false, errorMessage: failure.message)),
      (response) {
        emit(state.copyWith(
          isOperationLoading: false,
          successMessage: response.message,
          cartGroups: response.data,
          cartBadgeCount: _calculateTotalCount(response.data),
        ));
      },
    );
  }

  Future<void> removeItem(int id) async {
    emit(state.copyWith(isOperationLoading: true, errorMessage: null, successMessage: null));
    final result = await repository.removeFromCart(id);
    result.fold(
      (failure) => emit(state.copyWith(isOperationLoading: false, errorMessage: failure.message)),
      (response) {
        emit(state.copyWith(
          isOperationLoading: false,
          successMessage: response.message,
          cartGroups: response.data,
          cartBadgeCount: _calculateTotalCount(response.data),
        ));
      },
    );
  }

  Future<void> clearCart() async {
    emit(state.copyWith(isLoading: true, errorMessage: null, successMessage: null));
    final result = await repository.clearCart();
    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.message)),
      (message) {
        emit(state.copyWith(
          isLoading: false,
          successMessage: message,
          cartGroups: [],
          cartBadgeCount: 0,
          clearCoupon: true,
        ));
      },
    );
  }

  Future<void> applyCoupon(String code) async {
    if (code.isEmpty) return;
    emit(state.copyWith(isOperationLoading: true, errorMessage: null, successMessage: null));
    final result = await repository.verifyCoupon(code);
    result.fold(
      (failure) => emit(state.copyWith(isOperationLoading: false, errorMessage: failure.message)),
      (response) => emit(state.copyWith(
        isOperationLoading: false,
        appliedCoupon: response.appliedCoupon,
        cartGroups: response.data,
        cartBadgeCount: _calculateTotalCount(response.data),
        successMessage: response.message,
      )),
    );
  }

  Future<void> removeCoupon() async {
    emit(state.copyWith(isOperationLoading: true, errorMessage: null, successMessage: null));
    final result = await repository.removeCoupon();
    result.fold(
      (failure) => emit(state.copyWith(isOperationLoading: false, errorMessage: failure.message)),
      (response) => emit(state.copyWith(
        isOperationLoading: false,
        appliedCoupon: null,
        clearCoupon: true,
        cartGroups: response.data,
        cartBadgeCount: _calculateTotalCount(response.data),
        successMessage: response.message,
      )),
    );
  }
}
