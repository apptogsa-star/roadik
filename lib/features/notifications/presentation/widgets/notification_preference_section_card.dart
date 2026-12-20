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
      borderRadius: BorderRadius.circular(14.r),
      border: Border.all(
        color: isDark
            ? const Color(0xFF2B3242)
            : Colors.grey.withValues(alpha: 0.15),
      ),
    ),
    padding: EdgeInsets.symmetric(vertical: 9.h, horizontal: 12.w),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: iconColor, size: 16.sp),
            SizedBox(width: 7.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 12.5.sp,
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
          height: 12.h,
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
    this.enabled = true,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final bool enabled;
  final bool isDark;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : Colors.black87;
    return InkWell(
      onTap: enabled ? () => onChanged(!value) : null,
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 2.h),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                      color: enabled
                          ? textColor
                          : textColor.withValues(alpha: 0.45),
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    SizedBox(height: 1.5.h),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        height: 1.2,
                        color: isDark ? Colors.white54 : Colors.black54,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: 8.w),
            SizedBox(
              height: 30.h,
              child: Transform.scale(
                scale: 0.82,
                alignment: AlignmentDirectional.centerEnd,
                child: Switch.adaptive(
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  value: value,
                  activeThumbColor: isDark
                      ? AppColors.roadikYellow
                      : AppColors.roadikRed,
                  activeTrackColor:
                      (isDark ? AppColors.roadikYellow : AppColors.roadikRed)
                          .withValues(alpha: 0.4),
                  onChanged: enabled ? onChanged : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
