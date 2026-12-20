import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/map_filter_strings.dart';
import 'package:roadik/core/utils/app_colors.dart';

enum MapActiveFilter { category, region, area, nearby }

class MapActiveFilterChips extends StatelessWidget {
  const MapActiveFilterChips({
    super.key,
    this.category,
    this.region,
    this.area,
    this.radiusKm,
    required this.onRemove,
    required this.onClear,
  });
  final String? category;
  final String? region;
  final String? area;
  final double? radiusKm;
  final ValueChanged<MapActiveFilter> onRemove;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final labels = {
      if (category?.isNotEmpty == true) MapActiveFilter.category: category!,
      if (region?.isNotEmpty == true) MapActiveFilter.region: region!,
      if (area?.isNotEmpty == true) MapActiveFilter.area: area!,
      if (radiusKm != null)
        MapActiveFilter.nearby: MapFilterStrings.nearbyWithin
            .tr(context)
            .replaceAll('{radius}', radiusKm!.round().toString()),
    };
    if (labels.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: 6.h),
      child: LayoutBuilder(
        builder: (context, constraints) => Wrap(
          spacing: 6.w,
          runSpacing: 2.h,
          children: [
            for (final entry in labels.entries)
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                child: InputChip(
                  key: ValueKey('map-filter-chip-${entry.key.name}'),
                  label: Text(
                    entry.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  labelStyle: TextStyle(fontSize: 12.sp, color: c.textPrimary),
                  backgroundColor: c.surface,
                  side: BorderSide(color: c.border),
                  onDeleted: () => onRemove(entry.key),
                  deleteIcon: const Icon(Icons.close_rounded, size: 18),
                  deleteButtonTooltipMessage: MapFilterStrings.removeFilter.tr(
                    context,
                  ),
                ),
              ),
            TextButton(
              onPressed: onClear,
              child: Text(
                MapFilterStrings.clearAll.tr(context),
                style: TextStyle(fontSize: 12.sp, color: c.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
