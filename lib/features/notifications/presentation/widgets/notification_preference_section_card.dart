import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';

class NotificationPreferenceSectionCard extends StatelessWidget {
  const NotificationPreferenceSectionCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.isDark,
    required this.children,
    super.key,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final bool isDark;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: isDark ? const Color(0xFF1B1F2A) : const Color(0xFFF9FAFC),
      borderRadius: BorderRadius.circular(16.r),
      border: Border.all(
        color: isDark
            ? const Color(0xFF2B3242)
            : Colors.grey.withValues(alpha: 0.15),
      ),
    ),
    padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 14.w),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: iconColor, size: 18.sp),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ),
          ],
        ),
        Divider(
          color: isDark
              ? const Color(0xFF2A3140)
              : Colors.grey.withValues(alpha: 0.15),
          height: 18.h,
        ),
        ...children,
      ],
    ),
  );
}

class NotificationPreferenceSwitchTile extends StatelessWidget {
  const NotificationPreferenceSwitchTile({
    required this.title,
    required this.value,
    required this.isDark,
    required this.onChanged,
    super.key,
  });

  final String title;
  final bool value;
  final bool isDark;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: 4.h),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
        ),
        Switch.adaptive(
          value: value,
          activeThumbColor: AppColors.roadikYellow,
          activeTrackColor: AppColors.roadikYellow.withValues(alpha: 0.4),
          onChanged: onChanged,
        ),
      ],
    ),
  );
}
