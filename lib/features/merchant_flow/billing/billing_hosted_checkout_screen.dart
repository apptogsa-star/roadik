import 'package:flutter/material.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'billing_api.dart';
import 'billing_checkout_flow.dart';

/// The payment form is hosted by the gateway. Only a recognized return URL is
/// sent to the billing sync endpoint; closing this page means still pending.
class BillingHostedCheckoutScreen extends StatefulWidget {
  const BillingHostedCheckoutScreen({super.key, required this.checkoutUrl, required this.flow});
  final Uri checkoutUrl;
  final BillingCheckoutFlow flow;

  @override
  State<BillingHostedCheckoutScreen> createState() => _BillingHostedCheckoutScreenState();
}

class _BillingHostedCheckoutScreenState extends State<BillingHostedCheckoutScreen> {
  late final WebViewController _controller;
  bool _loading = true;
  bool _finishing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (_) {
          if (mounted) setState(() => _loading = true);
        },
        onPageFinished: (_) {
          if (mounted) setState(() => _loading = false);
        },
        onWebResourceError: (error) {
          if (mounted && error.isForMainFrame == true) {
            setState(() => _error = error.description);
          }
        },
        onNavigationRequest: (request) {
          final uri = Uri.tryParse(request.url);
          if (uri == null || BillingReturnSignal.fromUrl(uri) == null) {
            return NavigationDecision.navigate;
          }
          if (!_finishing) _confirm(uri);
          return NavigationDecision.prevent;
        },
      ))
      ..loadRequest(widget.checkoutUrl);
  }

  Future<void> _confirm(Uri uri) async {
    setState(() {
      _finishing = true;
      _error = null;
    });
    try {
      final outcome = await widget.flow.handleReturnUrl(uri);
      if (mounted) Navigator.pop(context, outcome);
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error.toString();
          _finishing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF0C0E12),
    appBar: AppBar(
      backgroundColor: const Color(0xFF0C0E12),
      title: Text(AppStringsCatalog08.secureCheckout.tr(context)),
      actions: [
        TextButton(
          onPressed: _finishing ? null : () => Navigator.pop(context),
          child: Text(AppStringsCatalog08.close.tr(context)),
        ),
      ],
    ),
    body: Column(children: [
      if (_loading || _finishing) const LinearProgressIndicator(),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(_error!, style: const TextStyle(color: Colors.redAccent)),
        ),
      Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Text(
          AppStringsCatalog08.paymentConfirmationNotice.tr(context),
          style: TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ),
      Expanded(child: WebViewWidget(controller: _controller)),
    ]),
  );
}
