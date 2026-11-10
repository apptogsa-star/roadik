import 'package:dio/dio.dart';

import '../../../../core/constants/end_points.dart';
import '../../../../core/network/api_client.dart';
import '../models/checkout_models.dart';

abstract class CheckoutRemoteDataSource {
  Future<CheckoutContextResponse> getCheckoutContext({String? guestToken});
  Future<AreasResponse> getAreasByCity(int cityId, {String? guestToken});
  Future<ShippingQuoteResponse> getShippingQuote(Map<String, dynamic> data, {String? guestToken});
  Future<PlaceOrderResponse> placeOrder(Map<String, dynamic> data, {String? guestToken, String? idempotencyKey});
  Future<PlaceOrderResponse> startPayment(String orderNumber, {String? guestToken});
  Future<PlaceOrderResponse> getPaymentStatus(String orderNumber, {String? guestToken});
  Future<PlaceOrderResponse> confirmPayment(String orderNumber, {String? guestToken});
}

class CheckoutRemoteDataSourceImpl implements CheckoutRemoteDataSource {
  final ApiClient apiClient;

  CheckoutRemoteDataSourceImpl({required this.apiClient});

  Map<String, dynamic>? _headers({String? idempotencyKey}) {
    final headers = <String, dynamic>{};
    if (idempotencyKey != null && idempotencyKey.isNotEmpty) {
      headers['X-Idempotency-Key'] = idempotencyKey;
    }
    return headers.isEmpty ? null : headers;
  }

  @override
  Future<CheckoutContextResponse> getCheckoutContext({String? guestToken}) async {
    final response = await apiClient.get(
      AppEndPoints.checkoutContextEndPoint,
    );
    return CheckoutContextResponse.fromJson(response.data);
  }

  @override
  Future<AreasResponse> getAreasByCity(int cityId, {String? guestToken}) async {
    final response = await apiClient.get(
      '${AppEndPoints.checkoutCitiesEndPoint}/$cityId/areas',
    );
    return AreasResponse.fromJson(response.data);
  }

  @override
  Future<ShippingQuoteResponse> getShippingQuote(Map<String, dynamic> data, {String? guestToken}) async {
    final response = await apiClient.post(
      AppEndPoints.checkoutQuoteEndPoint,
      data: data,
    );
    return ShippingQuoteResponse.fromJson(response.data);
  }

  @override
  Future<PlaceOrderResponse> placeOrder(Map<String, dynamic> data, {String? guestToken, String? idempotencyKey}) async {
    final headers = _headers(idempotencyKey: idempotencyKey);
    final response = await apiClient.post(
      AppEndPoints.checkoutPlaceOrderEndPoint,
      data: data,
      options: headers == null ? null : Options(headers: headers),
    );
    return PlaceOrderResponse.fromJson(response.data);
  }

  @override
  Future<PlaceOrderResponse> startPayment(String orderNumber, {String? guestToken}) async {
    final response = await apiClient.post(
      '${AppEndPoints.paymentsEndPoint}/$orderNumber/start',
    );
    return PlaceOrderResponse.fromJson(response.data);
  }

  @override
  Future<PlaceOrderResponse> getPaymentStatus(String orderNumber, {String? guestToken}) async {
    final response = await apiClient.get(
      '${AppEndPoints.paymentsEndPoint}/$orderNumber/status',
    );
    return PlaceOrderResponse.fromJson(response.data);
  }

  @override
  Future<PlaceOrderResponse> confirmPayment(String orderNumber, {String? guestToken}) async {
    final response = await apiClient.post(
      '${AppEndPoints.paymentsEndPoint}/$orderNumber/confirm',
    );
    return PlaceOrderResponse.fromJson(response.data);
  }
}
