import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';

import '../../../../../../core/utils/app_colors.dart';
import '../../../../../../core/theme/app_theme.dart';
import '../../cubit/cart_state.dart';

class CartOrderSummary extends StatelessWidget {
  final CartState state;

  const CartOrderSummary({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.orderDetailsHeader.tr(context), style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
        AppSizes.h(8),
        Container(
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              // Removed redundant product list as it's shown in CartStoreSection

              // Dashed Line Divider
              Row(
                children: [
                  _buildCutout(isLeft: true, theme: theme),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Flex(
                          direction: Axis.horizontal,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          mainAxisSize: MainAxisSize.max,
                          children: List.generate(
                            (constraints.constrainWidth() / 8).floor(),
                            (index) => SizedBox(
                              width: 4.w,
                              height: 1.h,
                              child: DecoratedBox(
                                decoration: BoxDecoration(color: theme.dividerColor),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  _buildCutout(isLeft: false, theme: theme),
                ],
              ),
              // Total Section
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppStrings.totalCostLabel.tr(context), style: context.text.labelMedium?.copyWith(fontWeight: FontWeight.w600)),
                    Row(
                      children: [
                        Text(
                          state.total.toStringAsFixed(2),
                          style: context.text.titleMedium?.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          ' ${AppStrings.currencyLabel.tr(context)}',
                          style: context.text.labelSmall?.copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(BuildContext context, String title, String price) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            title,
            style: context.text.labelMedium?.copyWith(color: Theme.of(context).hintColor),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        AppSizes.w(16),
        Row(
          children: [
            Text(price, style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            AppSizes.w(4),
            Text(AppStrings.currencyLabel.tr(context), style: context.text.labelSmall?.copyWith(color: Theme.of(context).hintColor)),
          ],
        ),
      ],
    );
  }

  Widget _buildCutout({required bool isLeft, required ThemeData theme}) {
    return SizedBox(
      height: 20.h,
      width: 10.w,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.horizontal(
            left: isLeft ? Radius.zero : Radius.circular(20.r),
            right: isLeft ? Radius.circular(20.r) : Radius.zero,
          ),
        ),
      ),
    );
  }
}
