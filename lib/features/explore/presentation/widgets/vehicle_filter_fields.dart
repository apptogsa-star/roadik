import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/vehicle_filter_strings.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import '../controllers/vehicle_filter_controller.dart';
import 'vehicle_lookup_dropdown.dart';

class VehicleFilterFields extends StatefulWidget {
  const VehicleFilterFields({
    required this.controller,
    this.showAdditional = false,
    super.key,
  });

  final VehicleFilterController controller;
  final bool showAdditional;

  @override
  State<VehicleFilterFields> createState() => _VehicleFilterFieldsState();
}

class _VehicleFilterFieldsState extends State<VehicleFilterFields> {
  bool get _hasAdditionalSelection {
    final selection = widget.controller.selection;
    return selection.generation != null ||
        selection.generationId != null ||
        selection.trim != null ||
        selection.trimId != null;
  }

  late bool _expanded = widget.showAdditional || _hasAdditionalSelection;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.controller,
    builder: (context, _) {
      final state = widget.controller;
      final selected = state.selection;
      final c = AppColors.of(context);
      final accent = c.isDark ? AppColors.roadikYellow : AppColors.roadikRed;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VehicleLookupDropdown(
            field: 'make',
            title: VehicleFilterStrings.make,
            hint: AppStringsCatalog03.selectMake,
            value: selected.make,
            options: {for (final item in state.makes) item.slug: item.name},
            loading: state.isLoading(VehicleLookupStage.makes),
            onChanged: state.selectMake,
          ),
          SizedBox(height: 10.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: VehicleLookupDropdown(
                  field: 'model',
                  title: VehicleFilterStrings.model,
                  hint: AppStringsCatalog03.selectModel,
                  value: selected.model,
                  options: {
                    for (final item in state.models) item.slug: item.name,
                  },
                  enabled: selected.make != null,
                  loading: state.isLoading(VehicleLookupStage.models),
                  onChanged: state.selectModel,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: VehicleLookupDropdown(
                  field: 'year',
                  title: VehicleFilterStrings.year,
                  hint: AppStringsCatalog03.selectYear,
                  value: selected.year?.toString(),
                  options: {
                    for (final item in state.years) '${item.value}': item.label,
                  },
                  enabled: selected.model != null,
                  loading: state.isLoading(VehicleLookupStage.years),
                  onChanged: (key) => state.selectYear(int.tryParse(key ?? '')),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Material(
            color: c.isDark ? const Color(0xFF131722) : const Color(0xFFF9FAFB),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
              side: BorderSide(
                color: _expanded ? accent.withValues(alpha: 0.5) : c.border,
              ),
            ),
            child: Column(
              children: [
                ListTile(
                  key: const Key('vehicle_filter_more'),
                  dense: true,
                  title: Text(
                    VehicleFilterStrings.more.tr(context),
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    VehicleFilterStrings.optional.tr(context),
                    style: TextStyle(color: c.textMuted, fontSize: 10.5.sp),
                  ),
                  trailing: Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: accent,
                  ),
                  onTap: () => setState(() => _expanded = !_expanded),
                ),
                if (_expanded)
                  Padding(
                    padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 12.h),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: VehicleLookupDropdown(
                            field: 'generation',
                            title: VehicleFilterStrings.generation,
                            hint: AppStringsCatalog03.selectGeneration,
                            value: state.generationKey,
                            options: {
                              for (final item in state.generations)
                                item.id?.toString() ?? item.slug: item.name,
                            },
                            enabled: selected.model != null,
                            loading: state.isLoading(
                              VehicleLookupStage.generations,
                            ),
                            onChanged: state.selectGeneration,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: VehicleLookupDropdown(
                            field: 'trim',
                            title: VehicleFilterStrings.trim,
                            hint: AppStringsCatalog03.selectTrim,
                            value: state.trimKey,
                            options: {
                              for (final item in state.trims)
                                item.id?.toString() ?? item.slug: item.name,
                            },
                            enabled: selected.generation != null,
                            loading: state.isLoading(VehicleLookupStage.trims),
                            onChanged: state.selectTrim,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (state.hasError)
            Row(
              children: [
                Expanded(
                  child: Text(
                    VehicleFilterStrings.failed.tr(context),
                    style: TextStyle(color: c.textSecondary, fontSize: 11.sp),
                  ),
                ),
                TextButton(
                  onPressed: state.retry,
                  child: Text(VehicleFilterStrings.retry.tr(context)),
                ),
              ],
            ),
        ],
      );
    },
  );
}
