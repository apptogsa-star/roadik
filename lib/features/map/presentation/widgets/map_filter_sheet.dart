import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/custom_dropdown.dart';
import '../../data/map_filter_options.dart';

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

  List<String> _getAreasForGov(BuildContext context, String? gov) {
    final allLabel = AppStringsCatalog09.allDistricts.tr(context);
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
      'الإسكندرية' => ['سموحة', 'ستانلي', 'ميامي', 'المنشية', 'العجمي'],
      _ => <String>[],
    };
    return [allLabel, ...areas];
  }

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

  void _updateFilters(VoidCallback update) => setState(update);

  List<Widget> _buildFilterHeader(BuildContext context, RoadikThemeColors c) {
    final borderCol = c.border;
    final textCol = c.textPrimary;
    final textSubCol = c.textSecondary;
    return [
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
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStringsCatalog09.mapFilters.tr(context),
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
    ];
  }

  List<Widget> _buildLocationFilters(
    BuildContext context,
    RoadikThemeColors c,
  ) {
    final borderCol = c.border;
    final fieldBg = c.inputBg;
    final textCol = c.textPrimary;
    final textSubCol = c.textSecondary;
    return [
      TextField(
        controller: _searchController,
        textInputAction: TextInputAction.search,
        style: TextStyle(color: textCol),
        textAlign: TextAlign.start,
        decoration: InputDecoration(
          hintText: _t(AppStringsCatalog03.searchMapPlaces),
          hintStyle: TextStyle(color: c.textMuted),
          prefixIcon: Icon(Icons.search_rounded, color: c.textMuted),
          filled: true,
          fillColor: fieldBg,
          contentPadding: EdgeInsets.symmetric(
            vertical: 10.h,
            horizontal: 12.w,
          ),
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
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          AppStringsCatalog01.governorate.tr(context),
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
        hint: AppStringsCatalog01.selectGovernorate.tr(context),
        fillColor: fieldBg,
        borderColor: borderCol,
        borderRadius: BorderRadius.circular(8.r),
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
        isSearchable: true,
        searchHint: 'ابحث عن محافظة...',
        sheetTitle: AppStringsCatalog01.selectGovernorate.tr(context),
        roadikItems: MapFilterOptions.governorates
            .map((gov) => RoadikDropdownItem<String>(value: gov, label: gov))
            .toList(),
        onChanged: (val) {
          _updateFilters(() {
            _selectedGovernorate = val;
            _selectedArea = null;
          });
        },
      ),
      SizedBox(height: 14.h),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          AppStringsCatalog09.districtOrArea.tr(context),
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
        hint: AppStringsCatalog09.allDistricts.tr(context),
        enabled: _selectedGovernorate != null,
        fillColor: fieldBg,
        borderColor: borderCol,
        borderRadius: BorderRadius.circular(8.r),
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
        isSearchable: true,
        searchHint: 'ابحث عن منطقة أو حي...',
        sheetTitle: AppStringsCatalog09.districtOrArea.tr(context),
        roadikItems: _getAreasForGov(context, _selectedGovernorate)
            .map((area) => RoadikDropdownItem<String>(value: area, label: area))
            .toList(),
        onChanged: (val) {
          _updateFilters(() => _selectedArea = val);
        },
      ),
      SizedBox(height: 18.h),
    ];
  }

  List<Widget> _buildPopularFilters(BuildContext context, RoadikThemeColors c) {
    final borderCol = c.border;
    final fieldBg = c.inputBg;
    final textCol = c.textPrimary;
    return [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          AppStringsCatalog02.mostPopular.tr(context),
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
          itemCount: MapFilterOptions.popularFilters.length,
          separatorBuilder: (_, __) => SizedBox(width: 10.w),
          itemBuilder: (context, index) {
            final item = MapFilterOptions.popularFilters[index];
            final isSelected =
                _selectedPopular == item['title'] ||
                (MapFilterOptions.serviceToPopularMap[_selectedCategory] ==
                    item['title']);

            return GestureDetector(
              onTap: () {
                _updateFilters(() {
                  if (isSelected) {
                    _selectedPopular = null;
                    _selectedCategory = 'الكل';
                  } else {
                    _selectedPopular = item['title'];
                    _selectedCategory =
                        MapFilterOptions.popularToServiceMap[item['title']] ??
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
                    color: isSelected ? AppColors.roadikYellow : borderCol,
                    width: isSelected ? 2.0 : 1.0,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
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
                      Container(
                        height: 38.h,
                        color: fieldBg,
                        alignment: Alignment.center,
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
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
    ];
  }

  List<Widget> _buildServiceFilters(BuildContext context, RoadikThemeColors c) {
    final borderCol = c.border;
    final fieldBg = c.inputBg;
    final textCol = c.textPrimary;
    final isDark = c.isDark;
    return [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          AppStringsCatalog03.businessServices.tr(context),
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
          itemCount: MapFilterOptions.services.length,
          separatorBuilder: (_, __) => SizedBox(width: 10.w),
          itemBuilder: (context, index) {
            final s = MapFilterOptions.services[index];
            final isSelected =
                _selectedCategory == s['name'] ||
                (MapFilterOptions.popularToServiceMap[_selectedPopular] ==
                    s['name']);

            return GestureDetector(
              onTap: () {
                _updateFilters(() {
                  _selectedCategory = s['name'];
                  _selectedPopular =
                      MapFilterOptions.serviceToPopularMap[s['name']];
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 86.w,
                decoration: BoxDecoration(
                  color: fieldBg,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: isSelected ? AppColors.roadikYellow : borderCol,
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
                                errorBuilder: (_, __, ___) => Container(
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
                                        : (isDark
                                              ? Colors.white70
                                              : Colors.grey.shade700),
                                    size: 32.sp,
                                  ),
                                ),
                              ),
                      ),
                      Container(
                        height: 38.h,
                        color: fieldBg,
                        alignment: Alignment.center,
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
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
    ];
  }

  List<Widget> _buildNearbyFilter(BuildContext context, RoadikThemeColors c) {
    final borderCol = c.border;
    final fieldBg = c.inputBg;
    final textCol = c.textPrimary;
    final textSubCol = c.textSecondary;
    final isDark = c.isDark;
    return [
      GestureDetector(
        onTap: widget.hasUserLocation
            ? () => _updateFilters(() => _onlyNear = !_onlyNear)
            : null,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
          decoration: BoxDecoration(
            color: fieldBg,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: borderCol, width: 1.0),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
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
                    ? const Icon(Icons.check, size: 14, color: Colors.black)
                    : null,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStringsCatalog09.nearbyOnly.tr(context),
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
                          : AppStringsCatalog09
                                .determineLocationFirstForProximity
                                .tr(context),
                      textAlign: TextAlign.start,
                      style: TextStyle(fontSize: 10.5.sp, color: textSubCol),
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
          onChanged: (value) => _updateFilters(() => _nearbyRadiusKm = value),
        ),
      ],
      SizedBox(height: 16.h),
    ];
  }

  Widget _buildApplyButton(BuildContext context) => SafeArea(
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
                AppStringsCatalog06.applyFilters.tr(context),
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
  );

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        border: Border.all(color: c.border, width: 1.0),
      ),
      child: Column(
        children: [
          SizedBox(height: 10.h),
          ..._buildFilterHeader(context, c),
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
              children: [
                ..._buildLocationFilters(context, c),
                ..._buildPopularFilters(context, c),
                ..._buildServiceFilters(context, c),
                ..._buildNearbyFilter(context, c),
              ],
            ),
          ),
          _buildApplyButton(context),
        ],
      ),
    );
  }
}
