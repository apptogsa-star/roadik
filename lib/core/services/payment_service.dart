import 'package:flutter/material.dart';
import 'package:dartz/dartz.dart';
import '../../features/checkout/domain/repositories/checkout_repository.dart';
import '../../features/checkout/domain/entities/checkout_entities.dart';
import '../../features/checkout/presentation/pages/payment_webview_screen.dart';
import '../errors/failures.dart';
import '../enums/payment_enums.dart';

class PaymentService {
  final CheckoutRepository checkoutRepository;

  PaymentService(this.checkoutRepository);

  /// Orchestrates the full payment flow: Start -> WebView -> Verify (Polling)
  Future<Either<Failure, PlaceOrderEntity>> processPayment({
    required BuildContext context,
    required String orderNumber,
    String? guestToken,
  }) async {
    // 1. Start Payment (Get Redirect URL)
    final startResult = await checkoutRepository.startPayment(orderNumber, guestToken: guestToken);
    
    return await startResult.fold(
      (failure) => Left(failure),
      (orderData) async {
        if (orderData.redirectUrl != null && orderData.redirectUrl!.isNotEmpty) {
          // 2. Open WebView
          final success = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PaymentWebViewScreen(url: orderData.redirectUrl!),
            ),
          );

          if (success == true) {
            // 3. Verify Payment with Polling
            return await _verifyWithPolling(orderNumber, guestToken);
          } else {
            return const Left(ServerFailure('تم إلغاء عملية الدفع أو فشلت'));
          }
        } else {
          return Right(orderData); // COD or already paid
        }
      },
    );
  }

  Future<Either<Failure, PlaceOrderEntity>> _verifyWithPolling(String orderNumber, String? guestToken) async {
    int attempts = 0;
    const maxAttempts = 3;
    const delay = Duration(seconds: 2);

    while (attempts < maxAttempts) {
      attempts++;
      final result = await checkoutRepository.confirmPayment(orderNumber, guestToken: guestToken);
      
      final Either<Failure, PlaceOrderEntity>? finalResult = await result.fold(
        (failure) async => attempts < maxAttempts ? null : Left(failure),
        (orderData) async {
          if (orderData.paymentStatus == OrderPaymentStatus.paid) {
            return Right(orderData);
          }
          return attempts < maxAttempts ? null : Right(orderData);
        },
      );

      if (finalResult != null) return finalResult;
      await Future.delayed(delay);
    }
    
    return const Left(ServerFailure('جاري تأكيد الدفع، يرجى التحديث يدوياً من صفحة الطلبات'));
  }

  /// Verification only (for Checkout flow which already has a redirect URL)
  Future<Either<Failure, PlaceOrderEntity>> verifyOnly({
    required String orderNumber,
    String? guestToken,
  }) async {
    return await _verifyWithPolling(orderNumber, guestToken);
  }
}
