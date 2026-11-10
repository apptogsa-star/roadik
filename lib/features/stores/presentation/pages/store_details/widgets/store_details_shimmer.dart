import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/widgets/custom_shimmer.dart';

class StoreDetailsShimmer extends StatelessWidget {
  const StoreDetailsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Header Shimmer (Banner + Avatar) ───────────────────
          Stack(
            clipBehavior: Clip.none,
            children: [
              CustomShimmer.rectangular(
                height: 200.h,
                width: double.infinity,
              ),
              Positioned(
                bottom: -40.h,
                right: 20.w,
                child: CustomShimmer.circular(
                  radius: 40.r,
                ),
              ),
            ],
          ),

          AppSizes.h(50),

          // ─── Store Info Shimmer ────────────────────────────────
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomShimmer.rectangular(height: 24.h, width: 200.w),
                AppSizes.h(12),
                Row(
                  children: [
                    CustomShimmer.rectangular(height: 14.h, width: 80.w),
                    AppSizes.w(12),
                    CustomShimmer.rectangular(height: 14.h, width: 100.w),
                  ],
                ),
                AppSizes.h(16),
                CustomShimmer.rectangular(height: 14.h, width: double.infinity),
                AppSizes.h(8),
                CustomShimmer.rectangular(height: 14.h, width: double.infinity),
                AppSizes.h(8),
                CustomShimmer.rectangular(height: 14.h, width: 250.w),
              ],
            ),
          ),

          AppSizes.h(32),

          // ─── About Section Shimmer ─────────────────────────────
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                CustomShimmer.circular(radius: 30.r),
                AppSizes.w(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomShimmer.rectangular(height: 16.h, width: 120.w),
                      AppSizes.h(8),
                      CustomShimmer.rectangular(height: 12.h, width: double.infinity),
                    ],
                  ),
                ),
              ],
            ),
          ),

          AppSizes.h(32),

          // ─── Featured Products Shimmer ──────────────────────────
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: CustomShimmer.rectangular(height: 20.h, width: 140.w),
          ),
          AppSizes.h(12),
          SizedBox(
            height: 240.h,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              scrollDirection: Axis.horizontal,
              itemCount: 3,
              separatorBuilder: (_, __) => AppSizes.w(12),
              itemBuilder: (_, __) => _ProductCardShimmer(),
            ),
          ),

          AppSizes.h(32),

          // ─── All Products Shimmer (Grid) ────────────────────────
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: CustomShimmer.rectangular(height: 20.h, width: 120.w),
          ),
          AppSizes.h(12),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12.h,
                crossAxisSpacing: 12.w,
                childAspectRatio: 0.46,
              ),
              itemCount: 4,
              itemBuilder: (_, __) => _ProductCardShimmer(),
            ),
          ),
          AppSizes.h(50),
        ],
      ),
    );
  }
}

class _ProductCardShimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160.w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomShimmer.rectangular(
            height: 140.h,
            width: double.infinity,
            shapeBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(8.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomShimmer.rectangular(height: 12.h, width: 100.w),
                AppSizes.h(6),
                CustomShimmer.rectangular(height: 10.h, width: 60.w),
                AppSizes.h(12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomShimmer.rectangular(height: 14.h, width: 40.w),
                    CustomShimmer.circular(radius: 12.r),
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

