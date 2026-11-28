import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';

class MerchantMetricCard extends StatelessWidget {
  const MerchantMetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: 106.h),
    padding: EdgeInsets.all(14.r),
    decoration: BoxDecoration(
      color: const Color(0xFF14171E),
      borderRadius: BorderRadius.circular(14.r),
      border: Border.all(color: const Color(0xFF262C3A)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.roadikYellow, size: 19.sp),
        SizedBox(height: 10.h),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 22.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 3.h),
        Text(
          title.tr(context),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: Colors.white60, fontSize: 10.5.sp),
        ),
      ],
    ),
  );
}

class MerchantReportSectionPanel extends StatelessWidget {
  const MerchantReportSectionPanel({
    super.key,
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(15.r),
    decoration: BoxDecoration(
      color: const Color(0xFF14171E),
      borderRadius: BorderRadius.circular(14.r),
      border: Border.all(color: const Color(0xFF262C3A)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 16.h),
        child,
      ],
    ),
  );
}

class MerchantReportSourceRow extends StatelessWidget {
  const MerchantReportSourceRow({
    super.key,
    required this.label,
    required this.count,
    required this.total,
  });

  final String label;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final fraction = total == 0 ? 0.0 : count / total;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label.tr(context),
                style: const TextStyle(color: Colors.white70),
              ),
            ),
            Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(5.r),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 6.h,
            backgroundColor: const Color(0xFF262C3A),
            color: AppColors.roadikYellow,
          ),
        ),
      ],
    );
  }
}

class MerchantReportStatusRow extends StatelessWidget {
  const MerchantReportStatusRow({
    super.key,
    required this.title,
    required this.count,
    required this.color,
  });

  final String title;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 8.r,
        height: 8.r,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      SizedBox(width: 8.w),
      Expanded(
        child: Text(
          title.tr(context),
          style: const TextStyle(color: Colors.white70),
        ),
      ),
      Text(
        '$count',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}
