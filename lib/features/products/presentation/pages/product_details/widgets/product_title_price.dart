import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import '../../../../../../core/utils/app_colors.dart';
import '../../../../../../core/theme/app_theme.dart';
import '../../../../../../core/localization/app_localizations.dart';
import '../../../../data/models/product_details_model.dart';

class ProductTitlePrice extends StatelessWidget {
  final ProductDetails product;
  final double price;

  const ProductTitlePrice({
    super.key,
    required this.product,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                product.name,
                style: context.text.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            AppSizes.w(12),
            Text(
              '${price.toStringAsFixed(2)} ${AppStringsCatalog05.currencyLabel.tr(context)}',
              style: context.text.titleMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        AppSizes.h(4),
        Row(
          children: [
            Icon(Icons.verified, color: AppColors.primary, size: 14.r),
            AppSizes.w(4),
            Text(
              '${AppStringsCatalog06.soldBy.tr(context)} ${AppStringsCatalog06.elbayanStoreName.tr(context)}',
              style: context.text.labelSmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
