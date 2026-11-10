import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/widgets/custom_shimmer.dart';

class ProductCardShimmer extends StatelessWidget {
  final double? width;
  final EdgeInsetsGeometry? margin;

  const ProductCardShimmer({
    super.key,
    this.width,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      margin: margin ?? EdgeInsets.only(left: 10.w, bottom: 8.h, top: 4.h),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withValues(alpha: 0.07),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomShimmer.rectangular(
            height: 140.h,
            width: double.infinity,
            shapeBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomShimmer.rectangular(height: 14.h, width: 100.w),
                AppSizes.h(6),
                Row(
                  children: [
                    CustomShimmer.circular(radius: 10.r),
                    AppSizes.w(8),
                    CustomShimmer.rectangular(height: 12.h, width: 60.w),
                  ],
                ),
                AppSizes.h(6),
                CustomShimmer.rectangular(height: 10.h, width: 80.w),
                AppSizes.h(12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomShimmer.rectangular(height: 14.h, width: 40.w),
                    CustomShimmer.circular(radius: 12.r),
                  ],
                ),
                AppSizes.h(6),
                CustomShimmer.rectangular(
                  height: 30.h,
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
