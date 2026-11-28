import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';

class NotificationFilterPill extends StatelessWidget {
  const NotificationFilterPill({
    required this.filter,
    required this.label,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final String filter;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      key: Key('notification_filter_$filter'),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.roadikYellow
              : (isDark ? const Color(0xFF1E222D) : const Color(0xFFF0F2F5)),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected
                ? AppColors.roadikYellow
                : (isDark ? const Color(0xFF2C3242) : Colors.transparent),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.roadikYellow.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5.sp,
            fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
            color: isSelected
                ? Colors.black
                : (isDark ? Colors.white70 : Colors.black87),
          ),
        ),
      ),
    );
  }
}
