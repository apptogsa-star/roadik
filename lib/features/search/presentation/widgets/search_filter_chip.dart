import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';

class SearchFilterChip extends StatelessWidget {
  const SearchFilterChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.theme,
  });

  final String label;
  final bool isSelected;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: 12.w),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: isSelected ? AppColors.primary : theme.cardColor,
      borderRadius: BorderRadius.circular(12.r),
      border: Border.all(
        color: isSelected
            ? AppColors.primary
            : theme.dividerColor.withValues(alpha: 0.1),
      ),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: isSelected ? Colors.white : theme.textTheme.bodySmall?.color,
        fontSize: 10.sp,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    ),
  );
}
