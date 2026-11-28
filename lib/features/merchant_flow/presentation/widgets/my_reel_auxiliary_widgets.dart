import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';

class DemoReelMetric extends StatelessWidget {
  const DemoReelMetric({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${label.tr(context)} $value',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white54, size: 14.sp),
        SizedBox(width: 4.w),
        Text(
          '$value',
          style: TextStyle(color: Colors.white70, fontSize: 11.sp),
        ),
      ],
    ),
  );
}

class DemoNotice extends StatelessWidget {
  const DemoNotice({super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(Icons.science_outlined, color: AppColors.roadikYellow, size: 15.sp),
      SizedBox(width: 6.w),
      Text(
        AppStringsCatalog02.demoDataNotice.tr(context),
        style: TextStyle(color: Colors.white54, fontSize: 11.sp),
      ),
    ],
  );
}

class EmptyReels extends StatelessWidget {
  const EmptyReels({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: 48.h),
    child: Column(
      children: [
        Icon(Icons.video_library_outlined, size: 34.sp, color: Colors.white38),
        SizedBox(height: 10.h),
        Text(
          AppStringsCatalog02.noReelsForFilter.tr(context),
          style: const TextStyle(color: Colors.white70),
        ),
      ],
    ),
  );
}
