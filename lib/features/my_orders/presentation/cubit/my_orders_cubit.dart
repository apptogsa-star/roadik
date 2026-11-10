import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domin/repositories/my_orders_repository.dart';
import '../../data/models/order_model.dart';
import '../../../../core/services/payment_service.dart';
import 'my_orders_states.dart';

class MyOrdersCubit extends Cubit<MyOrdersState> {
  final MyOrderRepository repository;
  final PaymentService paymentService;
  
  List<MyOrderData> allOrders = [];
  int currentPage = 1;
  int lastPage = 1;
  bool isFetchingMore = false;
  String? currentFilterStatus;
  
  MyOrdersCubit({
    required this.repository,
    required this.paymentService,
  }) : super(MyOrdersInitial());

  Future<void> getMyOrders({String? status, bool isRefresh = true}) async {
    if (isRefresh) {
      currentPage = 1;
      allOrders = [];
      currentFilterStatus = status;
      emit(MyOrdersLoading());
    } else {
      if (currentPage >= lastPage || isFetchingMore) return;
      isFetchingMore = true;
    }
    
    final result = await repository.getOrder(
      status: status, 
      page: isRefresh ? 1 : currentPage + 1,
    );
    
    result.fold(
      (failure) {
        isFetchingMore = false;
        emit(MyOrdersError(failure.message));
      },
      (ordersResponse) {
        isFetchingMore = false;
        currentPage = ordersResponse.currentPage;
        lastPage = ordersResponse.lastPage;
        
        if (isRefresh) {
          allOrders = [...ordersResponse.data];
        } else {
          allOrders = [...allOrders, ...ordersResponse.data];
        }
        
        emit(MyOrdersLoaded(allOrders));
      },
    );
  }

  Future<void> loadMore() async {
    await getMyOrders(status: currentFilterStatus, isRefresh: false);
  }

  Future<void> resumePayment(BuildContext context, MyOrderData order) async {
    emit(MyOrderDetailsLoading());

    final result = await paymentService.processPayment(
      context: context,
      orderNumber: order.orderNumber,
    );

    result.fold(
      (failure) => emit(MyOrderDetailsError(failure.message)),
      (_) => getMyOrders(status: currentFilterStatus, isRefresh: true),
    );
  }

  Future<void> getOrderDetails({required String orderNumber}) async {
    emit(MyOrderDetailsLoading());
    
    final result = await repository.getOrderDetails(
      orderNumber: orderNumber,
    );
    
    result.fold(
      (failure) => emit(MyOrderDetailsError(failure.message)),
      (data) => emit(MyOrderDetailsLoaded(data)),
    );
  }
}
