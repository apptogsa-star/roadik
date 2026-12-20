import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'custom_dropdown.dart';

class RoadikDropdownSheetItem<T> extends StatelessWidget {
  const RoadikDropdownSheetItem({
    super.key,
    required this.item,
    required this.isSelected,
  });
  final RoadikDropdownItem<T> item;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);
    return InkWell(
      onTap: item.enabled ? () => Navigator.of(context).pop(item.value) : null,
      borderRadius: BorderRadius.circular(10.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected
              ? primaryColor.withValues(alpha: isDark ? 0.14 : 0.08)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          children: [
            if (item.icon != null) ...[item.icon!, SizedBox(width: 10.w)],
            Expanded(
              child:
                  item.child ??
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected ? primaryColor : textPrimary,
                        ),
                      ),
                      if (item.subtitle != null &&
                          item.subtitle!.isNotEmpty) ...[
                        SizedBox(height: 2.h),
                        Text(
                          item.subtitle!,
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
            ),
            if (isSelected)
              Icon(Icons.check_circle_rounded, size: 20.sp, color: primaryColor)
            else
              Icon(
                Icons.circle_outlined,
                size: 18.sp,
                color: textSecondary.withValues(alpha: 0.3),
              ),
          ],
        ),
      ),
    );
  }
}
