import 'package:roadik/core/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OrderSuccessDetailRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final bool isBold;

  const OrderSuccessDetailRow({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18.r, color: theme.hintColor),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 10.sp,
                  color: theme.hintColor,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: isBold ? FontWeight.w900 : FontWeight.w500,
                  color: isBold ? AppColors.primary : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
