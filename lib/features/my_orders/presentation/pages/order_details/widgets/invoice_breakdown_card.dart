import 'package:roadik/core/localization/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/my_orders/data/models/order_details.dart';

import '../../../../../../core/utils/app_strings.dart';

class InvoiceBreakdownCard extends StatelessWidget {
  final InvoiceBreakdown breakdown;

  const InvoiceBreakdownCard({super.key, required this.breakdown});

  bool _isZero(String v) =>
      v == '0' || v == '0.0' || v == '0.00' || v.isEmpty;

  @override
  Widget build(BuildContext context) {
    final bool isFreeDelivery = _isZero(breakdown.delivery);
    final bool hasDiscount = !_isZero(breakdown.discount);
    final bool hasCoupon = !_isZero(breakdown.couponDiscount);
    final currency = breakdown.currency;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: context.customColors.primaryLight ?? AppColors.primaryLight,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.invoiceSummary.tr(context),
            style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16.h),
          _buildRow(context, AppStrings.subtotal.tr(context), '${breakdown.subtotal} $currency'),
          SizedBox(height: 12.h),
          _buildRow(
            context,
            AppStrings.deliveryLabelText.tr(context),
            isFreeDelivery ? AppStrings.free.tr(context) : '${breakdown.delivery} $currency',
            valueColor: isFreeDelivery ? context.customColors.success : null,
          ),
          if (hasDiscount) ...[
            SizedBox(height: 12.h),
            _buildRow(
              context,
              AppStrings.discount.tr(context),
              '- ${breakdown.discount} $currency',
              valueColor: Colors.red,
            ),
          ],
          if (hasCoupon) ...[
            SizedBox(height: 12.h),
            _buildRow(
              context,
              AppStrings.couponDiscount.tr(context),
              '- ${breakdown.couponDiscount} $currency',
              valueColor: Colors.red,
            ),
          ],
          SizedBox(height: 16.h),
          const Divider(),
          SizedBox(height: 12.h),
          _buildRow(
            context,
            AppStrings.total.tr(context),
            '${breakdown.total} $currency',
            isBold: true,
            fontSize: 18.sp,
            valueColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildRow(
    BuildContext context,
    String label,
    String value, {
    bool isBold = false,
    double? fontSize,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: fontSize ?? 14.sp,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: Theme.of(context).hintColor,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: fontSize ?? 14.sp,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: valueColor ?? Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
