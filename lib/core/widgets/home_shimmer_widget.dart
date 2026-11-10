import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/widgets/custom_shimmer.dart';
import 'package:roadik/core/widgets/product_card_shimmer.dart';
import 'package:roadik/core/widgets/store_card_shimmer.dart';

class HomeShimmerWidget extends StatelessWidget {
  const HomeShimmerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ─── Banners Shimmer ──────────────────────────────────────
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: CustomShimmer.rectangular(
            height: 150.h,
            width: double.infinity,
            shapeBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(16.r)),
            ),
          ),
        ),

        AppSizes.h(16),

        // ─── Categories Shimmer ───────────────────────────────────
        SizedBox(
          height: 40.h,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            scrollDirection: Axis.horizontal,
            itemCount: 5,
            separatorBuilder: (_, __) => AppSizes.w(12),
            itemBuilder: (_, __) => CustomShimmer.rectangular(
                height: 34.h,
                width: 90.w,
                shapeBorder: RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(20.r)))),
          ),
        ),

        AppSizes.h(24),

        // ─── Promotion Banners Shimmer (added) ────────────────────
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: CustomShimmer.rectangular(
            height: 120.h,
            width: double.infinity,
            shapeBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(16.r)),
            ),
          ),
        ),

        AppSizes.h(24),

        // ─── Products Section Shimmer (Title + List) ─────────────
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: CustomShimmer.rectangular(height: 20.h, width: 140.w),
        ),
        AppSizes.h(12),
        SizedBox(
          height: 310.h,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            scrollDirection: Axis.horizontal,
            itemCount: 3,
            separatorBuilder: (_, __) => AppSizes.w(12),
            itemBuilder: (_, __) => ProductCardShimmer(width: 160.w, margin: EdgeInsets.zero),
          ),
        ),

        AppSizes.h(24),

        // ─── Stores Section Shimmer ────────────────────────────────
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
              childAspectRatio: 0.42,
            ),
            itemCount: 4,
            itemBuilder: (_, __) => const StoreCardShimmer(),
          ),
        ),
        AppSizes.h(30),
      ],
    );
  }
}
