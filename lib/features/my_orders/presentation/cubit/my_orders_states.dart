import '../../data/models/order_details.dart';
import '../../data/models/order_model.dart';

abstract class MyOrdersState {}
class MyOrdersInitial extends MyOrdersState {}
class MyOrdersLoading extends MyOrdersState {}
class MyOrdersLoaded extends MyOrdersState {
  final  List<MyOrderData> orders;
  MyOrdersLoaded(this.orders);
}
class MyOrdersError extends MyOrdersState {
  final String message;
  MyOrdersError(this.message);
}

class MyOrderDetailsLoading extends MyOrdersState {}
class MyOrderDetailsLoaded extends MyOrdersState {
  final InvoiceData orderDetails;
  MyOrderDetailsLoaded(this.orderDetails);
}
class MyOrderDetailsError extends MyOrdersState {
  final String message;
  MyOrderDetailsError(this.message);
}
