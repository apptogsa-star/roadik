import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/my_orders/data/models/order_details.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';

class InvoiceActivityTimeline extends StatelessWidget {
  final InvoiceData order;

  const InvoiceActivityTimeline({super.key, required this.order});

  String _formatDate(String raw) {
    try {
      final dt = DateTime.parse(raw).toLocal();
      return '${dt.year}/${dt.month.toString().padLeft(2, '0')}/${dt.day.toString().padLeft(2, '0')}  ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Use real timeline from API if available, else fall back to status text
    final entries = order.timeline;
    if (entries.isEmpty) return const SizedBox.shrink();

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
          Text(
            AppStrings.orderLog.tr(context),
            style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16.h),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              final isLast = index == entries.length - 1;
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Timeline indicator column
                    SizedBox(
                      width: 24.w,
                      child: Column(
                        children: [
                          Container(
                            width: 12.r,
                            height: 12.r,
                            margin: EdgeInsets.only(top: 4.h),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: index == 0 ? AppColors.primary : Theme.of(context).dividerColor,
                              border: index == 0
                                  ? Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 3)
                                  : null,
                            ),
                          ),
                          if (!isLast)
                            Expanded(
                              child: Container(
                                width: 2.w,
                                color: Theme.of(context).dividerColor,
                                margin: EdgeInsets.symmetric(vertical: 4.h),
                              ),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: isLast ? 0 : 20.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _formatDate(entry.at),
                              style: context.text.labelSmall?.copyWith(
                                color: Theme.of(context).hintColor,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            if (entry.note.isNotEmpty)
                              Text(
                                entry.note,
                                style: context.text.bodySmall?.copyWith(
                                  color: Theme.of(context).hintColor,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
