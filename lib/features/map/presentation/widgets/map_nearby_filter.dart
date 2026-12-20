import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/map_filter_strings.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';

class MapNearbyFilter extends StatefulWidget {
  const MapNearbyFilter({
    super.key,
    required this.enabled,
    required this.radiusKm,
    required this.hasLocation,
    required this.onChanged,
    required this.onRadiusChanged,
    required this.onLoadingChanged,
    this.requestLocation,
  });
  final bool enabled;
  final double radiusKm;
  final bool hasLocation;
  final Future<bool> Function()? requestLocation;
  final ValueChanged<bool> onChanged;
  final ValueChanged<double> onRadiusChanged;
  final ValueChanged<bool> onLoadingChanged;

  @override
  State<MapNearbyFilter> createState() => _MapNearbyFilterState();
}

class _MapNearbyFilterState extends State<MapNearbyFilter> {
  bool _loading = false;
  bool _acquiredLocation = false;
  bool _failed = false;

  Future<void> _toggle() async {
    if (_loading) return;
    if (widget.enabled) {
      widget.onChanged(false);
      return;
    }
    if (widget.hasLocation || _acquiredLocation) {
      widget.onChanged(true);
      return;
    }
    setState(() {
      _loading = true;
      _failed = false;
    });
    widget.onLoadingChanged(true);
    var located = false;
    try {
      located = await widget.requestLocation?.call() ?? false;
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _loading = false;
      _acquiredLocation = located;
      _failed = !located;
    });
    widget.onLoadingChanged(false);
    if (located) widget.onChanged(true);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final accent = c.isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final radius = widget.radiusKm.round().toString();
    final hint =
        (_loading
                ? MapFilterStrings.locating
                : (widget.hasLocation || _acquiredLocation
                      ? MapFilterStrings.nearRadius
                      : MapFilterStrings.requestLocation))
            .tr(context)
            .replaceAll('{radius}', radius);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          checked: widget.enabled,
          enabled: !_loading,
          child: InkWell(
            key: const ValueKey('map-nearby-toggle'),
            onTap: _loading ? null : _toggle,
            borderRadius: BorderRadius.circular(10.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: c.inputBg,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: c.border),
              ),
              child: Row(
                children: [
                  if (_loading)
                    SizedBox(
                      width: 20.r,
                      height: 20.r,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: accent,
                      ),
                    )
                  else
                    Container(
                      width: 20.r,
                      height: 20.r,
                      decoration: BoxDecoration(
                        color: widget.enabled ? accent : Colors.transparent,
                        borderRadius: BorderRadius.circular(4.r),
                        border: Border.all(
                          color: widget.enabled ? accent : c.textMuted,
                          width: 1.5,
                        ),
                      ),
                      child: widget.enabled
                          ? Icon(
                              Icons.check,
                              size: 14,
                              color: c.isDark ? Colors.black : Colors.white,
                            )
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
                            color: c.textPrimary,
                          ),
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          hint,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_failed)
          Padding(
            padding: EdgeInsets.only(top: 8.h),
            child: Text(
              MapFilterStrings.locationUnavailable.tr(context),
              key: const ValueKey('map-nearby-error'),
              style: TextStyle(color: c.textSecondary, fontSize: 12.sp),
            ),
          ),
        if (widget.enabled)
          Slider(
            key: const ValueKey('map-nearby-radius'),
            value: widget.radiusKm,
            min: 1,
            max: 50,
            divisions: 49,
            label: MapFilterStrings.km
                .tr(context)
                .replaceAll('{radius}', radius),
            activeColor: accent,
            onChanged: widget.onRadiusChanged,
          ),
        SizedBox(height: 8.h),
      ],
    );
  }
}
