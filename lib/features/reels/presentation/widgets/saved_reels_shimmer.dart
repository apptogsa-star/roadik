import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/widgets/custom_shimmer.dart';

class SavedReelsShimmer extends StatelessWidget {
  const SavedReelsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return GridView.builder(
      padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 24.h),
      itemCount: 6,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10.w,
        mainAxisSpacing: 12.h,
        childAspectRatio: 0.62,
      ),
      itemBuilder: (_, _) => Container(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: c.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const CustomShimmer.rectangular(
              width: double.infinity,
              height: double.infinity,
            ),
            PositionedDirectional(
              start: 10.w,
              end: 10.w,
              bottom: 12.h,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4.r),
                    child: CustomShimmer.rectangular(
                      width: 110.w,
                      height: 11.h,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4.r),
                    child: CustomShimmer.rectangular(
                      width: 72.w,
                      height: 9.h,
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
