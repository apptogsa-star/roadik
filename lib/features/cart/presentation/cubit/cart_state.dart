import 'package:equatable/equatable.dart';
import '../../data/models/cart_model.dart';
import '../../data/models/coupon_model.dart';

class CartState extends Equatable {
  final bool isLoading;
  final bool isOperationLoading;
  final int cartBadgeCount;
  final List<CartShopGroup> cartGroups;
  final Coupon? appliedCoupon;
  final String? errorMessage;
  final String? successMessage;
  final Map<String, List<String>> validationErrors;

  const CartState({
    this.isLoading = false,
    this.isOperationLoading = false,
    this.cartBadgeCount = 0,
    this.cartGroups = const [],
    this.appliedCoupon,
    this.errorMessage,
    this.successMessage,
    this.validationErrors = const {},
  });

  CartState copyWith({
    bool? isLoading,
    bool? isOperationLoading,
    int? cartBadgeCount,
    List<CartShopGroup>? cartGroups,
    Coupon? appliedCoupon,
    String? errorMessage,
    String? successMessage,
    Map<String, List<String>>? validationErrors,
    bool clearCoupon = false,
  }) {
    return CartState(
      isLoading: isLoading ?? this.isLoading,
      isOperationLoading: isOperationLoading ?? this.isOperationLoading,
      cartBadgeCount: cartBadgeCount ?? this.cartBadgeCount,
      cartGroups: cartGroups ?? this.cartGroups,
      appliedCoupon: clearCoupon ? null : (appliedCoupon ?? this.appliedCoupon),
      errorMessage: errorMessage,
      successMessage: successMessage,
      validationErrors: validationErrors ?? this.validationErrors,
    );
  }

  double get subtotal => cartGroups.fold(0.0, (sum, group) {
        return sum + group.products.fold(0.0, (pSum, p) => pSum + (p.price * p.quantity));
      });

  /// Calculates discount for a specific subtotal (e.g. for a single shop during checkout)
  double getDiscountFor(double currentSubtotal) {
    if (appliedCoupon == null) return 0.0;
    if (appliedCoupon!.type == 'percentage') {
      return currentSubtotal * (appliedCoupon!.value / 100);
    } else {
      // Fixed amount - in a multi-shop scenario, usually applies to the whole order.
      // For now, we apply it to the checkout shop if that's the only one being checked out.
      return appliedCoupon!.value;
    }
  }

  /// Calculates total for a specific subtotal and delivery cost
  double getTotalFor(double currentSubtotal, double delivery) {
    final discount = getDiscountFor(currentSubtotal);
    final t = currentSubtotal - discount + delivery;
    return t < 0 ? 0 : t;
  }

  /// @deprecated Use [getDiscountFor] with specific shop subtotal during checkout
  double get discountAmount => getDiscountFor(subtotal);

  /// @deprecated Use [getTotalFor] with specific shop subtotal during checkout
  double get total {
    final t = subtotal - discountAmount;
    return t < 0 ? 0 : t;
  }

  int get totalCount => cartGroups.fold(0, (sum, group) {
        return sum + group.products.fold(0, (pCount, p) => pCount + p.quantity);
      });

  @override
  List<Object?> get props => [
    isLoading, isOperationLoading, cartBadgeCount, cartGroups, appliedCoupon,
    errorMessage, successMessage, validationErrors,
  ];
}
