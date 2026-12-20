import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/map_filter_strings.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/custom_dropdown.dart';
import '../../domain/entities/map_location_catalog.dart';

class MapFilterLocationFields extends StatelessWidget {
  const MapFilterLocationFields({
    super.key,
    required this.catalog,
    required this.governorate,
    required this.area,
    required this.onGovernorateChanged,
    required this.onAreaChanged,
  });
  final MapLocationCatalog catalog;
  final String? governorate;
  final String? area;
  final ValueChanged<String?> onGovernorateChanged;
  final ValueChanged<String?> onAreaChanged;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final areas = catalog.citiesFor(governorate);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStringsCatalog01.governorate.tr(context),
          style: TextStyle(
            fontSize: 12.5.sp,
            color: c.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 6.h),
        CustomDropdown<String>(
          key: const ValueKey('map-governorate'),
          value: governorate,
          allowClear: true,
          hint: AppStringsCatalog01.selectGovernorate.tr(context),
          fillColor: c.inputBg,
          borderColor: c.border,
          borderRadius: BorderRadius.circular(8.r),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 14.w,
            vertical: 11.h,
          ),
          isSearchable: true,
          searchHint: MapFilterStrings.searchRegion.tr(context),
          sheetTitle: AppStringsCatalog01.selectGovernorate.tr(context),
          roadikItems: catalog.regions
              .map((r) => RoadikDropdownItem(value: r.name, label: r.name))
              .toList(),
          onChanged: onGovernorateChanged,
        ),
        SizedBox(height: 10.h),
        Text(
          AppStringsCatalog09.districtOrArea.tr(context),
          style: TextStyle(
            fontSize: 12.5.sp,
            color: c.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 6.h),
        CustomDropdown<String>(
          key: const ValueKey('map-city'),
          value: catalog.citySlug(governorate, area) ?? '',
          hint: AppStringsCatalog09.allDistricts.tr(context),
          enabled: governorate != null,
          fillColor: c.inputBg,
          borderColor: c.border,
          borderRadius: BorderRadius.circular(8.r),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 14.w,
            vertical: 11.h,
          ),
          isSearchable: true,
          searchHint: MapFilterStrings.searchArea.tr(context),
          sheetTitle: AppStringsCatalog09.districtOrArea.tr(context),
          roadikItems: [
            RoadikDropdownItem(
              value: '',
              label: AppStringsCatalog09.allDistricts.tr(context),
            ),
            ...areas.map(
              (a) => RoadikDropdownItem(value: a.slug, label: a.name),
            ),
          ],
          onChanged: (value) => onAreaChanged(value == '' ? null : value),
        ),
        SizedBox(height: 12.h),
      ],
    );
  }
}
