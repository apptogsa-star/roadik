import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';

class SupportNoMatchingFilterState extends StatelessWidget {
  const SupportNoMatchingFilterState({
    super.key,
    required this.isDark,
    required this.onClear,
  });

  final bool isDark;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 32.h),
      margin: EdgeInsets.only(top: 8.h),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF18181B) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isDark ? const Color(0xFF27272A) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        children: [
          Icon(Icons.filter_list_off_rounded, size: 38.sp, color: Colors.grey),
          SizedBox(height: 10.h),
          Text(
            'لا توجد تذاكر تطابق هذه الحالة',
            style: TextStyle(
              fontSize: 13.sp,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
          ),
          SizedBox(height: 12.h),
          TextButton(
            onPressed: onClear,
            child: Text(
              'عرض جميع التذاكر',
              style: TextStyle(
                fontSize: 12.sp,
                color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
