import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';

class SupportReplyComposer extends StatelessWidget {
  const SupportReplyComposer({
    super.key,
    required this.controller,
    required this.isReplying,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool isReplying;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF18181B) : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: const ValueKey('support-reply-input'),
              controller: controller,
              maxLines: 4,
              minLines: 1,
              style: TextStyle(
                fontSize: 12.5.sp,
                color: isDark ? Colors.white : Colors.black87,
              ),
              decoration: InputDecoration(
                hintText: 'اكتب ردك لفريق الدعم هنا...',
                hintStyle: TextStyle(fontSize: 12.sp, color: Colors.grey),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12.w,
                  vertical: 8.h,
                ),
                filled: true,
                fillColor: isDark
                    ? const Color(0xFF27272A)
                    : const Color(0xFFF4F4F5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20.r),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          SizedBox(
            width: 44.r,
            height: 44.r,
            child: ElevatedButton(
              key: const ValueKey('support-send-reply-btn'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.roadikYellow,
                foregroundColor: const Color(0xFF18181B),
                padding: EdgeInsets.zero,
                shape: const CircleBorder(),
                elevation: 0,
              ),
              onPressed: isReplying ? null : onSend,
              child: isReplying
                  ? SizedBox(
                      width: 18.r,
                      height: 18.r,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF18181B),
                      ),
                    )
                  : Icon(
                      Icons.send_rounded,
                      size: 18.sp,
                      color: const Color(0xFF18181B),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
