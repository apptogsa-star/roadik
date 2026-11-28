import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/core/utils/app_colors.dart';

class RoadikDrawerSectionHeader extends StatelessWidget {
  final String title;
  final bool isDark;

  const RoadikDrawerSectionHeader(this.title, this.isDark, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: 8.h, bottom: 4.h, right: 8.w, left: 8.w),
    child: Text(
      title,
      style: TextStyle(
        fontSize: 11.sp,
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.white38 : Colors.grey.shade500,
        letterSpacing: 0.5,
      ),
    ),
  );
}

class RoadikDrawerItem extends StatelessWidget {
  final FaIconData faIcon;
  final Color iconColor;
  final Color discBgColor;
  final String title;
  final String? trailingText;
  final bool isDark;
  final bool isRtl;
  final VoidCallback onTap;

  const RoadikDrawerItem({
    super.key,
    required this.faIcon,
    required this.iconColor,
    required this.discBgColor,
    required this.title,
    this.trailingText,
    required this.isDark,
    required this.isRtl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10.r),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
      child: Row(
        children: [
          Container(
            width: 32.r,
            height: 32.r,
            decoration: BoxDecoration(
              color: discBgColor,
              borderRadius: BorderRadius.circular(9.r),
              border: Border.all(
                color: iconColor.withValues(alpha: 0.25),
                width: 1,
              ),
            ),
            child: Center(
              child: FaIcon(faIcon, color: iconColor, size: 14.r),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize:
                    (title.length > 15 ||
                        (trailingText != null && title.length > 12))
                    ? 11.5.sp
                    : 12.5.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.of(context).textPrimary,
              ),
            ),
          ),
          if (trailingText != null)
            Container(
              margin: EdgeInsets.symmetric(horizontal: 4.w),
              padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF242833)
                    : AppColors.roadikRed.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(6.r),
                border: Border.all(
                  color: isDark
                      ? AppColors.roadikYellow.withValues(alpha: 0.3)
                      : AppColors.roadikRed.withValues(alpha: 0.25),
                  width: 0.8,
                ),
              ),
              child: Text(
                trailingText!,
                style: TextStyle(
                  fontSize: 10.sp,
                  color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          Icon(
            isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
            size: 16.sp,
            color: AppColors.of(context).textMuted,
          ),
        ],
      ),
    ),
  );
}

class RoadikDrawerSwitchTile extends StatelessWidget {
  final FaIconData faIcon;
  final Color iconColor;
  final Color discBgColor;
  final String title;
  final bool value;
  final Color activeColor;
  final bool isDark;
  final ValueChanged<bool> onChanged;

  const RoadikDrawerSwitchTile({
    super.key,
    required this.faIcon,
    required this.iconColor,
    required this.discBgColor,
    required this.title,
    required this.value,
    required this.activeColor,
    required this.isDark,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
    child: Row(
      children: [
        Container(
          width: 34.r,
          height: 34.r,
          decoration: BoxDecoration(
            color: discBgColor,
            borderRadius: BorderRadius.circular(9.r),
            border: Border.all(
              color: iconColor.withValues(alpha: 0.25),
              width: 1,
            ),
          ),
          child: Center(
            child: FaIcon(faIcon, color: iconColor, size: 15.r),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white : const Color(0xFF111827),
            ),
          ),
        ),
        Transform.scale(
          scale: 0.8,
          child: Switch(
            value: value,
            activeThumbColor: activeColor,
            activeTrackColor: activeColor.withValues(alpha: 0.4),
            onChanged: onChanged,
          ),
        ),
      ],
    ),
  );
}
