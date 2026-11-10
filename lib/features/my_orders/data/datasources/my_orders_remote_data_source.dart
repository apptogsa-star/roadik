import 'package:dio/dio.dart';
import 'package:roadik/features/my_orders/data/models/order_details.dart';
import 'package:roadik/features/my_orders/data/models/order_model.dart';
import '../../../../core/constants/end_points.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response_parser.dart';

abstract class MyOrdersRemoteDataSource {
  Future<MyOrderResponse> getOrder({String? status, int page = 1, String? guestToken});
  Future<InvoiceData> getOrderDetails({required String orderNumber, String? guestToken});
  Future<void> cancelOrder({required String orderNumber, String? guestToken});
}

class MyOrdersRemoteDataSourceImpl implements MyOrdersRemoteDataSource {
  final ApiClient apiClient;

  MyOrdersRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<MyOrderResponse> getOrder({String? status, int page = 1, String? guestToken}) async {
    try {
      final response = await apiClient.get(
        AppEndPoints.ordersEndPoint,
        queryParameters: {
          if (status != null) 'status': status,
          'page': page,
        },
      );

      final envelope = ApiResponseParser.envelope<dynamic>(response);
      if (!envelope.status) {
        throw ServerFailure(envelope.message.isNotEmpty ? envelope.message : 'Failed to load myOrders');
      }
      return MyOrderResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerFailure(
        ApiResponseParser.exceptionFromDio(e, fallbackMessage: 'Failed to load myOrders').message,
      );
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<InvoiceData> getOrderDetails({required String orderNumber, String? guestToken}) async {
    try {
      final response = await apiClient.get(
        '${AppEndPoints.ordersEndPoint}/$orderNumber',
      );

      final envelope = ApiResponseParser.envelope<dynamic>(response);
      if (!envelope.status) {
        throw ServerFailure(envelope.message.isNotEmpty ? envelope.message : 'Failed to load order details');
      }
      final orderDetailsResponse = OrderDetailsResponse.fromJson(response.data);
      return orderDetailsResponse.data;
    } on DioException catch (e) {
      throw ServerFailure(
        ApiResponseParser.exceptionFromDio(e, fallbackMessage: 'Failed to load order details').message,
      );
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> cancelOrder({required String orderNumber, String? guestToken}) async {
    try {
      final response = await apiClient.post(
        '${AppEndPoints.ordersEndPoint}/$orderNumber/cancel',
      );

      final envelope = ApiResponseParser.envelope<dynamic>(response);
      if (!envelope.status) {
        throw ServerFailure(envelope.message.isNotEmpty ? envelope.message : 'Failed to cancel order');
      }
    } on DioException catch (e) {
      throw ServerFailure(
        ApiResponseParser.exceptionFromDio(e, fallbackMessage: 'Failed to cancel order').message,
      );
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }
}
