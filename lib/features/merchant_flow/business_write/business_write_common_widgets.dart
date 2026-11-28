import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';


InputDecoration buildFieldDeco({
  required BuildContext context,
  required String label,
  IconData? icon,
  String? hint,
  bool isDark = true,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    labelStyle: TextStyle(
      color: isDark ? Colors.white70 : Colors.black54,
      fontSize: 13.sp,
    ),
    hintStyle: TextStyle(
      color: isDark ? Colors.white30 : Colors.black26,
      fontSize: 12.sp,
    ),
    filled: true,
    fillColor: isDark ? const Color(0xFF141720) : const Color(0xFFF7F8FA),
    prefixIcon: icon != null
        ? Icon(
            icon,
            color: isDark ? Colors.white54 : Colors.black45,
            size: 18.sp,
          )
        : null,
    contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(
        color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade300,
      ),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(
        color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade300,
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: const BorderSide(color: AppColors.roadikYellow, width: 1.5),
    ),
  );
}
