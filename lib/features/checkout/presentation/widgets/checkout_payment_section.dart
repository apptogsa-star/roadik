import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/checkout/domain/entities/checkout_entities.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CheckoutPaymentSection extends StatelessWidget {
  final List<PaymentMethodEntity> paymentMethods;
  final int? selectedPaymentMethodId;
  final ValueChanged<int?> onSelect;

  const CheckoutPaymentSection({
    super.key,
    required this.paymentMethods,
    required this.selectedPaymentMethodId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fillColor = theme.dividerColor.withValues(alpha: 0.05);

    return Column(
      children: paymentMethods.map((method) {
        final isSelected = selectedPaymentMethodId == method.id;
        return GestureDetector(
          onTap: () => onSelect(method.id),
          child: Container(
            margin: EdgeInsets.only(bottom: 8.h),
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              border: Border.all(color: isSelected ? AppColors.primary : Colors.transparent, width: 1.5),
              borderRadius: BorderRadius.circular(16.r),
              color: isSelected ? AppColors.primary.withValues(alpha: 0.04) : fillColor,
            ),
            child: Row(
              children: [
                Icon(
                  isSelected ? Icons.check_circle : Icons.circle_outlined,
                  color: isSelected ? AppColors.primary : theme.hintColor,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        method.name ?? '',
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      if ((method.description ?? '').isNotEmpty)
                        Text(
                          method.description!,
                          style: TextStyle(color: theme.hintColor, fontSize: 10.sp),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
