import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/widgets/custom_shimmer.dart';

class StoreGridCardShimmer extends StatelessWidget {
  const StoreGridCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 4.0),
      child: Container(
        height: 320.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 12.r,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomShimmer.rectangular(
              height: 180.h,
              width: double.infinity,
              shapeBorder: RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomShimmer.rectangular(height: 16.h, width: 120.w),
                      CustomShimmer.rectangular(height: 14.h, width: 40.w),
                    ],
                  ),
                  AppSizes.h(12),
                  CustomShimmer.rectangular(height: 12.h, width: double.infinity),
                  AppSizes.h(8),
                  CustomShimmer.rectangular(height: 12.h, width: 200.w),
                  AppSizes.h(16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: CustomShimmer.rectangular(
                      height: 24.h,
                      width: 80.w,
                      shapeBorder: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                    ),
                  ),
                  AppSizes.h(12),
                  CustomShimmer.rectangular(
                    height: 34.h,
                    width: double.infinity,
                    shapeBorder: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
