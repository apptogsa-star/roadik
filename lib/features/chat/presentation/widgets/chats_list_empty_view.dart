import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';

class ChatsListEmptyView extends StatelessWidget {
  const ChatsListEmptyView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
    required this.isDark,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(28.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68.r,
              height: 68.r,
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF141720)
                    : const Color(0xFFF1F5F9),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF262C3A)
                      : const Color(0xFFE2E8F0),
                  width: 1.5,
                ),
              ),
              child: Icon(
                icon,
                size: 30.r,
                color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
              ),
            ),
            SizedBox(height: 14.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 6.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5.sp,
                height: 1.45,
                color: isDark ? Colors.white60 : Colors.black54,
              ),
            ),
            if (action != null) ...[SizedBox(height: 16.h), action!],
          ],
        ),
      ),
    );
  }
}
