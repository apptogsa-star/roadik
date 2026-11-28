import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';

class ChatComposerBar extends StatelessWidget {
  const ChatComposerBar({
    super.key,
    required this.controller,
    required this.sending,
    required this.isDark,
    required this.onSend,
    required this.onChanged,
  });

  final TextEditingController controller;
  final bool sending;
  final bool isDark;
  final VoidCallback onSend;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final canSend = !sending && controller.text.trim().isNotEmpty;
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 8.h),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(
            color: colors.border.withValues(alpha: 0.6),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF161922)
                      : const Color(0xFFF4F5F7),
                  borderRadius: BorderRadius.circular(22.r),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF262C3A)
                        : const Color(0xFFE5E7EB),
                    width: 1,
                  ),
                ),
                child: TextField(
                  controller: controller,
                  maxLength: 2000,
                  minLines: 1,
                  maxLines: 5,
                  onChanged: onChanged,
                  onSubmitted: (_) => onSend(),
                  style: TextStyle(fontSize: 13.sp, color: colors.textPrimary),
                  decoration: InputDecoration(
                    hintText: AppStringsCatalog07.typeSellerMessageHint.tr(
                      context,
                    ),
                    hintStyle: TextStyle(
                      fontSize: 13.sp,
                      color: colors.textMuted,
                    ),
                    counterText: '',
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 10.h,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            SizedBox(
              height: 44.r,
              width: 44.r,
              child: FilledButton(
                onPressed: canSend ? onSend : null,
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.zero,
                  backgroundColor: canSend
                      ? (isDark ? AppColors.roadikYellow : AppColors.roadikRed)
                      : (isDark
                            ? const Color(0xFF27272A)
                            : const Color(0xFFE4E4E7)),
                  foregroundColor: isDark
                      ? const Color(0xFF18181B)
                      : Colors.white,
                  shape: const CircleBorder(),
                  elevation: 0,
                ),
                child: sending
                    ? SizedBox(
                        width: 18.r,
                        height: 18.r,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: isDark ? Colors.black : Colors.white,
                        ),
                      )
                    : Icon(
                        Icons.send_rounded,
                        color: canSend
                            ? (isDark ? const Color(0xFF18181B) : Colors.white)
                            : Colors.grey,
                        size: 19.sp,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
