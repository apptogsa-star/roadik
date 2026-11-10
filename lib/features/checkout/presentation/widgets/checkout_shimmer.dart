import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

class CheckoutShimmer extends StatelessWidget {
  const CheckoutShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseColor = theme.dividerColor.withValues(alpha: 0.15);
    final highlightColor = theme.dividerColor.withValues(alpha: 0.05);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: ListView(
        padding: EdgeInsets.all(16.r),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _shimmerCard(context, fieldCount: 3), // Customer info
          SizedBox(height: 16.h),
          _shimmerCard(context, fieldCount: 1, isRow: true), // Fulfillment
          SizedBox(height: 16.h),
          _shimmerCard(context, fieldCount: 4), // Shipping
          SizedBox(height: 16.h),
          _shimmerCard(context, fieldCount: 2), // Payment
          SizedBox(height: 16.h),
          _shimmerCard(context, fieldCount: 3), // Summary
        ],
      ),
    );
  }

  Widget _shimmerCard(BuildContext context, {int fieldCount = 2, bool isRow = false}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
      ),
      padding: EdgeInsets.all(20.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card header
          Row(
            children: [
              Container(
                width: 36.r,
                height: 36.r,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              SizedBox(width: 12.w),
              Container(
                width: 100.w,
                height: 14.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6.r),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          if (isRow)
            Row(
              children: List.generate(2, (i) => Expanded(
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 4.w),
                  height: 70.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                ),
              )),
            )
          else
            ...List.generate(fieldCount, (i) => Padding(
              padding: EdgeInsets.only(bottom: i < fieldCount - 1 ? 14.h : 0),
              child: Container(
                width: double.infinity,
                height: 48.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            )),
        ],
      ),
    );
  }
}
