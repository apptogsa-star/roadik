import 'billing_api.dart';

class BillingCheckoutOutcome {
  const BillingCheckoutOutcome({required this.activated, this.subscription, this.message = ''});
  final bool activated;
  final BillingSubscription? subscription;
  final String message;
}

/// Coordinates server confirmation. Browser navigation alone never activates a plan.
class BillingCheckoutFlow {
  BillingCheckoutFlow(this._api);
  final BillingApi _api;

  Future<BillingCheckoutOutcome> handleCheckout(BillingCheckout checkout, {required bool testMode}) async {
    if (testMode && checkout.isPaid) {
      return BillingCheckoutOutcome(
        activated: true,
        subscription: await _api.getSubscription(),
      );
    }
    return const BillingCheckoutOutcome(activated: false);
  }

  Future<BillingCheckoutOutcome?> handleReturnUrl(Uri url) async {
    final signal = BillingReturnSignal.fromUrl(url);
    if (signal == null) return null;
    final result = await _api.syncReturn(signal);
    if (!result.activated) {
      return BillingCheckoutOutcome(activated: false, message: result.message);
    }
    return BillingCheckoutOutcome(
      activated: true,
      message: result.message,
      subscription: await _api.getSubscription(),
    );
  }
}
