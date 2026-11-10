import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';

import '../../../../../../core/theme/app_theme.dart';
import '../../../../../../core/utils/app_colors.dart';

class ProductAddToCartBar extends StatelessWidget {
  final double quantity;
  final bool isAvailable;
  final double? lineTotal;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback? onAddToCart;

  const ProductAddToCartBar({
    super.key,
    required this.quantity,
    this.isAvailable = true,
    this.lineTotal,
    required this.onIncrement,
    required this.onDecrement,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Opacity(
      opacity: isAvailable ? 1.0 : 0.6,
      child: SizedBox(
        width: double.infinity,
        height: 54.h,
        child: ElevatedButton.icon(
          onPressed: isAvailable ? onAddToCart : null,
          icon: Icon(CupertinoIcons.cart_fill, color: Colors.white, size: 24.r),
          label: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.addToCart.tr(context),
                style: context.text.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (lineTotal != null)
                Text(
                  '${lineTotal!.toStringAsFixed(2)} ${AppStrings.currencyLabel.tr(context)}',
                  style: context.text.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: isAvailable ? AppColors.primary: theme.disabledColor,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),
        ),
      ),
    );
  }
}
