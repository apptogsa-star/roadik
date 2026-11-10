import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/widgets/custom_shimmer.dart';
import 'package:roadik/core/utils/app_sizes.dart';

class CartShimmer extends StatelessWidget {
  const CartShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20.r),
      child: Column(
        children: [
          _buildStoreShimmer(),
          AppSizes.h(20),
          _buildStoreShimmer(),
        ],
      ),
    );
  }

  Widget _buildStoreShimmer() {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomShimmer.circular(radius: 16.r),
              AppSizes.w(12),
              CustomShimmer.rectangular(height: 14.h, width: 100.w),
            ],
          ),
          AppSizes.h(16),
          const Divider(),
          AppSizes.h(12),
          _buildItemShimmer(),
          AppSizes.h(12),
          _buildItemShimmer(),
        ],
      ),
    );
  }

  Widget _buildItemShimmer() {
    return Row(
      children: [
        CustomShimmer.rectangular(
          height: 60.h,
          width: 60.w,
          shapeBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        ),
        AppSizes.w(12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomShimmer.rectangular(height: 12.h, width: 120.w),
              AppSizes.h(8),
              CustomShimmer.rectangular(height: 10.h, width: 60.w),
            ],
          ),
        ),
      ],
    );
  }
}
