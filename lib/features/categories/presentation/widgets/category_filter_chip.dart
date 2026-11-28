import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';

class CategoryFilterChip extends StatelessWidget {
  const CategoryFilterChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.theme,
    this.isSmall = false,
  });

  final String label;
  final bool isSelected;
  final ThemeData theme;
  final bool isSmall;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: isSmall ? 10 : 14, vertical: 5),
    decoration: BoxDecoration(
      color: isSelected ? AppColors.primary : theme.cardColor,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(
        color: isSelected ? AppColors.primary : theme.dividerColor,
      ),
    ),
    child: Center(
      child: Text(
        label,
        style: theme.textTheme.titleSmall?.copyWith(
          color: isSelected ? Colors.white : Colors.grey.shade700,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: isSmall ? 10.sp : 12.sp,
        ),
      ),
    ),
  );
}
