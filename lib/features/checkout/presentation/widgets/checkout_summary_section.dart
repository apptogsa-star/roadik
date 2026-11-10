import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/checkout/presentation/cubit/checkout_state.dart';
import 'package:flutter/material.dart';

class CheckoutSummarySection extends StatelessWidget {
  final CheckoutState state;

  const CheckoutSummarySection({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final currency = AppBootstrapService.instance.settings.currencySymbol ?? 'SAR';
    final subtotal = state.checkoutContext?.cart?.subtotal ?? 0;
    final discount = state.checkoutContext?.cart?.discount ?? 0;
    final shippingCost = state.selectedFulfillmentType == 'pickup' ? 0 : (state.quote?.shippingPrice ?? 0);
    final total = state.selectedFulfillmentType == 'pickup'
        ? (state.checkoutContext?.cart?.total ?? 0)
        : (state.quote?.estimatedTotal ?? state.checkoutContext?.cart?.total ?? 0);

    return Column(
      children: [
        _CheckoutSummaryRow(
          title: AppStrings.subtotal.tr(context),
          value: '$subtotal $currency',
        ),
        if (discount > 0) ...[
          const SizedBox(height: 8),
          _CheckoutSummaryRow(
            title: AppStrings.discount.tr(context),
            value: '-$discount $currency',
            color: Colors.green.shade700,
          ),
        ],
        const SizedBox(height: 8),
        _CheckoutSummaryRow(
          title: AppStrings.shippingFees.tr(context),
          value: '$shippingCost $currency',
        ),
        const Divider(height: 40),
        _CheckoutSummaryRow(
          title: AppStrings.totalAmount.tr(context),
          value: '$total $currency',
          color: AppColors.primary,
        ),
      ],
    );
  }
}

class _CheckoutSummaryRow extends StatelessWidget {
  final String title;
  final String value;
  final Color? color;

  const _CheckoutSummaryRow({
    required this.title,
    required this.value,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(color: theme.hintColor),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color ?? theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
