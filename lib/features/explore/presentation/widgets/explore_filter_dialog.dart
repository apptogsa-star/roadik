import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';

class ExploreFilterDialog extends StatefulWidget {
  final Function(Map<String, dynamic> filters)? onApplyFilters;

  const ExploreFilterDialog({super.key, this.onApplyFilters});

  static Future<void> show(BuildContext context, {Function(Map<String, dynamic>)? onApply}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ExploreFilterDialog(onApplyFilters: onApply),
    );
  }

  @override
  State<ExploreFilterDialog> createState() => _ExploreFilterDialogState();
}

class _ExploreFilterDialogState extends State<ExploreFilterDialog> {
  String _selectedCategory = 'الكل';
  String _selectedVehicleBrand = 'الكل';
  String _selectedCity = 'الكل';
  bool _nearMeOnly = false;

  final List<String> _categories = [
    'الكل',
    'معارض وسيارات',
    'صيانة وإصلاح',
    'مساعدة على الطريق',
    'عناية وتجميل',
    'إطارات وبطاريات',
    'منتجات وكماليات',
  ];

  final List<String> _brands = [
    'الكل',
    'تويوتا (Toyota)',
    'مرسيدس (Mercedes)',
    'بي إم دبليو (BMW)',
    'هيونداي (Hyundai)',
    'كيا (Kia)',
    'نيسان (Nissan)',
    'إم جي (MG)',
  ];

  final List<String> _cities = [
    'الكل',
    'القاهرة',
    'الجيزة',
    'الإسكندرية',
    'المنصورة',
    'طنطا',
    'الرياض',
    'جدة',
  ];

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final activeColor = c.isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final activeTextColor = c.isDark ? Colors.black : Colors.white;

    return Container(
      height: 0.78.sh,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        boxShadow: [
          BoxShadow(
            color: c.shadow,
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: EdgeInsets.only(top: 12.h, bottom: 8.h),
              width: 48.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ),
          // Title Bar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8.r),
                      decoration: BoxDecoration(
                        color: activeColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Icon(Icons.filter_list_rounded, color: activeColor),
                    ),
                    SizedBox(width: 10.w),
                    Text(
                      AppStringsCatalog09.filterSearchResults.tr(context),
                      style: context.text.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedCategory = 'الكل';
                      _selectedVehicleBrand = 'الكل';
                      _selectedCity = 'الكل';
                      _nearMeOnly = false;
                    });
                  },
                  child: Text(
                    AppStringsCatalog06.reset.tr(context),
                    style: TextStyle(
                      color: activeColor,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Filter Content
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              children: [
                // Category Section
                _buildSectionHeader(AppStringsCatalog09.sectionCategory.tr(context)),
                SizedBox(height: 8.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: _categories.map((cat) {
                    final isSelected = _selectedCategory == cat;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      selectedColor: activeColor,
                      backgroundColor: c.chipBg,
                      labelStyle: TextStyle(
                        color: isSelected ? activeTextColor : c.textSecondary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 12.sp,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20.r),
                        side: BorderSide(
                          color: isSelected ? activeColor : Colors.transparent,
                        ),
                      ),
                      onSelected: (val) {
                        setState(() => _selectedCategory = cat);
                      },
                    );
                  }).toList(),
                ),
                SizedBox(height: 18.h),

                // Vehicle Brand Section
                _buildSectionHeader(AppStringsCatalog09.carBrandExploreYourCar.tr(context)),
                SizedBox(height: 8.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: _brands.map((b) {
                    final isSelected = _selectedVehicleBrand == b;
                    return ChoiceChip(
                      label: Text(b),
                      selected: isSelected,
                      selectedColor: activeColor,
                      backgroundColor: c.chipBg,
                      labelStyle: TextStyle(
                        color: isSelected ? activeTextColor : c.textSecondary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 12.sp,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20.r),
                        side: BorderSide(
                          color: isSelected ? activeColor : Colors.transparent,
                        ),
                      ),
                      onSelected: (val) {
                        setState(() => _selectedVehicleBrand = b);
                      },
                    );
                  }).toList(),
                ),
                SizedBox(height: 18.h),

                // City / Region Section
                _buildSectionHeader(AppStringsCatalog09.cityOrGovernorate.tr(context)),
                SizedBox(height: 8.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: _cities.map((city) {
                    final isSelected = _selectedCity == city;
                    return ChoiceChip(
                      label: Text(city),
                      selected: isSelected,
                      selectedColor: activeColor,
                      backgroundColor: c.chipBg,
                      labelStyle: TextStyle(
                        color: isSelected ? activeTextColor : c.textSecondary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 12.sp,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20.r),
                        side: BorderSide(
                          color: isSelected ? activeColor : Colors.transparent,
                        ),
                      ),
                      onSelected: (val) {
                        setState(() => _selectedCity = city);
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          // Action Buttons
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: activeColor,
                  foregroundColor: activeTextColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  elevation: 2,
                ),
                onPressed: () {
                  widget.onApplyFilters?.call({
                    'category': _selectedCategory,
                    'brand': _selectedVehicleBrand,
                    'city': _selectedCity,
                    'near_me': _nearMeOnly,
                  });
                  Navigator.pop(context);
                },
                child: Text(
                  AppStringsCatalog06.applyFilters.tr(context),
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 13.sp,
        fontWeight: FontWeight.bold,
        color: AppColors.of(context).textSecondary,
      ),
    );
  }
}
