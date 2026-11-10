import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/features/my_orders/data/models/order_details.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/status_helper.dart';

class OrderDetailsHeader extends StatelessWidget {
  final InvoiceData order;

  const OrderDetailsHeader({super.key, required this.order});

  void _copyOrderNumber(BuildContext context) {
    Clipboard.setData(ClipboardData(text: order.refNo));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppStrings.orderNumberCopied.tr(context)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // If order is pending, we could show a thank you message, but for consistency we keep it clean.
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.orderNumberPrefix.tr(context),
                    style: context.text.labelMedium?.copyWith(color: Theme.of(context).hintColor),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Text(
                        order.refNo,
                        style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: 8.w),
                      InkWell(
                        onTap: () => _copyOrderNumber(context),
                        borderRadius: BorderRadius.circular(4.r),
                        child: Padding(
                          padding: EdgeInsets.all(4.r),
                          child: Icon(Icons.copy, size: 16.r, color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: StatusHelper.getStatusBgColor(context, order.status),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  order.statusLabel,
                  style: context.text.labelSmall?.copyWith(
                    color: StatusHelper.getStatusColor(context, order.status),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          AppSizes.h(12),
          Row(
            children: [
              Icon(Icons.calendar_today_outlined, size: 16.r, color: Theme.of(context).hintColor),
              AppSizes.w(6),
              Text(
                order.date,
                style: context.text.bodyMedium?.copyWith(color: Theme.of(context).hintColor),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
