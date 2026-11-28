import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/explore/presentation/pages/explore_screen.dart';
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
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ExploreScreen(initialVehicleBrand: brand.nameEn),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16.r),
      child: SizedBox(
        width: 72.w,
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
                boxShadow: [
                  BoxShadow(
                    color: discColor.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipOval(
                child: Padding(
                  padding: EdgeInsets.all(11.r),
                  child:
                      brand.customEmblem ??
                      Image.asset(
                        brand.logoPath,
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
                      ),
                ),
              ),
            ),
            SizedBox(height: 7.h),
            Text(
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
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
