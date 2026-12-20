import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/home/presentation/widgets/roadik_categories_grid.dart';
import 'package:roadik/features/main_screen/presentation/pages/main_screen.dart';

void showRoadikCategoriesModal(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final c = AppColors.of(ctx);
      final isArabic = Localizations.localeOf(ctx).languageCode == 'ar';
      final categories = RoadikCategoriesGrid.categories;

      return Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.85,
        ),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          border: Border.all(color: c.border, width: 1.0),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            SizedBox(height: 12.h),

            // Header: Title + Close Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 4.w,
                      height: 18.h,
                      decoration: BoxDecoration(
                        color: Theme.of(ctx).colorScheme.primary,
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      isArabic ? 'جميع الفئات والخدمات' : 'All Categories & Services',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: c.textPrimary,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    size: 20.sp,
                    color: Colors.white70,
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            SizedBox(height: 4.h),
            Text(
              isArabic
                  ? 'اختر الفئة لعرض الورش ومراكز الخدمة والريلز التابعة لها'
                  : 'Select a category to view matching businesses & reels',
              style: TextStyle(
                fontSize: 11.5.sp,
                color: c.textSecondary,
              ),
            ),
            Divider(color: c.border, height: 20),

            // Categories Grid
            Flexible(
              child: GridView.builder(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                itemCount: categories.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.25,
                  crossAxisSpacing: 10.w,
                  mainAxisSpacing: 10.h,
                ),
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final title = AppLocalizations.of(context)?.translate(cat.titleKey) ??
                      cat.titleKey;

                  return InkWell(
                    enableFeedback: false,
                    onTap: () {
                      Navigator.pop(ctx);
                      final switcher = MainTabSwitcher.of(context);
                      if (switcher != null) {
                        switcher.switchToTab(
                          1,
                          categorySlug: cat.id,
                          focus: 'businesses',
                        );
                      } else {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.categoryScreen,
                          arguments: {
                            'category_slug': cat.id,
                            'initialExploreFocus': 'businesses',
                          },
                        );
                      }
                    },
                    borderRadius: BorderRadius.circular(14.r),
                    child: Container(
                      decoration: BoxDecoration(
                        color: c.inputBg,
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: c.border,
                          width: 1.0,
                        ),
                      ),
                      padding: EdgeInsets.all(10.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 44.r,
                            height: 44.r,
                            decoration: BoxDecoration(
                              color: cat.accentColor.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                cat.imagePath,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Icon(
                                  Icons.category_rounded,
                                  color: cat.accentColor,
                                  size: 22.sp,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              color: c.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Bottom Action
            SizedBox(height: 12.h),
            SizedBox(
              width: double.infinity,
              height: 44.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      c.isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                  foregroundColor: c.isDark ? Colors.black : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  final switcher = MainTabSwitcher.of(context);
                  if (switcher != null) {
                    switcher.switchToTab(
                      1,
                      focus: 'all',
                      openFilters: true,
                    );
                  } else {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.categoryScreen,
                      arguments: {
                        'initialExploreFocus': 'all',
                        'openFilters': true,
                      },
                    );
                  }
                },
                child: Text(
                  isArabic ? 'تطبيق الفلاتر' : 'Apply Filters',
                  style: TextStyle(
                    color: c.isDark ? Colors.black : Colors.white,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
