import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' as mapbox;
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/utils/app_colors.dart';

bool _initMapboxSafely() {
  final isMobile =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  if (!isMobile) return false;
  try {
    final token =
        AppBootstrapService
            .instance
            .settings
            .integrations
            .mapbox
            .publicToken
            .isNotEmpty
        ? AppBootstrapService
              .instance
              .settings
              .integrations
              .mapbox
              .publicToken
        : 'pk.eyJ1Ijoic2FpY29weXMiLCJhIjoiY21xazlyb2JpMHA0ZDJzc2J0dDVtM3hmMSJ9.uAmibjqapmiAhbv_-u2JKg';
    mapbox.MapboxOptions.setAccessToken(token);
    return true;
  } catch (_) {
    return false;
  }
}

class BusinessMapPinPreviewCard extends StatefulWidget {
  const BusinessMapPinPreviewCard({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.onCoordinatesChanged,
  });

  final double? latitude;
  final double? longitude;
  final void Function(double lat, double lng) onCoordinatesChanged;

  @override
  State<BusinessMapPinPreviewCard> createState() =>
      _BusinessMapPinPreviewCardState();
}

class _BusinessMapPinPreviewCardState extends State<BusinessMapPinPreviewCard> {
  static const _defaultLat = 30.0444;
  static const _defaultLng = 31.2357;

  late final bool _mapboxAvailable = _initMapboxSafely();
  mapbox.MapboxMap? _previewMap;

  double get _lat => widget.latitude ?? _defaultLat;
  double get _lng => widget.longitude ?? _defaultLng;

  @override
  void didUpdateWidget(covariant BusinessMapPinPreviewCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.latitude != widget.latitude ||
            oldWidget.longitude != widget.longitude) &&
        _previewMap != null) {
      _previewMap!.setCamera(
        mapbox.CameraOptions(
          center: mapbox.Point(coordinates: mapbox.Position(_lng, _lat)),
          zoom: widget.latitude != null ? 14.5 : 10.5,
        ),
      );
    }
  }

  Future<void> _openFullPicker() async {
    final picked = await Navigator.of(context).push<(double, double)>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _BusinessMapPinPickerScreen(
          initialLat: _lat,
          initialLng: _lng,
          mapboxAvailable: _mapboxAvailable,
        ),
      ),
    );
    if (picked != null && mounted) {
      widget.onCoordinatesChanged(picked.$1, picked.$2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final accent = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final hasPin = widget.latitude != null && widget.longitude != null;

    return Container(
      height: 168.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141822) : const Color(0xFFEFF2F6),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: c.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _openFullPicker,
            child: _mapboxAvailable
                ? IgnorePointer(
                    child: mapbox.MapWidget(
                      key: const ValueKey('business-create-map-preview'),
                      onMapCreated: (map) {
                        _previewMap = map;
                        try {
                          map.setCamera(
                            mapbox.CameraOptions(
                              center: mapbox.Point(
                                coordinates: mapbox.Position(_lng, _lat),
                              ),
                              zoom: hasPin ? 14.5 : 10.5,
                            ),
                          );
                          map.scaleBar.updateSettings(
                            mapbox.ScaleBarSettings(enabled: false),
                          );
                          map.compass.updateSettings(
                            mapbox.CompassSettings(enabled: false),
                          );
                        } catch (_) {}
                      },
                    ),
                  )
                : CustomPaint(
                    painter: _PreviewGridPainter(isDark: isDark),
                  ),
          ),
          IgnorePointer(
            child: Center(
              child: Transform.translate(
                offset: Offset(0, -17.sp),
                child: Icon(
                  Icons.location_on_rounded,
                  size: 34.sp,
                  color: AppColors.roadikRed,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: 8.h,
            start: 8.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.70),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                hasPin
                    ? '${widget.latitude!.toStringAsFixed(5)}, ${widget.longitude!.toStringAsFixed(5)}'
                    : (isAr ? 'لم يُحدَّد دبوس بعد' : 'Pin not set yet'),
                textDirection: hasPin ? TextDirection.ltr : null,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10.5.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 8.h,
            left: 10.w,
            right: 10.w,
            child: ElevatedButton.icon(
              key: const ValueKey('business-open-map-picker'),
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark
                    ? const Color(0xFF1B202C)
                    : Colors.white,
                foregroundColor: c.textPrimary,
                elevation: 2,
                padding: EdgeInsets.symmetric(vertical: 8.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                  side: BorderSide(color: accent.withValues(alpha: 0.5)),
                ),
              ),
              onPressed: _openFullPicker,
              icon: Icon(Icons.edit_location_alt_outlined, size: 16.sp, color: accent),
              label: Text(
                isAr
                    ? 'ضبط الدبوس بدقة على الخريطة'
                    : 'Adjust pin on map',
                style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BusinessMapPinPickerScreen extends StatefulWidget {
  const _BusinessMapPinPickerScreen({
    required this.initialLat,
    required this.initialLng,
    required this.mapboxAvailable,
  });

  final double initialLat;
  final double initialLng;
  final bool mapboxAvailable;

  @override
  State<_BusinessMapPinPickerScreen> createState() =>
      _BusinessMapPinPickerScreenState();
}

class _BusinessMapPinPickerScreenState
    extends State<_BusinessMapPinPickerScreen> {
  late final ValueNotifier<(double, double)> _coords = ValueNotifier((
    widget.initialLat,
    widget.initialLng,
  ));

  @override
  void dispose() {
    _coords.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final accent = isDark ? AppColors.roadikYellow : AppColors.roadikRed;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isAr ? 'تحديد موقع الفرع' : 'Select branch location',
          style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
        ),
        backgroundColor: c.surface,
        foregroundColor: c.textPrimary,
        elevation: 0,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (widget.mapboxAvailable)
            mapbox.MapWidget(
              onMapCreated: (map) {
                try {
                  final initial = _coords.value;
                  map.setCamera(
                    mapbox.CameraOptions(
                      center: mapbox.Point(
                        coordinates: mapbox.Position(initial.$2, initial.$1),
                      ),
                      zoom: 15.0,
                    ),
                  );
                } catch (_) {}
              },
              onCameraChangeListener: (event) {
                if (!mounted) return;
                final pos = event.cameraState.center.coordinates;
                _coords.value = (pos.lat.toDouble(), pos.lng.toDouble());
              },
            )
          else
            GestureDetector(
              onPanUpdate: (details) {
                final cur = _coords.value;
                _coords.value = (
                  cur.$1 - details.delta.dy * 0.0001,
                  cur.$2 + details.delta.dx * 0.0001,
                );
              },
              child: CustomPaint(painter: _PreviewGridPainter(isDark: isDark)),
            ),
          IgnorePointer(
            child: Center(
              child: Transform.translate(
                offset: Offset(0, -21.sp),
                child: Icon(
                  Icons.location_on_rounded,
                  size: 42.sp,
                  color: AppColors.roadikRed,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: MediaQuery.paddingOf(context).bottom + 16.h,
            left: 16.w,
            right: 16.w,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(color: c.border),
                  ),
                  child: ValueListenableBuilder<(double, double)>(
                    valueListenable: _coords,
                    builder: (_, pos, _) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isAr
                              ? 'اسحب الخريطة لوضع الدبوس على موقعك'
                              : 'Drag map to position pin',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            color: c.textSecondary,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          '${pos.$1.toStringAsFixed(5)}, ${pos.$2.toStringAsFixed(5)}',
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                SizedBox(
                  width: double.infinity,
                  height: 46.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: isDark ? Colors.black : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(_coords.value),
                    child: Text(
                      isAr ? 'تأكيد الموقع' : 'Confirm location',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewGridPainter extends CustomPainter {
  const _PreviewGridPainter({required this.isDark});
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.06)
      ..strokeWidth = 1;
    const step = 28.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PreviewGridPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
