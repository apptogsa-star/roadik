import 'package:roadik/core/localization/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/my_orders/data/models/order_details.dart';

import '../../../../../../core/utils/app_strings.dart';

class InvoiceAddressCard extends StatelessWidget {
  final InvoiceData order;

  const InvoiceAddressCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
            children: [
              Icon(
                order.fulfillmentType == 'pickup' ? Icons.storefront_outlined : Icons.location_on_outlined, 
                color: AppColors.primary, 
                size: 20.r
              ),
              SizedBox(width: 8.w),
              Text(
                order.fulfillmentType == 'pickup' ? AppStrings.pickupBranch.tr(context) : AppStrings.deliveryAddress.tr(context),
                style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          if (order.fulfillmentType == 'pickup') ...[
            Text(
              order.shop.name,
              style: context.text.bodyLarge?.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
            SizedBox(height: 4.h),
            Text(
              order.shop.address ?? '',
              style: context.text.bodyMedium?.copyWith(height: 1.5),
            ),
          ] else ...[
            Text(
              order.address.fullAddress,
              style: context.text.bodyMedium?.copyWith(height: 1.5),
            ),
          ],
          if (order.fulfillmentType != 'pickup' && order.address.details != null && order.address.details!.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Text(
              '${AppStrings.deliveryNotes.tr(context)}: ${order.address.details}',
              style: context.text.bodySmall?.copyWith(color: Theme.of(context).hintColor),
            ),
          ],
        ],
      ),
    );
  }
}
