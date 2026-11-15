import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';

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

  final Map<String, List<String>> _areasByGov = {
    'القاهرة': [
      'كل المناطق',
      'التجمع الخامس',
      'المعادي',
      'مدينة نصر',
      'مصر الجديدة',
      'وسط البلد',
      'الشروق',
      'الرحاب',
    ],
    'الجيزة': [
      'كل المناطق',
      'الشيخ زايد',
      '6 أكتوبر',
      'الدقي',
      'المهندسين',
      'الهرم',
      'فيصل',
    ],
    'الإسكندرية': [
      'كل المناطق',
      'سموحة',
      'ستانلي',
      'ميامي',
      'المنشية',
      'العجمي',
    ],
  };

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

  final List<Map<String, dynamic>> _services = [
    {'name': 'الكل', 'image': null, 'icon': Icons.grid_view_rounded},
    {
      'name': 'الصيانة والإصلاح',
      'image': 'assets/images/categories/cat_maintenance.webp',
      'icon': Icons.build_rounded,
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
    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      decoration: BoxDecoration(
        color: const Color(0xFF11141A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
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
                color: Colors.white24,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ),
          SizedBox(height: 8.h),

          // Header Row: 'x' Close button on left, 'فلاتر الخريطة' on right (Screenshot 1)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: EdgeInsets.all(6.r),
                    decoration: const BoxDecoration(shape: BoxShape.circle),
                    child: Icon(
                      Icons.close_rounded,
                      size: 20.sp,
                      color: Colors.white70,
                    ),
                  ),
                ),
                Text(
                  'فلاتر الخريطة',
                  style: TextStyle(
                    fontSize: 16.5.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Color(0xFF202430), height: 16),

          // Scrollable Body
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
              children: [
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: _t(AppStrings.searchMapPlaces),
                    hintStyle: const TextStyle(color: Colors.white54),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: Colors.white60,
                    ),
                    filled: true,
                    fillColor: const Color(0xFF161922),
                    contentPadding: EdgeInsets.symmetric(vertical: 10.h),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: const BorderSide(color: Color(0xFF2C3242)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: BorderSide(color: AppColors.roadikYellow),
                    ),
                  ),
                ),
                SizedBox(height: 14.h),
                // 1. المحافظة (Screenshot 1)
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'المحافظة',
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(height: 6.h),
                Container(
                  height: 46.h,
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFF161922),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: const Color(0xFF2C3242),
                      width: 1.0,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: _selectedGovernorate,
                      dropdownColor: const Color(0xFF1A1E29),
                      hint: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Colors.white70,
                            size: 20.sp,
                          ),
                          Text(
                            'اختر المحافظة',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                      icon: const SizedBox.shrink(),
                      items: _governorates
                          .map(
                            (gov) => DropdownMenuItem(
                              value: gov,
                              alignment: Alignment.centerRight,
                              child: Text(
                                gov,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedGovernorate = val;
                          _selectedArea = null;
                        });
                      },
                    ),
                  ),
                ),
                SizedBox(height: 14.h),

                // 2. المنطقة (Screenshot 1)
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'المنطقة',
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(height: 6.h),
                Container(
                  height: 46.h,
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFF161922),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: const Color(0xFF2C3242),
                      width: 1.0,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: _selectedArea,
                      dropdownColor: const Color(0xFF1A1E29),
                      hint: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Colors.white70,
                            size: 20.sp,
                          ),
                          Text(
                            'كل المناطق',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                      icon: const SizedBox.shrink(),
                      items:
                          (_areasByGov[_selectedGovernorate] ?? ['كل المناطق'])
                              .map(
                                (area) => DropdownMenuItem(
                                  value: area,
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    area,
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged: _selectedGovernorate == null
                          ? null
                          : (val) {
                              setState(() => _selectedArea = val);
                            },
                    ),
                  ),
                ),
                SizedBox(height: 18.h),

                // 3. الأكثر شيوعًا (Screenshot 1)
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'الأكثر شيوعًا',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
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
                      final isSelected = _selectedPopular == item['title'];

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedPopular = null;
                            } else {
                              _selectedPopular = item['title'];
                              _selectedCategory = item['category'];
                            }
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 106.w,
                          decoration: BoxDecoration(
                            color: const Color(0xFF161922),
                            borderRadius: BorderRadius.circular(10.r),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.roadikYellow
                                  : const Color(0xFF2C3242),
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
                                      color: const Color(0xFF202636),
                                      child: Icon(
                                        item['icon'],
                                        color: Colors.white54,
                                        size: 28.sp,
                                      ),
                                    ),
                                  ),
                                ),
                                // Text Lower Half
                                Container(
                                  height: 38.h,
                                  color: const Color(0xFF161922),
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
                                          : Colors.white,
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
                  alignment: Alignment.centerRight,
                  child: Text(
                    'الخدمات',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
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
                      final isSelected = _selectedCategory == s['name'];

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedCategory = s['name'];
                            _selectedPopular = null;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 86.w,
                          decoration: BoxDecoration(
                            color: const Color(0xFF161922),
                            borderRadius: BorderRadius.circular(10.r),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.roadikYellow
                                  : const Color(0xFF2C3242),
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
                                                color: const Color(0xFF202636),
                                                child: Icon(
                                                  s['icon'],
                                                  color: Colors.white54,
                                                  size: 26.sp,
                                                ),
                                              ),
                                        )
                                      : Container(
                                          color: const Color(0xFF1C202C),
                                          child: Center(
                                            child: Icon(
                                              s['icon'],
                                              color: isSelected
                                                  ? AppColors.roadikYellow
                                                  : Colors.white70,
                                              size: 32.sp,
                                            ),
                                          ),
                                        ),
                                ),
                                Container(
                                  height: 38.h,
                                  color: const Color(0xFF161922),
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
                                          : Colors.white,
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
                      color: const Color(0xFF161922),
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(
                        color: const Color(0xFF2C3242),
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Checkbox on left
                        Container(
                          width: 20.r,
                          height: 20.r,
                          decoration: BoxDecoration(
                            color: _onlyNear
                                ? AppColors.roadikYellow
                                : Colors.white,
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
                        // Text on right
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'القريبة فقط',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 3.h),
                              Text(
                                widget.hasUserLocation
                                    ? 'إخفاء الأماكن الأبعد من ${_nearbyRadiusKm.round()} كم من موقعك.'
                                    : 'حدّد موقعك أولًا لتفعيل فلتر القرب.',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontSize: 10.5.sp,
                                  color: Colors.grey.shade400,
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
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.roadikYellow,
                    foregroundColor: Colors.black,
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
                    'تطبيق الفلاتر',
                    style: TextStyle(
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
