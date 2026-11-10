import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';

class AuthBrandLogo extends StatelessWidget {
  final double? size;

  const AuthBrandLogo({super.key, this.size});

  @override
  Widget build(BuildContext context) {
    final double iconDim = size ?? 44.r;

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Official Roadik Yellow R Emblem Box
        Container(
          width: iconDim,
          height: iconDim,
          decoration: BoxDecoration(
            color: AppColors.roadikYellow,
            borderRadius: BorderRadius.circular(10.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Text(
              'R',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w900,
                fontSize: iconDim * 0.58,
                fontFamily: 'sans-serif',
              ),
            ),
          ),
        ),
        SizedBox(width: 10.w),

        // Bilingual Brand Wordmark (Yellow Roadik & روديك matching drawer)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'روديك',
              style: TextStyle(
                color: AppColors.roadikYellow,
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
                height: 1.1,
              ),
            ),
            Text(
              'Roadik',
              style: TextStyle(
                color: AppColors.roadikYellow,
                fontSize: 20.sp,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
                height: 1.1,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
