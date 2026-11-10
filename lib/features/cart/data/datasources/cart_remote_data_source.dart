import 'package:roadik/core/constants/end_points.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import '../models/cart_model.dart';

abstract class CartRemoteDataSource {
  Future<CartResponse> fetchCart();
  Future<int> getCartCount();
  Future<CartResponse> addToCart(String productId, String quantity, {String? variantId});
  Future<CartResponse> updateCart(int id, String quantity);
  Future<CartResponse> removeFromCart(int id);
  Future<Map<String, dynamic>> clearCart();
  Future<CartResponse> verifyCoupon(String code);
  Future<CartResponse> removeCoupon();
}

class CartRemoteDataSourceImpl implements CartRemoteDataSource {
  final ApiClient client;

  CartRemoteDataSourceImpl({required this.client});

  @override
  Future<CartResponse> fetchCart() async {
    final response = await client.get(AppEndPoints.cartEndPoint);
    final envelope = ApiResponseParser.envelope<dynamic>(response);
    if (!envelope.status) {
      throw ApiException(message: envelope.message.isNotEmpty ? envelope.message : 'Failed to load cart');
    }
    return CartResponse.fromJson(Map<String, dynamic>.from(response.data));
  }

  @override
  Future<int> getCartCount() async {
    final response = await client.get(AppEndPoints.cartCountEndPoint);
    final envelope = ApiResponseParser.envelope<dynamic>(response);
    if (!envelope.status) return 0;
    final data = envelope.data;
    if (data is Map) return (data['count'] as num?)?.toInt() ?? 0;
    return 0;
  }

  @override
  Future<CartResponse> addToCart(String productId, String quantity, {String? variantId}) async {
    final response = await client.post(
      AppEndPoints.cartItemsEndPoint,
      data: {
        'product_id': int.tryParse(productId),
        'variant_id': int.tryParse(variantId ?? ''),
        'quantity': int.tryParse(quantity) ?? 1,
      },
    );
    final payload = _requirePayload(response, fallbackMessage: 'Failed to add item to cart');
    return CartResponse.fromJson(payload);
  }

  @override
  Future<CartResponse> updateCart(int id, String quantity) async {
    final response = await client.patch(
      '${AppEndPoints.cartItemsEndPoint}/$id',
      data: {
        'quantity': int.tryParse(quantity) ?? 1,
      },
    );
    final payload = _requirePayload(response, fallbackMessage: 'Failed to update cart');
    return CartResponse.fromJson(payload);
  }

  @override
  Future<CartResponse> removeFromCart(int id) async {
    final response = await client.delete('${AppEndPoints.cartItemsEndPoint}/$id');
    final payload = _requirePayload(response, fallbackMessage: 'Failed to remove cart item');
    return CartResponse.fromJson(payload);
  }

  @override
  Future<Map<String, dynamic>> clearCart() async {
    final cart = await fetchCart();
    for (final group in cart.data) {
      for (final item in group.products) {
        await removeFromCart(item.id);
      }
    }

    return {
      'status': true,
      'message': 'Cart cleared successfully',
    };
  }

  @override
  Future<CartResponse> verifyCoupon(String code) async {
    final response = await client.post(
      AppEndPoints.cartCouponEndPoint,
      data: {
        'code': code,
      },
    );
    final payload = _requirePayload(response, fallbackMessage: 'Failed to verify coupon');
    return CartResponse.fromJson(payload);
  }

  @override
  Future<CartResponse> removeCoupon() async {
    final response = await client.delete(AppEndPoints.cartCouponEndPoint);
    final payload = _requirePayload(response, fallbackMessage: 'Failed to remove coupon');
    return CartResponse.fromJson(payload);
  }

  Map<String, dynamic> _requirePayload(
    dynamic response, {
    required String fallbackMessage,
  }) {
    final envelope = ApiResponseParser.envelope<dynamic>(response);
    if (!envelope.status) {
      throw ApiException(
        statusCode: response.statusCode as int?,
        message: envelope.message.isNotEmpty ? envelope.message : fallbackMessage,
        errors: envelope.errors,
      );
    }
    return response.data is Map<String, dynamic>
        ? response.data as Map<String, dynamic>
        : Map<String, dynamic>.from(response.data as Map);
  }
}
