import 'package:roadik/core/theme/app_theme.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/features/my_orders/data/models/order_model.dart';
import 'package:roadik/core/widgets/custom_network_image.dart';
import 'package:intl/intl.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/widgets/app_status_badge.dart';

class OrderCard extends StatelessWidget {
  final MyOrderData order;
  final VoidCallback onTap;
  final bool isPrevious;

  const OrderCard({
    super.key,
    required this.order,
    required this.onTap,
    this.isPrevious = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).shadowColor.withValues(alpha: 0.04),
              blurRadius: 12.r,
              offset: Offset(0, 6.h),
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
                  "#${order.orderNumber}",
                  style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                AppStatusBadge(status: order.orderStatus),
              ],
            ),
            AppSizes.h(12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoColumn(context, AppStrings.orderIDLabel.tr(context), order.id.toString()),
                _buildInfoColumn(context, AppStrings.payment.tr(context), order.paymentMethod, isEnd: true),
              ],
            ),
            AppSizes.h(12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoColumn(context, AppStrings.date.tr(context), _formatDate(order.date, context)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      AppStrings.total.tr(context),
                      style: context.text.labelSmall?.copyWith(color: Theme.of(context).hintColor),
                    ),
                    Text(
                      "${order.totalPrice} ${order.currency.isNotEmpty ? order.currency : AppStrings.currencyLabel.tr(context)}",
                      style: context.text.titleSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String dateStr, BuildContext context) {
    if (dateStr.isEmpty) return "";
    try {
      final dateTime = DateTime.parse(dateStr);
      final locale = Localizations.localeOf(context).languageCode;
      // تنسيق التاريخ والوقت بشكل عصري (مثل: 15 مايو 2024، 10:30 م)
      return DateFormat.yMMMd(locale).add_jm().format(dateTime);
    } catch (e) {
      return dateStr;
    }
  }

  Widget _buildInfoColumn(BuildContext context, String label, String value, {bool isEnd = false}) {
    return Column(
      crossAxisAlignment: isEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.text.labelSmall?.copyWith(color: Theme.of(context).hintColor),
        ),
        Text(
          value,
          style: context.text.bodySmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildProductWithCount(BuildContext context, String imageUrl, int quantity) {
    return Container(
      padding: EdgeInsets.only(right: 8.w),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: CustomNetworkImage(
              imageUrl: imageUrl,
              width: 40.r,
              height: 40.r,
              fit: BoxFit.cover,
            ),
          ),
          AppSizes.w(4),
          Text(
            "${quantity}x",
            style: context.text.labelSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
