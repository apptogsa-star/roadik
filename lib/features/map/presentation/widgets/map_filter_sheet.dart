import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/custom_dropdown.dart';

class MapFilterResult {
  final String searchQuery;
  final String? governorate;
  final String? area;
  final String selectedCategory;
  final String? popularType;
  final bool onlyNear;
  final double nearbyRadiusKm;

  MapFilterResult({
    this.searchQuery = '',
    this.governorate,
    this.area,
    required this.selectedCategory,
    this.popularType,
    this.onlyNear = false,
    this.nearbyRadiusKm = 10,
  });
}

class MapFilterSheet extends StatefulWidget {
  final String initialCategory;
  final String initialSearchQuery;
  final String? initialGovernorate;
  final String? initialArea;
  final String? initialPopularType;
  final bool initialOnlyNear;
  final double initialNearbyRadiusKm;
  final bool hasUserLocation;
  final Function(MapFilterResult) onApply;

  const MapFilterSheet({
    super.key,
    this.initialCategory = 'الكل',
    this.initialSearchQuery = '',
    this.initialGovernorate,
    this.initialArea,
    this.initialPopularType,
    this.initialOnlyNear = false,
    this.initialNearbyRadiusKm = 10,
    this.hasUserLocation = false,
    required this.onApply,
  });

  static Future<void> show({
    required BuildContext context,
    String initialCategory = 'الكل',
    String initialSearchQuery = '',
    String? initialGovernorate,
    String? initialArea,
    String? initialPopularType,
    bool initialOnlyNear = false,
    double initialNearbyRadiusKm = 10,
    bool hasUserLocation = false,
    required Function(MapFilterResult) onApply,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MapFilterSheet(
        initialCategory: initialCategory,
        initialSearchQuery: initialSearchQuery,
        initialGovernorate: initialGovernorate,
        initialArea: initialArea,
        initialPopularType: initialPopularType,
        initialOnlyNear: initialOnlyNear,
        initialNearbyRadiusKm: initialNearbyRadiusKm,
        hasUserLocation: hasUserLocation,
        onApply: onApply,
      ),
    );
  }

  @override
  State<MapFilterSheet> createState() => _MapFilterSheetState();
}

class _MapFilterSheetState extends State<MapFilterSheet> {
  late String _selectedCategory;
  String? _selectedGovernorate;
  String? _selectedArea;
  String? _selectedPopular;
  bool _onlyNear = false;
  double _nearbyRadiusKm = 10;
  late final TextEditingController _searchController;

  String _t(String key) => AppLocalizations.of(context)?.translate(key) ?? key;

  final List<String> _governorates = [
    'القاهرة',
    'الجيزة',
    'الإسكندرية',
    'القليوبية',
    'الشرقية',
    'الدقهلية',
    'بورسعيد',
    'السويس',
  ];

  List<String> _getAreasForGov(BuildContext context, String? gov) {
    final allLabel = AppStrings.allDistricts.tr(context);
    final areas = switch (gov) {
      'القاهرة' => [
        'التجمع الخامس',
        'المعادي',
        'مدينة نصر',
        'مصر الجديدة',
        'وسط البلد',
        'الشروق',
        'الرحاب',
      ],
      'الجيزة' => [
        'الشيخ زايد',
        '6 أكتوبر',
        'الدقي',
        'المهندسين',
        'الهرم',
        'فيصل',
      ],
      'الإسكندرية' => [
        'سموحة',
        'ستانلي',
        'ميامي',
        'المنشية',
        'العجمي',
      ],
      _ => <String>[],
    };
    return [allLabel, ...areas];
  }

  final List<Map<String, dynamic>> _popularFilters = [
    {
      'title': 'معرض سيارات',
      'icon': Icons.directions_car_filled_rounded,
      'image': 'assets/images/categories/cat_vehicles.webp',
      'category': 'معرض سيارات',
    },
    {
      'title': 'ورشة ميكانيكا',
      'icon': Icons.build_rounded,
      'image': 'assets/images/categories/cat_maintenance.webp',
      'category': 'ورشة ميكانيكا',
    },
    {
      'title': 'ونش',
      'icon': Icons.local_shipping_rounded,
      'image': 'assets/images/categories/cat_roadside.webp',
      'category': 'ونش',
    },
    {
      'title': 'مركز تلميع وبوليش',
      'icon': Icons.auto_awesome_rounded,
      'image': 'assets/images/categories/cat_detailing.webp',
      'category': 'العناية والتجميل',
    },
  ];

  static const Map<String, String> _popularToServiceMap = {
    'معرض سيارات': 'معارض وسيارات',
    'ورشة ميكانيكا': 'الصيانة والإصلاح',
    'ونش': 'المساعدة على الطريق',
    'مركز تلميع وبوليش': 'العناية والتجميل',
  };

  static const Map<String, String> _serviceToPopularMap = {
    'معارض وسيارات': 'معرض سيارات',
    'الصيانة والإصلاح': 'ورشة ميكانيكا',
    'المساعدة على الطريق': 'ونش',
    'العناية والتجميل': 'مركز تلميع وبوليش',
  };

  final List<Map<String, dynamic>> _services = [
    {'name': 'الكل', 'image': null, 'icon': Icons.grid_view_rounded},
    {
      'name': 'الصيانة والإصلاح',
      'image': 'assets/images/categories/cat_maintenance.webp',
      'icon': Icons.build_rounded,
    },
    {
      'name': 'معارض وسيارات',
      'image': 'assets/images/categories/cat_vehicles.webp',
      'icon': Icons.directions_car_filled_rounded,
    },
    {
      'name': 'المساعدة على الطريق',
      'image': 'assets/images/categories/cat_roadside.webp',
      'icon': Icons.support_agent_rounded,
    },
    {
      'name': 'العناية والتجميل',
      'image': 'assets/images/categories/cat_detailing.webp',
      'icon': Icons.auto_awesome_rounded,
    },
    {
      'name': 'الإطارات والبطاريات',
      'image': 'assets/images/categories/cat_tires_batteries.webp',
      'icon': Icons.battery_charging_full_rounded,
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _selectedGovernorate = widget.initialGovernorate;
    _selectedArea = widget.initialArea;
    _selectedPopular = widget.initialPopularType;
    _onlyNear = widget.initialOnlyNear && widget.hasUserLocation;
    _nearbyRadiusKm = widget.initialNearbyRadiusKm.clamp(1, 50).toDouble();
    _searchController = TextEditingController(text: widget.initialSearchQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final cardBg = c.surface;
    final borderCol = c.border;
    final fieldBg = c.inputBg;
    final textCol = c.textPrimary;
    final textSubCol = c.textSecondary;
    final isDark = c.isDark;

    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        border: Border.all(color: borderCol, width: 1.0),
      ),
      child: Column(
        children: [
          // Drag Handle
          SizedBox(height: 10.h),
          Center(
            child: Container(
              width: 38.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: c.borderLight,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ),
          SizedBox(height: 8.h),

          // Header Row: Title on start (right in AR), 'x' Close button on end (left in AR)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.mapFilters.tr(context),
                  style: TextStyle(
                    fontSize: 16.5.sp,
                    fontWeight: FontWeight.bold,
                    color: textCol,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: EdgeInsets.all(6.r),
                    decoration: const BoxDecoration(shape: BoxShape.circle),
                    child: Icon(
                      Icons.close_rounded,
                      size: 20.sp,
                      color: textSubCol,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(color: borderCol, height: 16),

          // Scrollable Body
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
              children: [
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  style: TextStyle(color: textCol),
                  textAlign: TextAlign.start,
                  decoration: InputDecoration(
                    hintText: _t(AppStrings.searchMapPlaces),
                    hintStyle: TextStyle(color: c.textMuted),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: c.textMuted,
                    ),
                    filled: true,
                    fillColor: fieldBg,
                    contentPadding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 12.w),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: BorderSide(color: borderCol),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: BorderSide(color: AppColors.roadikYellow),
                    ),
                  ),
                ),
                SizedBox(height: 14.h),
                // 1. المحافظة
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    AppStrings.governorate.tr(context),
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      color: textSubCol,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(height: 6.h),
                CustomDropdown<String>(
                  value: _selectedGovernorate,
                  hint: AppStrings.selectGovernorate.tr(context),
                  fillColor: fieldBg,
                  borderColor: borderCol,
                  borderRadius: BorderRadius.circular(8.r),
                  contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
                  isSearchable: true,
                  searchHint: 'ابحث عن محافظة...',
                  sheetTitle: AppStrings.selectGovernorate.tr(context),
                  roadikItems: _governorates
                      .map((gov) => RoadikDropdownItem<String>(value: gov, label: gov))
                      .toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedGovernorate = val;
                      _selectedArea = null;
                    });
                  },
                ),
                SizedBox(height: 14.h),

                // 2. المنطقة
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    AppStrings.districtOrArea.tr(context),
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      color: textSubCol,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(height: 6.h),
                CustomDropdown<String>(
                  value: _selectedArea,
                  hint: AppStrings.allDistricts.tr(context),
                  enabled: _selectedGovernorate != null,
                  fillColor: fieldBg,
                  borderColor: borderCol,
                  borderRadius: BorderRadius.circular(8.r),
                  contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
                  isSearchable: true,
                  searchHint: 'ابحث عن منطقة أو حي...',
                  sheetTitle: AppStrings.districtOrArea.tr(context),
                  roadikItems: _getAreasForGov(context, _selectedGovernorate)
                      .map((area) => RoadikDropdownItem<String>(value: area, label: area))
                      .toList(),
                  onChanged: (val) {
                    setState(() => _selectedArea = val);
                  },
                ),
                SizedBox(height: 18.h),

                // 3. الأكثر شيوعًا
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    AppStrings.mostPopular.tr(context),
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      color: textCol,
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                SizedBox(
                  height: 112.h,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _popularFilters.length,
                    separatorBuilder: (_, __) => SizedBox(width: 10.w),
                    itemBuilder: (context, index) {
                      final item = _popularFilters[index];
                      final isSelected = _selectedPopular == item['title'] ||
                          (_serviceToPopularMap[_selectedCategory] ==
                              item['title']);

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedPopular = null;
                              _selectedCategory = 'الكل';
                            } else {
                              _selectedPopular = item['title'];
                              _selectedCategory =
                                  _popularToServiceMap[item['title']] ??
                                  item['category'];
                            }
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 106.w,
                          decoration: BoxDecoration(
                            color: fieldBg,
                            borderRadius: BorderRadius.circular(10.r),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.roadikYellow
                                  : borderCol,
                              width: isSelected ? 2.0 : 1.0,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(9.r),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Photo Upper Half
                                Expanded(
                                  child: Image.asset(
                                    item['image'],
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      color: c.surfaceSecondary,
                                      child: Icon(
                                        item['icon'],
                                        color: c.textMuted,
                                        size: 28.sp,
                                      ),
                                    ),
                                  ),
                                ),
                                // Text Lower Half
                                Container(
                                  height: 38.h,
                                  color: fieldBg,
                                  alignment: Alignment.center,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 4.w,
                                  ),
                                  child: Text(
                                    item['title'],
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: isSelected
                                          ? AppColors.roadikYellow
                                          : textCol,
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 20.h),

                // 4. الخدمات (Screenshot 1)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    AppStrings.businessServices.tr(context),
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      color: textCol,
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                SizedBox(
                  height: 112.h,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _services.length,
                    separatorBuilder: (_, __) => SizedBox(width: 10.w),
                    itemBuilder: (context, index) {
                      final s = _services[index];
                      final isSelected = _selectedCategory == s['name'] ||
                          (_popularToServiceMap[_selectedPopular] == s['name']);

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedCategory = s['name'];
                            _selectedPopular =
                                _serviceToPopularMap[s['name']];
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 86.w,
                          decoration: BoxDecoration(
                            color: fieldBg,
                            borderRadius: BorderRadius.circular(10.r),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.roadikYellow
                                  : borderCol,
                              width: isSelected ? 2.0 : 1.0,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(9.r),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: s['image'] != null
                                      ? Image.asset(
                                          s['image'],
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              Container(
                                                color: c.surfaceSecondary,
                                                child: Icon(
                                                  s['icon'],
                                                  color: c.textMuted,
                                                  size: 26.sp,
                                                ),
                                              ),
                                        )
                                      : Container(
                                          color: c.surfaceSecondary,
                                          child: Center(
                                            child: Icon(
                                              s['icon'],
                                              color: isSelected
                                                  ? AppColors.roadikYellow
                                                  : (isDark ? Colors.white70 : Colors.grey.shade700),
                                              size: 32.sp,
                                            ),
                                          ),
                                        ),
                                ),
                                Container(
                                  height: 38.h,
                                  color: fieldBg,
                                  alignment: Alignment.center,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 4.w,
                                  ),
                                  child: Text(
                                    s['name'],
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    style: TextStyle(
                                      color: isSelected
                                          ? AppColors.roadikYellow
                                          : textCol,
                                      fontSize: 10.5.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 20.h),

                // 5. القريبة فقط (Screenshot 1)
                GestureDetector(
                  onTap: widget.hasUserLocation
                      ? () => setState(() => _onlyNear = !_onlyNear)
                      : null,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 14.h,
                    ),
                    decoration: BoxDecoration(
                      color: fieldBg,
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(
                        color: borderCol,
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Checkbox
                        Container(
                          width: 20.r,
                          height: 20.r,
                          decoration: BoxDecoration(
                            color: _onlyNear
                                ? AppColors.roadikYellow
                                : (isDark ? Colors.transparent : Colors.white),
                            borderRadius: BorderRadius.circular(4.r),
                            border: Border.all(
                              color: _onlyNear
                                  ? AppColors.roadikYellow
                                  : Colors.grey.shade400,
                              width: 1.5,
                            ),
                          ),
                          child: _onlyNear
                              ? const Icon(
                                  Icons.check,
                                  size: 14,
                                  color: Colors.black,
                                )
                              : null,
                        ),
                        SizedBox(width: 12.w),
                        // Text on start
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.nearbyOnly.tr(context),
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.bold,
                                  color: textCol,
                                ),
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                widget.hasUserLocation
                                    ? 'إخفاء الأماكن الأبعد من ${_nearbyRadiusKm.round()} كم من موقعك.'
                                    : AppStrings.determineLocationFirstForProximity.tr(context),
                                textAlign: TextAlign.start,
                                style: TextStyle(
                                  fontSize: 10.5.sp,
                                  color: textSubCol,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (widget.hasUserLocation && _onlyNear) ...[
                  SizedBox(height: 8.h),
                  Slider(
                    value: _nearbyRadiusKm,
                    min: 1,
                    max: 50,
                    divisions: 49,
                    label: '${_nearbyRadiusKm.round()} كم',
                    activeColor: AppColors.roadikYellow,
                    onChanged: (value) =>
                        setState(() => _nearbyRadiusKm = value),
                  ),
                ],
                SizedBox(height: 16.h),
              ],
            ),
          ),

          // Bottom Yellow Button: تطبيق الفلاتر (Screenshot 1)
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: SizedBox(
                width: double.infinity,
                height: 48.h,
                child: Builder(
                  builder: (context) {
                    final isDark = Theme.of(context).brightness == Brightness.dark;
                    final btnBg = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
                    final btnFg = isDark ? Colors.black : Colors.white;
                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: btnBg,
                        foregroundColor: btnFg,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () {
                        widget.onApply(
                          MapFilterResult(
                            governorate: _selectedGovernorate,
                            area: _selectedArea,
                            selectedCategory: _selectedCategory,
                            popularType: _selectedPopular,
                            onlyNear: _onlyNear,
                            nearbyRadiusKm: _nearbyRadiusKm,
                            searchQuery: _searchController.text.trim(),
                          ),
                        );
                        Navigator.pop(context);
                      },
                      child: Text(
                        AppStrings.applyFilters.tr(context),
                        style: TextStyle(
                          fontSize: 14.5.sp,
                          fontWeight: FontWeight.w900,
                          color: btnFg,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
