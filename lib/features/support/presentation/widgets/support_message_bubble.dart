import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/core/utils/app_colors.dart';

class SupportMessageBubble extends StatelessWidget {
  const SupportMessageBubble({
    super.key,
    required this.isUser,
    required this.authorName,
    required this.body,
    required this.date,
    required this.isDark,
    this.isInitialPost = false,
  });

  final bool isUser;
  final String authorName;
  final String body;
  final DateTime? date;
  final bool isDark;
  final bool isInitialPost;

  @override
  Widget build(BuildContext context) {
    final bubbleColor = isUser
        ? (isDark ? const Color(0xFF27272A) : const Color(0xFFF4F4F5))
        : (isDark ? const Color(0xFF1E293B) : const Color(0xFFEFF6FF));
    final borderColor = isUser
        ? (isDark ? const Color(0xFF3F3F46) : const Color(0xFFE4E4E7))
        : (isDark ? const Color(0xFF334155) : const Color(0xFFBFDBFE));

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: 0.85.sw),
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FaIcon(
                  isUser
                      ? FontAwesomeIcons.solidUser
                      : FontAwesomeIcons.headset,
                  size: 11.sp,
                  color: isUser
                      ? (isDark ? AppColors.roadikYellow : Colors.grey.shade700)
                      : const Color(0xFF3B82F6),
                ),
                SizedBox(width: 6.w),
                Text(
                  authorName,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    color: isUser
                        ? (isDark ? Colors.white : Colors.black87)
                        : const Color(0xFF3B82F6),
                  ),
                ),
                if (isInitialPost) ...[
                  SizedBox(width: 6.w),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 5.w,
                      vertical: 1.h,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.black26 : Colors.white,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: Text(
                      'الطلب الأصلي',
                      style: TextStyle(fontSize: 9.sp, color: Colors.grey),
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: 6.h),
            SelectableText(
              body,
              style: TextStyle(
                fontSize: 12.5.sp,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.9)
                    : Colors.black87,
                height: 1.4,
              ),
            ),
            if (date != null) ...[
              SizedBox(height: 6.h),
              Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  '${date!.year}-${date!.month.toString().padLeft(2, '0')}-${date!.day.toString().padLeft(2, '0')} ${date!.hour.toString().padLeft(2, '0')}:${date!.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    fontSize: 9.5.sp,
                    color: isDark ? Colors.white38 : Colors.black38,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
