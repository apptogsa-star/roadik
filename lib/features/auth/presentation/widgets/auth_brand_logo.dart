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
        ClipRRect(
          borderRadius: BorderRadius.circular(10.r),
          child: Image.asset(
            'assets/images/roadik_official_logo.png',
            width: iconDim,
            height: iconDim,
            fit: BoxFit.cover,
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
