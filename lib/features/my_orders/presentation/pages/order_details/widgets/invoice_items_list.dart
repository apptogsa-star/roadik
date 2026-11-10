import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/my_orders/data/models/order_details.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';

class InvoiceItemsList extends StatelessWidget {
  final List<InvoiceItem> items;
  final String currency;

  const InvoiceItemsList({
    super.key,
    required this.items,
    this.currency = 'SAR',
  });

  @override
  Widget build(BuildContext context) {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.products.tr(context),
                style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                '${items.length} ${items.length == 1 ? AppStrings.productCountOne.tr(context) : AppStrings.productCountMultiple.tr(context)}',
                style: context.text.labelSmall?.copyWith(color: Theme.of(context).hintColor),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (context, index) => Divider(height: 24.h),
            itemBuilder: (context, index) {
              final item = items[index];
              return Row(
                children: [
                  // Product image
                  Container(
                    width: 68.r,
                    height: 68.r,
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: item.image != null && item.image!.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10.r),
                            child: Image.network(
                              item.image!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Icon(
                                Icons.image_outlined,
                                color: Theme.of(context).hintColor,
                                size: 30.r,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.image_outlined,
                            color: Theme.of(context).hintColor,
                            size: 30.r,
                          ),
                  ),
                  SizedBox(width: 12.w),
                  // Name & quantity
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: context.text.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          '${AppStrings.quantityLabel.tr(context)}: ${item.quantity}',
                          style: context.text.bodySmall?.copyWith(color: Theme.of(context).hintColor),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12.w),
                  // Price
                  Text(
                    '${item.price} $currency',
                    style: context.text.titleSmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
