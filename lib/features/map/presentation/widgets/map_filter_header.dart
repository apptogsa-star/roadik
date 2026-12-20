import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';

class MapFilterHeader extends StatelessWidget {
  const MapFilterHeader({super.key});
  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final borderCol = c.border;
    final textCol = c.textPrimary;
    final textSubCol = c.textSecondary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 10.h),
        Center(
          child: Container(
            width: 38.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: c.borderLight,
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
        ),
        SizedBox(height: 8.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStringsCatalog09.mapFilters.tr(context),
                style: TextStyle(
                  fontSize: 16.5.sp,
                  fontWeight: FontWeight.bold,
                  color: textCol,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: EdgeInsets.all(6.r),
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: Icon(
                    Icons.close_rounded,
                    size: 20.sp,
                    color: textSubCol,
                  ),
                ),
              ),
            ],
          ),
        ),
        Divider(color: borderCol, height: 16),
      ],
    );
  }
}
