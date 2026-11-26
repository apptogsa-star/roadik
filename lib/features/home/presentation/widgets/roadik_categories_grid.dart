import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import '../../../explore/presentation/pages/explore_screen.dart';
import 'package:roadik/features/main_screen/pages/main_screen.dart';

class RoadikCategoryItem {
  final String id;
  final String titleKey;
  final String descriptionKey;
  final String imagePath;
  final Color accentColor;

  const RoadikCategoryItem({
    required this.id,
    required this.titleKey,
    required this.descriptionKey,
    required this.imagePath,
    required this.accentColor,
  });
}

class RoadikCategoriesGrid extends StatelessWidget {
  const RoadikCategoriesGrid({super.key});

  static const List<RoadikCategoryItem> categories = [
    RoadikCategoryItem(
      id: 'maintenance-repair',
      titleKey: AppStrings.maintenanceAndRepair,
      descriptionKey: AppStrings.maintenanceRepairCategoryDesc,
      imagePath: 'assets/images/categories/cat_maintenance.webp',
      accentColor: AppColors.roadikYellow,
    ),
    RoadikCategoryItem(
      id: 'vehicles',
      titleKey: AppStrings.showroomsAndCars,
      descriptionKey: AppStrings.showroomsCarsCategoryDesc,
      imagePath: 'assets/images/categories/cat_vehicles.webp',
      accentColor: AppColors.roadikRed,
    ),
    RoadikCategoryItem(
      id: 'detailing-protection',
      titleKey: AppStrings.careAndDetailing,
      descriptionKey: AppStrings.careDetailingCategoryDesc,
      imagePath: 'assets/images/categories/cat_detailing.webp',
      accentColor: Color(0xFF00BCD4),
    ),
    RoadikCategoryItem(
      id: 'roadside-assistance',
      titleKey: AppStrings.roadsideAssistance,
      descriptionKey: AppStrings.roadAssistanceCategoryDesc,
      imagePath: 'assets/images/categories/cat_roadside.webp',
      accentColor: Color(0xFFFF5722),
    ),
    RoadikCategoryItem(
      id: 'products',
      titleKey: AppStrings.productsAndAccessories,
      descriptionKey: AppStrings.productsAccessoriesCategoryDesc,
      imagePath: 'assets/images/categories/cat_accessories.webp',
      accentColor: Color(0xFF9C27B0),
    ),
    RoadikCategoryItem(
      id: 'tires-batteries',
      titleKey: AppStrings.tiresAndBatteries,
      descriptionKey: AppStrings.tiresBatteriesCategoryDesc,
      imagePath: 'assets/images/categories/cat_tires_batteries.webp',
      accentColor: Color(0xFFFF9800),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header with Chic Vertical Accent Bar + Capsule Action Button
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 4.w,
                      height: 18.h,
                      decoration: BoxDecoration(
                        color: AppColors.roadikYellow,
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        AppStrings.servicesAndVehiclesCategories.tr(context),
                        style: TextStyle(
                          fontSize: 17.sp,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? Colors.white
                              : AppColors.textPrimaryLight,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),

              // Chic Capsule Button: تصفح الأعمال
              Semantics(
                button: true,
                label: AppStrings.browseBusinesses.tr(context),
                child: GestureDetector(
                  onTap: () {
                    final switcher = MainTabSwitcher.of(context);
                    if (switcher != null) {
                      switcher.switchToTab(1, focus: 'businesses');
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const ExploreScreen(initialFocus: 'businesses'),
                        ),
                      );
                    }
                  },
                  child: ExcludeSemantics(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 4.h,
                      ),

                      decoration: BoxDecoration(
                        color: AppColors.roadikYellow.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: AppColors.roadikYellow.withValues(alpha: 0.4),
                          width: 1.0,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            AppStrings.browseBusinesses.tr(context),
                            style: TextStyle(
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? AppColors.roadikYellow
                                  : AppColors.textPrimaryLight,
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Icon(
                            Directionality.of(context) == TextDirection.rtl
                                ? Icons.chevron_left_rounded
                                : Icons.chevron_right_rounded,
                            size: 14.sp,
                            color: isDark
                                ? AppColors.roadikYellow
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
          SizedBox(height: 10.h),

          // 2-Column Grid with Immersive Full-Bleed Photos
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: categories.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.05,
              crossAxisSpacing: 10.w,
              mainAxisSpacing: 10.h,
            ),
            itemBuilder: (context, index) {
              final cat = categories[index];
              return _buildCategoryCard(context, cat);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(BuildContext context, RoadikCategoryItem cat) {
    return InkWell(
      onTap: () {
        final switcher = MainTabSwitcher.of(context);
        if (switcher != null) {
          switcher.switchToTab(1, categorySlug: cat.id, focus: 'businesses');
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ExploreScreen(initialCategory: cat),
            ),
          );
        }
      },
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12), width: 1.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15.r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Photo Image
              Image.asset(
                cat.imagePath,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFF1B1E26),
                  child: Center(
                    child: Icon(
                      Icons.directions_car_rounded,
                      color: cat.accentColor,
                      size: 36.sp,
                    ),
                  ),
                ),
              ),

              // Gradient Overlay
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.35),
                        Colors.black.withValues(alpha: 0.92),
                      ],
                      stops: const [0.35, 0.65, 1.0],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),

              // Centered Bottom Title & Subtitle
              Positioned(
                left: 10.w,
                right: 10.w,
                bottom: 12.h,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      cat.titleKey.tr(context),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w900,
                        shadows: const [
                          Shadow(
                            color: Colors.black87,
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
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
