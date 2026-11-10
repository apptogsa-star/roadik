import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../../core/utils/app_assets.dart';
import '../../../../../../core/utils/app_colors.dart';
import '../../../../../../core/theme/app_theme.dart';
import '../../../../../../core/widgets/custom_network_image.dart';
import '../../../data/models/cart_model.dart';
import '../../cubit/cart_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartItemWidget extends StatelessWidget {
  final CartProduct item;

  const CartItemWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CartCubit>();

    return Padding(
      padding: EdgeInsets.only(bottom: 12.0.h),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.015),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.horizontal(
                left: Directionality.of(context) == TextDirection.rtl
                    ? Radius.zero
                    : Radius.circular(12.r),
                right: Directionality.of(context) == TextDirection.rtl
                    ? Radius.circular(12.r)
                    : Radius.zero,
              ),
              child: Container(
                width: 85.w,
                height: 110.h,
                color: Theme.of(context).dividerColor.withValues(alpha: 0.05),
                child: CustomNetworkImage(
                  imageUrl: item.cover ?? '',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            AppSizes.w(12),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 6.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            style: context.text.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 12.sp,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        AppSizes.w(8),
                        IconButton(
                          tooltip: 'حذف المنتج',
                          onPressed: () => cubit.removeItem(item.id),
                          icon: Container(
                            padding: EdgeInsets.all(6.r),
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: SvgPicture.asset(
                              AppAssets.trashLogo,
                              width: 18.r,
                              colorFilter: const ColorFilter.mode(
                                Colors.red,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    AppSizes.h(4),
                    // Attributes
                    if (item.attributes.isNotEmpty)
                      Wrap(
                        spacing: 8.w,
                        children: item.attributes
                            .map(
                              (attr) => Text(
                                '${attr.attributeName}: ${attr.value}',
                                style: context.text.labelSmall?.copyWith(
                                  color: Colors.grey.shade600,
                                  fontSize: 10.sp,
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    AppSizes.h(4),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: [
                        Text(
                          '${item.price.toStringAsFixed(2)} ${AppStrings.currencyLabel.tr(context)}${item.isMeasurable ? ' / ${item.sellingUnit}' : ''}',
                          style: context.text.titleSmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 12.sp,
                          ),
                        ),
                        Container(
                          width: 138,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(17.r),
                            border: Border.all(
                              color: Theme.of(
                                context,
                              ).dividerColor.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                tooltip: 'تقليل الكمية',
                                onPressed: () {
                                  if (item.quantity > 1) {
                                    cubit.updateQuantity(
                                      item.id,
                                      item.quantity - 1,
                                    );
                                  } else {
                                    cubit.removeItem(item.id);
                                  }
                                },
                                icon: Icon(
                                  CupertinoIcons.minus,
                                  size: 18.r,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  item.quantity.toString().replaceAll(
                                    RegExp(r'\.0$'),
                                    '',
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.text.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13.sp,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'زيادة الكمية',
                                onPressed: () => cubit.updateQuantity(
                                  item.id,
                                  item.quantity + 1,
                                ),
                                icon: Icon(
                                  CupertinoIcons.add,
                                  size: 18.r,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            AppSizes.w(3),
          ],
        ),
      ),
    );
  }
}
