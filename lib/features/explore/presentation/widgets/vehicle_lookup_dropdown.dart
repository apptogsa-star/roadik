import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/vehicle_filter_strings.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/custom_dropdown.dart';

class VehicleLookupDropdown extends StatelessWidget {
  const VehicleLookupDropdown({
    required this.field,
    required this.title,
    required this.hint,
    required this.value,
    required this.options,
    required this.onChanged,
    this.enabled = true,
    this.loading = false,
    super.key,
  });

  final String field;
  final String title;
  final String hint;
  final String? value;
  final Map<String, String> options;
  final ValueChanged<String?> onChanged;
  final bool enabled;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final accent = c.isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final selected = options.containsKey(value) ? value : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title.tr(context),
          style: TextStyle(
            fontSize: 11.5.sp,
            fontWeight: FontWeight.w600,
            color: c.textSecondary,
          ),
        ),
        SizedBox(height: 4.h),
        CustomDropdown<String>(
          key: Key('vehicle_filter_$field'),
          enabled: enabled && !loading && options.isNotEmpty,
          value: selected,
          hint: hint.tr(context),
          sheetTitle: hint.tr(context),
          fillColor: c.inputBg,
          borderColor: selected != null
              ? accent.withValues(alpha: 0.6)
              : c.border,
          borderRadius: BorderRadius.circular(12.r),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 14.w,
            vertical: 12.h,
          ),
          isSearchable: options.length > 6,
          roadikItems: [
            RoadikDropdownItem(
              value: '',
              label: AppStringsCatalog03.anyVehicleOption.tr(context),
            ),
            for (final entry in options.entries)
              RoadikDropdownItem(value: entry.key, label: entry.value),
          ],
          onChanged: (key) => onChanged(key?.isEmpty == true ? null : key),
        ),
        if (loading || (enabled && options.isEmpty))
          Padding(
            padding: EdgeInsets.only(top: 4.h),
            child: Text(
              (loading
                      ? VehicleFilterStrings.loading
                      : VehicleFilterStrings.empty)
                  .tr(context),
              style: TextStyle(fontSize: 10.sp, color: c.textMuted),
            ),
          ),
      ],
    );
  }
}
