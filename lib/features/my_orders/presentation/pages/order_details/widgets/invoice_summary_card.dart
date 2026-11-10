import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/my_orders/data/models/order_details.dart';
import 'package:roadik/core/utils/status_helper.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';

class InvoiceSummaryCard extends StatelessWidget {
  final InvoiceData order;

  const InvoiceSummaryCard({super.key, required this.order});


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
          Text(
            AppStrings.paymentInfo.tr(context),
            style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16.h),
          _buildSummaryItem(
            context,
            label: AppStrings.paymentMethod.tr(context),
            value: order.paymentMethod.isNotEmpty ? order.paymentMethod : AppStrings.notSpecified.tr(context),
          ),
          SizedBox(height: 12.h),
          _buildSummaryItem(
            context,
            label: AppStrings.paymentStatus.tr(context),
            value: order.paymentStatus,
            valueColor: StatusHelper.getStatusColor(context, order.paymentStatus),
          ),
          SizedBox(height: 12.h),
          _buildSummaryItem(
            context,
            label: AppStrings.orderStatus.tr(context),
            value: order.statusLabel,
            valueColor: StatusHelper.getStatusColor(context, order.status),
          ),
          if (order.name != null && order.name!.isNotEmpty) ...[
            SizedBox(height: 12.h),
            _buildSummaryItem(context, label: AppStrings.customer.tr(context), value: order.name!),
          ],
          if (order.phone != null && order.phone!.isNotEmpty) ...[
            SizedBox(height: 12.h),
            _buildSummaryItem(context, label: AppStrings.phone.tr(context), value: order.phone!),
          ],
          if (order.email != null && order.email!.isNotEmpty) ...[
            SizedBox(height: 12.h),
            _buildSummaryItem(context, label: AppStrings.email.tr(context), value: order.email!),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryItem(
    BuildContext context, {
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110.w,
          child: Text(
            label,
            style: context.text.bodyMedium?.copyWith(
              color: Theme.of(context).hintColor,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: context.text.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }
}
