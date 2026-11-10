import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppDecorations {
  static BoxDecoration cardDecoration(BuildContext context) {
    final theme = Theme.of(context);
    return BoxDecoration(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(16.r),
      boxShadow: [
        BoxShadow(
          color: theme.shadowColor.withValues(alpha: 0.07),
          blurRadius: 10.r,
          offset: Offset(0, 4.h),
        ),
      ],
    );
  }

  static BorderRadius get cardRadius => BorderRadius.circular(16.r);
  
  static double get cardBlurRadius => 10.r;
}
