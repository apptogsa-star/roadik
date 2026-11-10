import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/widgets/custom_shimmer.dart';

class StoreCardShimmer extends StatelessWidget {
  const StoreCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 4.0.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 14.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              CustomShimmer.rectangular(
                height: 150.h,
                width: double.infinity,
                shapeBorder: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
                ),
              ),
              Positioned(
                bottom: -22.h,
                right: 14.w,
                child: CustomShimmer.circular(radius: 23.r),
              ),
            ],
          ),
          AppSizes.h(24),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomShimmer.rectangular(height: 16.h, width: 140.w),
                AppSizes.h(8),
                CustomShimmer.rectangular(height: 12.h, width: 100.w),
                AppSizes.h(8),
                CustomShimmer.rectangular(height: 10.h, width: double.infinity),
                AppSizes.h(6),
                CustomShimmer.rectangular(height: 10.h, width: 200.w),
                AppSizes.h(12),
                CustomShimmer.rectangular(
                  height: 33.h,
                  width: double.infinity,
                  shapeBorder: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
