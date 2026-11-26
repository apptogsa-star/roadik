import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import '../../../explore/presentation/pages/explore_screen.dart';

class CarBrandItem {
  final String id;
  final String nameAr;
  final String nameEn;
  final String logoPath;
  final Widget? customEmblem;

  const CarBrandItem({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.logoPath,
    this.customEmblem,
  });
}

class ExploreCarBrandsSection extends StatelessWidget {
  const ExploreCarBrandsSection({super.key});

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
      logoPath: 'assets/images/brands/bmw.webp',
      customEmblem: const _BmwLogoEmblem(),
    ),
    CarBrandItem(
      id: 'mercedes',
      nameAr: 'مرسيدس',
      nameEn: 'Mercedes-Benz',
      logoPath: 'assets/images/brands/mercedes.webp',
      customEmblem: const _MercedesLogoEmblem(),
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
      logoPath: 'assets/images/brands/hyundai.webp',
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
      logoPath: 'assets/images/brands/nissan.webp',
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

  // Soft/Lighter yellow for modern elegant contrast
  static const Color brandDiscColor = Color(0xFFFDE047);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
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
                        height: 18.h,
                        decoration: BoxDecoration(
                          color: brandDiscColor,
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: AppStrings.explore.tr(context),
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white
                                      : AppColors.textPrimaryLight,
                                ),
                              ),
                              const TextSpan(text: ' '),
                              TextSpan(
                                text: AppStrings.yourCar.tr(context),
                                style: TextStyle(
                                  color: isDark
                                      ? brandDiscColor
                                      : AppColors.roadikRed,
                                ),
                              ),
                            ],
                          ),
                          style: TextStyle(
                            fontSize: 17.sp,
                            fontWeight: FontWeight.bold,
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
                  label: AppStrings.viewAllBrands.tr(context),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const ExploreScreen(initialFocus: 'businesses'),
                        ),
                      );
                    },
                    child: ExcludeSemantics(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 4.h,
                        ),

                        decoration: BoxDecoration(
                          color: brandDiscColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: brandDiscColor.withValues(alpha: 0.4),
                            width: 1.0,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              AppStrings.seeAll.tr(context),
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? brandDiscColor
                                    : AppColors.textPrimaryLight,
                              ),
                            ),
                            SizedBox(width: 5.w),
                            Icon(
                              Directionality.of(context) == TextDirection.rtl
                                  ? Icons.chevron_left_rounded
                                  : Icons.chevron_right_rounded,
                              size: 15.sp,
                              color: isDark
                                  ? brandDiscColor
                                  : AppColors.textPrimaryLight,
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
            height: 106.h,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: brands.length,
              separatorBuilder: (_, __) => SizedBox(width: 14.w),
              itemBuilder: (context, index) {
                final brand = brands[index];
                return _buildBrandItem(context, brand);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandItem(BuildContext context, CarBrandItem brand) {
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
            // Soft/Lighter Yellow Circular Disc
            Container(
              width: 62.r,
              height: 62.r,
              decoration: BoxDecoration(
                color: brandDiscColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: brandDiscColor.withValues(alpha: 0.25),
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
            // Localized Brand Label
            Text(
              Localizations.localeOf(context).languageCode == 'ar' ? brand.nameAr : brand.nameEn,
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

class _BmwLogoEmblem extends StatelessWidget {
  const _BmwLogoEmblem();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 38.r,
        height: 38.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black87, width: 2.5.r),
        ),
        child: ClipOval(
          child: Column(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Expanded(child: Container(color: const Color(0xFF0066B1))),
                    Expanded(child: Container(color: Colors.white)),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    Expanded(child: Container(color: Colors.white)),
                    Expanded(child: Container(color: const Color(0xFF0066B1))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MercedesLogoEmblem extends StatelessWidget {
  const _MercedesLogoEmblem();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 38.r,
        height: 38.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black87, width: 2.2.r),
        ),
        child: CustomPaint(
          painter: _MercedesStarPainter(),
        ),
      ),
    );
  }
}

class _MercedesStarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black87
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Top arm
    canvas.drawLine(center, Offset(center.dx, center.dy - radius), paint);
    // Bottom right arm (at 30 degrees from bottom)
    canvas.drawLine(
      center,
      Offset(center.dx + radius * 0.866, center.dy + radius * 0.5),
      paint,
    );
    // Bottom left arm (at 30 degrees from bottom)
    canvas.drawLine(
      center,
      Offset(center.dx - radius * 0.866, center.dy + radius * 0.5),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
