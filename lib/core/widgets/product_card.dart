import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/widgets/custom_network_image.dart';
import 'package:roadik/features/products/data/models/product_model.dart';
import 'package:roadik/config/routes/app_routes.dart';
import '../../core/localization/app_localizations.dart';
import '../utils/app_strings.dart';
import '../constants/app_features.dart';

class ProductCard extends StatelessWidget {
  final HomeProduct product;
  final double? width;
  final EdgeInsetsGeometry? margin;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;

  const ProductCard({
    super.key,
    required this.product,
    this.width,
    this.margin,
    this.isFavorite = false,
    this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.productDetails,
          arguments: product.slug,
        );
      },
      child: Container(
        width: width,
        margin: margin ?? EdgeInsets.only(left: 10.w, bottom: 8.h, top: 4.h),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1), width: 1.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ─── Image Container ───────────────────────────────────────────
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(15.r),
                        topRight: Radius.circular(15.r),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(15.r),
                        topRight: Radius.circular(15.r),
                      ),
                      child: CustomNetworkImage(
                        imageUrl: product.image,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  
                  // Discount Badge
                  if (product.hasDiscount)
                    Positioned(
                      top: 8.h,
                      right: 8.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: AppColors.primary, width: 1.w),
                        ),
                        child: Text(
                          AppStringsCatalog05.discountLabel.tr(context), // Ensure this translates to "تخفيض"
                          style: context.text.labelSmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 10.sp,
                          ),
                        ),
                      ),
                    ),

                  // Favorite Icon
                  if (AppFeatures.favorites && onFavoriteToggle != null)
                    Positioned(
                      top: 8.h,
                      left: 8.w,
                      child: GestureDetector(
                        onTap: onFavoriteToggle,
                        child: CircleAvatar(
                          radius: 16.r,
                          backgroundColor: theme.cardColor.withValues(alpha: 0.9),
                          child: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? AppColors.primary : Colors.grey.shade400,
                            size: 18.r,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // ─── Details Section ─────────────────────────────────────────
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Title
                    Expanded(
                      child: Text(
                        product.title,
                        style: context.text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.sp,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Divider Line
                        Divider(color: theme.dividerColor.withValues(alpha: 0.1), height: 8.h, thickness: 1),
                        
                        // Price Block
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: () {
                            final isMeasurable = product.type == 'measurable';
                            // Measurable with no price yet → "قريباً"
                            if (isMeasurable && product.price == 0) {
                              return Text(
                                AppStringsCatalog06.comingSoon.tr(context),
                                style: context.text.bodySmall?.copyWith(
                                  color: theme.hintColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11.sp,
                                ),
                              );
                            }
                            final unit = isMeasurable ? '/${AppStringsCatalog06.kg.tr(context)}' : null;
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  AppStringsCatalog05.currencyLabel.tr(context),
                                  style: context.text.bodySmall?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10.sp,
                                  ),
                                ),
                                AppSizes.w(2),
                                Text(
                                  product.price.toStringAsFixed(2),
                                  style: context.text.titleMedium?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                    height: 1,
                                  ),
                                ),
                                if (unit != null) ...[
                                  AppSizes.w(2),
                                  Text(
                                    unit,
                                    style: context.text.bodySmall?.copyWith(
                                      color: AppColors.primary,
                                      fontSize: 9.sp,
                                      height: 1.8,
                                    ),
                                  ),
                                ],
                                if (product.oldPrice != null) ...[
                                  AppSizes.w(6),
                                  Text(
                                    product.oldPrice!.toStringAsFixed(2),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: Colors.grey.shade500,
                                      fontSize: 11.sp,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                ],
                              ],
                            );
                          }(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
