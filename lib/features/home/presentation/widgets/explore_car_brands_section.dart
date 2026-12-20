import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/home/data/models/car_brand_item.dart';
import 'package:roadik/features/home/presentation/widgets/explore_car_brand_logos.dart';
import 'package:roadik/features/home/presentation/widgets/explore_car_brand_tile.dart';
import '../../domain/entities/home_vehicle_make.dart';
import '../utils/home_vehicle_make_navigation.dart';
import '../../domain/repositories/home_vehicle_makes_repository.dart';

class ExploreCarBrandsSection extends StatelessWidget {
  const ExploreCarBrandsSection({super.key, this.makesRepository});
  final HomeVehicleMakesRepository? makesRepository;

  // Top Car Brands
  static final List<CarBrandItem> brands = [
    const CarBrandItem(
      id: 'mazda',
      nameAr: 'مازدا',
      nameEn: 'Mazda',
      logoPath: 'assets/images/brands/mazda.webp',
    ),
    CarBrandItem(
      id: 'bmw',
      nameAr: 'بي إم دبليو',
      nameEn: 'BMW',
      logoPath: '',
      customEmblem: const BmwLogoEmblem(),
    ),
    CarBrandItem(
      id: 'mercedes',
      nameAr: 'مرسيدس',
      nameEn: 'Mercedes-Benz',
      logoPath: 'assets/images/brands/mercedes.webp',
      customEmblem: const MercedesLogoEmblem(),
    ),
    const CarBrandItem(
      id: 'toyota',
      nameAr: 'تويوتا',
      nameEn: 'Toyota',
      logoPath: 'assets/images/brands/toyota.webp',
    ),
    CarBrandItem(
      id: 'peugeot',
      nameAr: 'بيجو',
      nameEn: 'Peugeot',
      logoPath: 'assets/images/brands/peugeot.webp',
      customEmblem: Center(
        child: Icon(Icons.pets_rounded, color: Colors.black87, size: 28.sp),
      ),
    ),
    CarBrandItem(
      id: 'mg',
      nameAr: 'إم جي',
      nameEn: 'MG',
      logoPath: 'assets/images/brands/mg.webp',
      customEmblem: Center(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black87, width: 2),
            borderRadius: BorderRadius.circular(6.r),
          ),
          child: Text(
            'MG',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w900,
              fontSize: 16.sp,
            ),
          ),
        ),
      ),
    ),
    const CarBrandItem(
      id: 'hyundai',
      nameAr: 'هيونداي',
      nameEn: 'Hyundai',
      logoPath: '',
    ),
    const CarBrandItem(
      id: 'kia',
      nameAr: 'كيا',
      nameEn: 'KIA',
      logoPath: 'assets/images/brands/kia.webp',
    ),
    const CarBrandItem(
      id: 'chevrolet',
      nameAr: 'شيفروليه',
      nameEn: 'Chevrolet',
      logoPath: 'assets/images/brands/chevrolet.webp',
    ),
    const CarBrandItem(
      id: 'nissan',
      nameAr: 'نيسان',
      nameEn: 'Nissan',
      logoPath: '',
    ),
    const CarBrandItem(
      id: 'mitsubishi',
      nameAr: 'ميتسوبيشي',
      nameEn: 'Mitsubishi',
      logoPath: 'assets/images/brands/mitsubishi.webp',
    ),
    CarBrandItem(
      id: 'audi',
      nameAr: 'أودي',
      nameEn: 'Audi',
      logoPath: '',
      customEmblem: const Center(
        child: Text(
          'AUDI',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
    ),
  ];

  // Secondary brand accent color from backend settings
  static Color get brandDiscColor => AppColors.secondary;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark
        ? AppColors.secondary
        : Theme.of(context).colorScheme.primary;
    return Padding(
      padding: EdgeInsets.only(top: 8.h, bottom: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header Row with Vertical Accent Bar + Chic Capsule Button (توسيع)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 4.w,
                        height: 16.h,
                        decoration: BoxDecoration(
                          color: accentColor,
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          '${AppStringsCatalog01.explore.tr(context)} ${AppStringsCatalog07.yourCar.tr(context)}',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                            color: accentColor,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),

                // Chic Capsule Button: توسيع
                Semantics(
                  button: true,
                  label: AppStringsCatalog07.viewAllBrands.tr(context),
                  child: GestureDetector(
                    onTap: () {
                      showHomeVehicleMakes(
                        context,
                        repository: makesRepository,
                        featured: [
                          for (final brand in brands)
                            HomeVehicleMake(
                              id: 0,
                              slug: brand.id == 'mercedes'
                                  ? 'mercedes-benz'
                                  : brand.id,
                              name:
                                  Localizations.localeOf(
                                        context,
                                      ).languageCode ==
                                      'ar'
                                  ? brand.nameAr
                                  : brand.nameEn,
                            ),
                        ],
                      );
                    },
                    child: ExcludeSemantics(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 9.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.4),
                            width: 1.0,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              AppStringsCatalog07.seeAll.tr(context),
                              style: TextStyle(
                                fontSize: 10.5.sp,
                                fontWeight: FontWeight.bold,
                                color: accentColor,
                              ),
                            ),
                            SizedBox(width: 5.w),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 13.sp,
                              color: accentColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),

          // 2. Horizontal Scrolling ListView.separated (يمين وشمال)
          SizedBox(
            height: 92.h,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: brands.length,
              separatorBuilder: (_, __) => SizedBox(width: 14.w),
              itemBuilder: (context, index) {
                final brand = brands[index];
                return ExploreCarBrandTile(
                  brand: brand,
                  discColor: brandDiscColor,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
