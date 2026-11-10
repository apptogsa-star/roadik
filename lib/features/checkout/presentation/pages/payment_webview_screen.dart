// import 'package:flutter/material.dart';
// import 'package:webview_flutter/webview_flutter.dart';
// import '../../../../core/widgets/main_appbar.dart';
// import '../../../../core/utils/app_strings.dart';
// import '../../../../core/localization/app_localizations.dart';
//
// class PaymentWebViewScreen extends StatefulWidget {
//   final String url;
//
//   const PaymentWebViewScreen({super.key, required this.url});
//
//   @override
//   State<PaymentWebViewScreen> createState() => _PaymentWebViewScreenState();
// }
//
// class _PaymentWebViewScreenState extends State<PaymentWebViewScreen> {
//   late final WebViewController _controller;
//   bool _isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _controller = WebViewController()
//       ..setJavaScriptMode(JavaScriptMode.unrestricted)
//       ..setBackgroundColor(const Color(0x00000000))
//       ..setNavigationDelegate(
//         NavigationDelegate(
//           onProgress: (int progress) {
//             // Update loading bar.
//           },
//           onPageStarted: (String url) {
//             setState(() => _isLoading = true);
//           },
//           onPageFinished: (String url) {
//             setState(() => _isLoading = false);
//
//             // Success detection logic
//             if (url.contains('success') || url.contains('checkout/success') || url.contains('payments/callback')) {
//                Navigator.pop(context, true);
//             }
//           },
//           onWebResourceError: (WebResourceError error) {},
//           onNavigationRequest: (NavigationRequest request) {
//             if (request.url.contains('success')) {
//               Navigator.pop(context, true);
//               return NavigationDecision.prevent;
//             }
//             return NavigationDecision.navigate;
//           },
//         ),
//       )
//       ..loadRequest(Uri.parse(widget.url));
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: MainAppbar(
//         title: AppStrings.securePayment.tr(context),
//         backBtn: true,
//       ),
//       body: Stack(
//         children: [
//           WebViewWidget(controller: _controller),
//           if (_isLoading)
//             const Center(
//               child: CircularProgressIndicator(),
//             ),
//         ],
//       ),
//     );
//   }
// }
//
//

import 'package:flutter/material.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';

/// Result returned when the WebView closes after a payment attempt.
enum PaymentWebViewResult { success, failed, cancelled }

class PaymentWebViewScreen extends StatefulWidget {
  final String url;

  const PaymentWebViewScreen({
    super.key,
    required this.url,
  });

  @override
  State<PaymentWebViewScreen> createState() => _PaymentWebViewScreenState();
}

class _PaymentWebViewScreenState extends State<PaymentWebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  PaymentWebViewResult? _result;

  // URL patterns that indicate payment outcomes.
  // The backend should redirect to one of these after Moyasar processes the payment.
  static const List<String> _successPatterns = [
    '/checkout/success',
    '/payment/success',
    '/payment/callback',
    'status=paid',
    'status=completed',
    'payment_status=paid',
  ];

  static const List<String> _failurePatterns = [
    '/checkout/failed',
    '/payment/failed',
    '/payment/cancel',
    'status=failed',
    'status=canceled',
    'payment_status=failed',
  ];

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _isLoading = true),
          onPageFinished: (_) => setState(() => _isLoading = false),
          onNavigationRequest: (request) {
            final url = request.url.toLowerCase();

            // Check for success patterns
            if (_successPatterns.any((p) => url.contains(p))) {
              _result = PaymentWebViewResult.success;
              Navigator.pop(context, PaymentWebViewResult.success);
              return NavigationDecision.prevent;
            }

            // Check for failure patterns
            if (_failurePatterns.any((p) => url.contains(p))) {
              _result = PaymentWebViewResult.failed;
              Navigator.pop(context, PaymentWebViewResult.failed);
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
          onWebResourceError: (error) {
            debugPrint('WebView error: ${error.description}');
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      // When user presses back, return 'cancelled'
      onPopInvokedWithResult: (didPop, result) {
        if (didPop && _result == null) {
          _result = PaymentWebViewResult.cancelled;
        }
      },
      child: Scaffold(
        appBar: MainAppbar(
          title: AppStrings.securePayment.tr(context),
          backBtn: true,
          actions: [
            if (_isLoading)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                      strokeWidth: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_isLoading)
              Container(
                color: theme.scaffoldBackgroundColor,
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
