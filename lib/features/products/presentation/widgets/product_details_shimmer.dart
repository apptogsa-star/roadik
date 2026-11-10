import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/widgets/custom_shimmer.dart';
import 'package:roadik/core/utils/app_sizes.dart';

class ProductDetailsShimmer extends StatelessWidget {
  const ProductDetailsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Slider Shimmer
          CustomShimmer.rectangular(height: 350.h),
          AppSizes.h(20),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title Shimmer
                CustomShimmer.rectangular(height: 24.h, width: 200.w),
                AppSizes.h(12),
                // Price Shimmer
                CustomShimmer.rectangular(height: 20.h, width: 100.w),
                AppSizes.h(24),
                // Description Title
                CustomShimmer.rectangular(height: 18.h, width: 150.w),
                AppSizes.h(12),
                // Description lines
                CustomShimmer.rectangular(height: 12.h, width: double.infinity),
                AppSizes.h(8),
                CustomShimmer.rectangular(height: 12.h, width: double.infinity),
                AppSizes.h(8),
                CustomShimmer.rectangular(height: 12.h, width: 250.w),
                AppSizes.h(32),
                // Buttons / Controls Shimmer
                Row(
                  children: [
                    Expanded(child: CustomShimmer.rectangular(height: 50.h)),
                    AppSizes.w(16),
                    CustomShimmer.circular(radius: 25.r),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
