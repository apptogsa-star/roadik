import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../data/datasources/my_orders_remote_data_source.dart';
import '../../data/models/order_details.dart';
import '../../data/models/order_model.dart';

abstract class MyOrderRepository {
  Future<Either<Failure, MyOrderResponse>> getOrder({String? status, int page = 1, String? guestToken});
  Future<Either<Failure, InvoiceData>> getOrderDetails({required String orderNumber, String? guestToken});
}

class MyOrderRepositoryImpl implements MyOrderRepository {
  final MyOrdersRemoteDataSource remoteDataSource;

  MyOrderRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, MyOrderResponse>> getOrder({String? status, int page = 1, String? guestToken}) async {
    try {
      final response = await remoteDataSource.getOrder(status: status, page: page, guestToken: guestToken);
      return Right(response);
    } on Failure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, InvoiceData>> getOrderDetails({required String orderNumber, String? guestToken}) async {
    try {
      final myOrderDetails = await remoteDataSource.getOrderDetails(orderNumber: orderNumber, guestToken: guestToken);
      return Right(myOrderDetails);
    } on Failure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
