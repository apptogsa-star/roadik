import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import '../utils/home_vehicle_make_navigation.dart';
import '../utils/home_vehicle_make_assets.dart';
import 'package:roadik/features/home/data/models/car_brand_item.dart';

class ExploreCarBrandTile extends StatelessWidget {
  final CarBrandItem brand;
  final Color discColor;

  const ExploreCarBrandTile({
    super.key,
    required this.brand,
    required this.discColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final slug = brand.id == 'mercedes' ? 'mercedes-benz' : brand.id;
    final logoAsset = HomeVehicleMakeAssets.forSlug(slug);
    return InkWell(
      onTap: () {
        openHomeVehicleMake(
          context,
          brand.id == 'mercedes' ? 'mercedes-benz' : brand.id,
        );
      },
      borderRadius: BorderRadius.circular(16.r),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      child: SizedBox(
        width: 80.w,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 62.r,
              height: 62.r,
              decoration: BoxDecoration(
                color: discColor,
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: Padding(
                  padding: EdgeInsets.all(11.r),
                  child:
                      brand.customEmblem ??
                      (logoAsset == null
                          ? Center(
                              child: Text(
                                brand.nameEn.substring(0, 1),
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20.sp,
                                ),
                              ),
                            )
                          : Image.asset(
                              logoAsset,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Center(
                                child: Text(
                                  brand.nameEn.substring(0, 1),
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20.sp,
                                  ),
                                ),
                              ),
                            )),
                ),
              ),
            ),
            SizedBox(height: 7.h),
            SizedBox(
              height: 17.h,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  Localizations.localeOf(context).languageCode == 'ar'
                      ? brand.nameAr
                      : brand.nameEn,
                  style: TextStyle(
                    color: isDark ? Colors.white : AppColors.textPrimaryLight,
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
