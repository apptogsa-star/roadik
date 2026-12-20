import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import '../../domain/entities/home_vehicle_make.dart';
import 'home_vehicle_make_emblem.dart';
import '../utils/home_vehicle_make_assets.dart';
import 'explore_car_brand_logos.dart';

class HomeVehicleMakeCard extends StatelessWidget {
  const HomeVehicleMakeCard({
    super.key,
    required this.make,
    required this.onTap,
    this.maxLines = 1,
  });
  final HomeVehicleMake make;
  final VoidCallback onTap;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Semantics(
      button: true,
      label: make.name,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14.r),
          child: Ink(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: colors.isDark ? const Color(0xFF151924) : Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: colors.isDark
                    ? const Color(0xFF283044)
                    : Colors.black.withValues(alpha: 0.08),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ExcludeSemantics(
                  child: HomeVehicleMakeEmblem(
                    name: make.name,
                    imageUrl: make.imageUrl,
                    size: 48.r,
                    padding: 7.r,
                    assetPath: HomeVehicleMakeAssets.forSlug(make.slug),
                    fallbackEmblem: make.slug.toLowerCase() == 'bmw'
                        ? const BmwLogoEmblem()
                        : null,
                  ),
                ),
                SizedBox(height: 8.h),
                Flexible(
                  child: Text(
                    make.name,
                    maxLines: maxLines,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
