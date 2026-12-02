import 'dart:ui' as ui;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' as mapbox;
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/features/explore/domain/explore_filtering.dart';
import 'package:roadik/features/map/domain/map_discovery_camera.dart';
import 'package:roadik/features/map/domain/repositories/map_branches_repository.dart';
import 'package:roadik/injection_container.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/map_demo_data.dart';
import '../widgets/map_filter_sheet.dart';
import '../widgets/map_place_popup.dart';

class RoadikMapScreen extends StatefulWidget {
  final VoidCallback? onSwitchToChat;
  final String? initialCategory;
  final String? initialSearch;
  final String? initialVehicleMake;
  final String? initialVehicleModel;
  final MapBranchesRepository? mapRepository;
  final bool initialNear;
  final int nearRequestNonce;

  const RoadikMapScreen({
    super.key,
    this.onSwitchToChat,
    this.initialCategory,
    this.initialSearch,
    this.initialVehicleMake,
    this.initialVehicleModel,
    this.mapRepository,
    this.initialNear = false,
    this.nearRequestNonce = 0,
  });

  @override
  State<RoadikMapScreen> createState() => _RoadikMapScreenState();
}

class _RoadikMapScreenState extends State<RoadikMapScreen> {
  void _updateMapState(VoidCallback update) => setState(update);

  late final MapBranchesRepository _mapRepository =
      widget.mapRepository ?? sl<MapBranchesRepository>();
  List<Map<String, dynamic>>? _livePlaces;
  bool _mapLoading = true;
  bool _demoMap = false;
  String? _mapError;
  bool _isMapboxAvailable = false;
  mapbox.MapboxMap? _mapboxMap;
  mapbox.PointAnnotationManager? _pointAnnotationManager;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final Map<String, Uint8List> _markerIconCache = {};

  String _selectedCategory = 'الكل';
  String? _selectedGovernorate;
  String? _selectedArea;
  String? _selectedPopularType;
  bool _onlyNear = false;
  double _nearbyRadiusKm = 10;
  Position? _userPosition;
  bool _isLoadingLocation = false;
  bool _isLegendMenuOpen = false;
  String? _activePlaceId;

  final List<Map<String, dynamic>> _categoriesLegend = roadikMapDemoCategories;
  final List<Map<String, dynamic>> _allPlaces = roadikMapDemoPlaces;

  @override
  void initState() {
    super.initState();
    _initMapbox();
    _onlyNear = widget.initialNear;
    if (widget.initialCategory != null && widget.initialCategory!.isNotEmpty) {
      _selectedCategory = widget.initialCategory!;
    }
    if (widget.initialSearch != null && widget.initialSearch!.isNotEmpty) {
      _searchController.text = widget.initialSearch!;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBranches();
      if (widget.initialNear) {
        _activateInitialNearbyMode();
      }
    });
  }

  @override
  void didUpdateWidget(covariant RoadikMapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialNear &&
        (!oldWidget.initialNear ||
            widget.nearRequestNonce != oldWidget.nearRequestNonce)) {
      _activateInitialNearbyMode();
    }
  }

  Future<void> _activateInitialNearbyMode() async {
    _updateMapState(() => _onlyNear = true);
    await _locateUser();
    if (!mounted) return;
    if (_userPosition == null) {
      _updateMapState(() => _onlyNear = false);
    }
    await _updateMapboxAnnotations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _initMapbox() {
    final isMobile =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    if (isMobile) {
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
        _isMapboxAvailable = true;
      } catch (_) {
        _isMapboxAvailable = false;
      }
    } else {
      _isMapboxAvailable = false;
    }
  }

  List<Map<String, dynamic>> get _filteredPlaces {
    final source = _demoMap
        ? _allPlaces
        : (_livePlaces ?? const <Map<String, dynamic>>[]);
    return source.where((place) {
      if (!matchesMapPlaceFilters(
        place,
        governorate: _selectedGovernorate,
        area: _selectedArea,
        category: _selectedCategory == 'user' ? null : _selectedCategory,
        popularType: _selectedPopularType,
        searchQuery: _searchController.text,
      )) {
        return false;
      }
      if (_onlyNear) {
        final position = _userPosition;
        if (position == null) return false;
        final distanceKm =
            Geolocator.distanceBetween(
              position.latitude,
              position.longitude,
              place['latitude'] as double,
              place['longitude'] as double,
            ) /
            1000;
        if (distanceKm > _nearbyRadiusKm) return false;
      }
      return true;
    }).toList();
  }

  Future<Uint8List> _getMarkerIconBytes(Color color, IconData icon) async {
    final cacheKey = '${color.toARGB32()}_${icon.codePoint}_${icon.fontFamily}';
    if (_markerIconCache.containsKey(cacheKey)) {
      return _markerIconCache[cacheKey]!;
    }

    const double size = 96.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(
      const Offset(size / 2, size / 2 + 3),
      size / 2 - 4,
      shadowPaint,
    );

    final bgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(size / 2, size / 2), size / 2 - 4, bgPaint);

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(
      const Offset(size / 2, size / 2),
      size / 2 - 4,
      borderPaint,
    );

    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    textPainter.text = TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(
        fontSize: size * 0.48,
        fontFamily: icon.fontFamily,
        package: icon.fontPackage,
        color: Colors.white,
      ),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset((size - textPainter.width) / 2, (size - textPainter.height) / 2),
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(size.toInt(), size.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final bytes = byteData!.buffer.asUint8List();
    _markerIconCache[cacheKey] = bytes;
    return bytes;
  }

  Future<void> _updateMapboxAnnotations() async {
    if (!_isMapboxAvailable || _mapboxMap == null) return;
    try {
      _pointAnnotationManager ??= await _mapboxMap!.annotations
          .createPointAnnotationManager();
      await _pointAnnotationManager?.deleteAll();

      final places = _filteredPlaces;
      final annotations = <mapbox.PointAnnotationOptions>[];

      for (final place in places) {
        final lat = (place['latitude'] as num?)?.toDouble();
        final lng = (place['longitude'] as num?)?.toDouble();
        if (lat == null || lng == null) continue;

        final color = place['color'] as Color? ?? const Color(0xFF2563EB);
        final icon = place['icon'] as IconData? ?? Icons.place_rounded;
        final markerBytes = await _getMarkerIconBytes(color, icon);

        annotations.add(
          mapbox.PointAnnotationOptions(
            geometry: mapbox.Point(coordinates: mapbox.Position(lng, lat)),
            image: markerBytes,
            iconSize: 1.0,
            iconAnchor: mapbox.IconAnchor.CENTER,
          ),
        );
      }

      if (annotations.isNotEmpty) {
        await _pointAnnotationManager?.createMulti(annotations);
      }

      await _setupClusterLayer();

      _pointAnnotationManager?.tapEvents(
        onTap: (annotation) {
          _searchFocusNode.unfocus();
          final clickedLat = annotation.geometry.coordinates.lat.toDouble();
          final clickedLng = annotation.geometry.coordinates.lng.toDouble();
          final match = _filteredPlaces.firstWhere(
            (p) =>
                (((p['latitude'] as num?)?.toDouble() ?? 0) - clickedLat)
                        .abs() <
                    0.005 &&
                (((p['longitude'] as num?)?.toDouble() ?? 0) - clickedLng)
                        .abs() <
                    0.005,
            orElse: () => _filteredPlaces.first,
          );
          _updateMapState(() => _activePlaceId = match['id']);
          MapPlacePopup.show(context, match, onOpenChat: widget.onSwitchToChat);
        },
      );
    } catch (_) {}
  }

  Future<void> _setupClusterLayer() async {
    if (_mapboxMap == null) return;
    final places = _filteredPlaces;
    if (places.isEmpty) return;

    try {
      final style = _mapboxMap!.style;

      final features = places
          .map((p) {
            final lat = (p['latitude'] as num?)?.toDouble() ?? 0;
            final lng = (p['longitude'] as num?)?.toDouble() ?? 0;
            return '{"type":"Feature","geometry":{"type":"Point","coordinates":[$lng,$lat]},"properties":{}}';
          })
          .join(',');
      final geojson = '{"type":"FeatureCollection","features":[$features]}';

      try {
        await style.removeStyleLayer('roadik-cluster-circles');
      } catch (_) {}
      try {
        await style.removeStyleLayer('roadik-cluster-counts');
      } catch (_) {}
      try {
        await style.removeStyleSource('roadik-cluster-source');
      } catch (_) {}

      await style.addSource(
        mapbox.GeoJsonSource(
          id: 'roadik-cluster-source',
          data: geojson,
          cluster: true,
          clusterMaxZoom: 13,
          clusterRadius: 55,
        ),
      );

      await style.addLayer(
        mapbox.CircleLayer(
          id: 'roadik-cluster-circles',
          sourceId: 'roadik-cluster-source',
          filter: ['has', 'point_count'],
          circleRadius: 22.0,
          circleColor: 0xFF1A1A2E,
          circleStrokeWidth: 2.5,
          circleStrokeColor: 0xFFFFFFFF,
        ),
      );

      await style.addLayer(
        mapbox.SymbolLayer(
          id: 'roadik-cluster-counts',
          sourceId: 'roadik-cluster-source',
          filter: ['has', 'point_count'],
          textField: '{point_count_abbreviated}',
          textSize: 13.0,
          textColor: 0xFFFFFFFF,
          textFont: ['DIN Offc Pro Medium', 'Arial Unicode MS Bold'],
        ),
      );
    } catch (_) {}
  }

  Future<void> _loadBranches() async {
    if (!mounted) return;
    _updateMapState(() {
      _mapLoading = true;
      _mapError = null;
      _demoMap = false;
    });
    try {
      final branches = await _mapRepository.getBranches(
        locale: Localizations.localeOf(context).languageCode,
      );
      if (!mounted) return;
      _updateMapState(() {
        _livePlaces = branches.map((branch) {
          final place = branch.toPlace();
          final category = (place['category'] ?? '').toString();
          final legendItem = _categoriesLegend.firstWhere(
            (item) =>
                item['categoryKey'] == category ||
                item['title'] == category ||
                (category.isNotEmpty &&
                    category.contains(item['categoryKey'] as String)),
            orElse: () => {
              'color': const Color(0xFF2563EB),
              'icon': Icons.place_rounded,
            },
          );
          return {
            ...place,
            'color': legendItem['color'] ?? const Color(0xFF2563EB),
            'icon': legendItem['icon'] ?? Icons.place_rounded,
          };
        }).toList();
        _mapLoading = false;
      });
      _updateMapboxAnnotations();
    } catch (error) {
      if (!mounted) return;
      _updateMapState(() {
        _mapError = error is DioException
            ? ApiResponseParser.exceptionFromDio(error).message
            : error.toString();
        _mapLoading = false;
      });
    }
  }

  Future<void> _findNearestGasStation() async {
    final lat = _userPosition?.latitude ?? 30.0444;
    final lng = _userPosition?.longitude ?? 31.2357;

    AppToast.showSuccess(
      context,
      AppStringsCatalog09.nearestGasStation.tr(context),
    );

    if (_mapboxMap != null) {
      _mapboxMap?.setCamera(
        mapbox.CameraOptions(
          center: mapbox.Point(coordinates: mapbox.Position(lng, lat)),
          zoom: 14.0,
        ),
      );
    }

    final googleMapsUrl = Uri.parse(
      'https://www.google.com/maps/search/%D9%85%D8%AD%D8%B7%D8%A9+%D9%88%D9%82%D9%88%D8%AF/@$lat,$lng,14z',
    );
    try {
      if (await canLaunchUrl(googleMapsUrl)) {
        await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(googleMapsUrl, mode: LaunchMode.platformDefault);
      }
    } catch (_) {}
  }

  Future<void> _enableUserLocationPuck({
    bool checkPermissionFirst = false,
  }) async {
    final map = _mapboxMap;
    if (map == null) return;

    try {
      if (checkPermissionFirst) {
        final permission = await Geolocator.checkPermission();
        if (permission != LocationPermission.always &&
            permission != LocationPermission.whileInUse) {
          return;
        }
      }

      await map.location.updateSettings(
        mapbox.LocationComponentSettings(
          enabled: true,
          pulsingEnabled: true,
          pulsingColor: 0xFF2563EB,
          showAccuracyRing: true,
        ),
      );
    } catch (_) {}
  }

  Future<void> _focusDiscoveryCamera(
    Position pos, {
    bool animate = true,
  }) async {
    final map = _mapboxMap;
    if (map == null) return;

    final userCenter = mapbox.Point(
      coordinates: mapbox.Position(pos.longitude, pos.latitude),
    );
    mapbox.CameraOptions camera = mapbox.CameraOptions(
      center: userCenter,
      zoom: MapDiscoveryCamera.defaultDiscoveryZoom,
    );

    final targets = MapDiscoveryCamera.selectNearbyTargets(
      userLat: pos.latitude,
      userLng: pos.longitude,
      places: _filteredPlaces,
    );

    if (targets.length > 1) {
      try {
        final fitted = await map.cameraForCoordinatesPadding(
          targets
              .map(
                (t) => mapbox.Point(
                  coordinates: mapbox.Position(t.longitude, t.latitude),
                ),
              )
              .toList(),
          mapbox.CameraOptions(),
          mapbox.MbxEdgeInsets(top: 150, left: 48, bottom: 165, right: 48),
          MapDiscoveryCamera.maxDiscoveryZoom,
          null,
        );
        camera = mapbox.CameraOptions(
          center: fitted.center ?? userCenter,
          zoom: MapDiscoveryCamera.clampDiscoveryZoom(fitted.zoom),
        );
      } catch (_) {
        // Fallback to neighborhood discovery zoom centered on the user.
      }
    }

    if (animate) {
      await map.flyTo(
        camera,
        mapbox.MapAnimationOptions(duration: 850),
      );
    } else {
      await map.setCamera(camera);
    }
  }

  Future<void> _locateUser() async {
    _updateMapState(() {
      _isLoadingLocation = true;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          AppToast.showWarning(
            context,
            AppStringsCatalog09.gpsServiceDisabledPrompt.tr(context),
          );
        }
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            AppToast.showWarning(
              context,
              AppStringsCatalog04.locationPermissionDenied.tr(context),
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          AppToast.showError(
            context,
            AppStringsCatalog04.locationPermissionPermanentlyDenied.tr(context),
          );
        }
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (mounted) {
        _updateMapState(() => _userPosition = pos);
      }

      await _enableUserLocationPuck();
      await _focusDiscoveryCamera(pos);

      if (mounted) {
        AppToast.showSuccess(
          context,
          AppStringsCatalog09.locationFoundAccurately.tr(context),
        );
      }
    } catch (e) {
      if (mounted) {
        AppToast.showError(
          context,
          '${AppStringsCatalog10.unableToDetermineLocation.tr(context)}: $e',
        );
      }
    } finally {
      if (mounted) _updateMapState(() => _isLoadingLocation = false);
    }
  }

  List<Widget> _buildMapCanvasWidgets(List<Map<String, dynamic>> places) {
    return [
      if (_isMapboxAvailable)
        mapbox.MapWidget(
          key: const ValueKey('roadik_mapbox_widget'),
          onTapListener: (_) => _searchFocusNode.unfocus(),
          onScrollListener: (_) => _searchFocusNode.unfocus(),
          onMapCreated: (map) {
            _mapboxMap = map;
            try {
              map.scaleBar.updateSettings(
                mapbox.ScaleBarSettings(enabled: false),
              );
              map.compass.updateSettings(
                mapbox.CompassSettings(enabled: false),
              );
            } catch (_) {}
            _updateMapboxAnnotations();
            _enableUserLocationPuck(checkPermissionFirst: true);
            if (_userPosition != null) {
              _focusDiscoveryCamera(_userPosition!, animate: false);
            }
          },
          cameraOptions: mapbox.CameraOptions(
            center: mapbox.Point(
              coordinates: mapbox.Position(31.2357, 30.0444),
            ),
            zoom: 12.0,
          ),
        )
      else
        _buildInteractiveMapFallback(places),
    ];
  }

  Widget _buildInteractiveMapFallback(List<Map<String, dynamic>> places) {
    return Container(
      color: const Color(0xFFE8ECEF),
      child: InteractiveViewer(
        minScale: 0.6,
        maxScale: 3.5,
        boundaryMargin: const EdgeInsets.all(300),
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => _searchFocusNode.unfocus(),
          child: Stack(
            children: [
              CustomPaint(size: Size.infinite, painter: _CairoMapPainter()),
              Positioned(
                top: 360.h,
                left: 175.w,
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.all(4.r),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB).withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Container(
                        width: 16.r,
                        height: 16.r,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2563EB),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.5),
                        ),
                      ),
                    ),
                    Text(
                      _userPosition != null ? 'موقعك بدقة' : 'أنت',
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E3A8A),
                      ),
                    ),
                  ],
                ),
              ),
              ...places.asMap().entries.map((entry) {
                final idx = entry.key;
                final place = entry.value;
                final left = 40.w + ((idx * 67) % 290).w;
                final top = 220.h + ((idx * 53) % 400).h;
                final isSelected = _activePlaceId == place['id'];

                return Positioned(
                  left: left,
                  top: top,
                  child: GestureDetector(
                    onTap: () {
                      _searchFocusNode.unfocus();
                      _updateMapState(() => _activePlaceId = place['id']);
                      MapPlacePopup.show(
                        context,
                        place,
                        onOpenChat: widget.onSwitchToChat,
                      );
                    },
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: EdgeInsets.all(isSelected ? 9.r : 7.r),
                          decoration: BoxDecoration(
                            color: place['color'],
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? Colors.white : Colors.white,
                              width: isSelected ? 2.5 : 1.5,
                            ),
                          ),
                          child: Icon(
                            place['icon'],
                            color: Colors.white,
                            size: isSelected ? 22.sp : 18.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildMapStatusWidgets(bool isDark) {
    return [
      if (_mapLoading ||
          _mapError != null ||
          _demoMap ||
          (_livePlaces?.isEmpty == true && !_demoMap))
        Positioned(
          left: 16,
          right: 16,
          bottom: 20,
          child: SafeArea(
            child: Card(
              color: isDark ? const Color(0xFF1B202B) : Colors.white,
              elevation: isDark ? 4 : 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.r),
                side: BorderSide(
                  color: isDark
                      ? const Color(0xFF2C3242)
                      : const Color(0xFFE5E7EB),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    if (_mapLoading)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 16.r,
                            height: 16.r,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                isDark
                                    ? AppColors.roadikYellow
                                    : AppColors.roadikRed,
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Icon(
                            Icons.map_rounded,
                            color: isDark
                                ? AppColors.roadikYellow
                                : AppColors.roadikRed,
                            size: 16.sp,
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            AppStringsCatalog10.loadingBranches.tr(context),
                            style: TextStyle(
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF111827),
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      )
                    else if (_mapError != null) ...[
                      Text(
                        _mapError!,
                        style: TextStyle(
                          color: isDark
                              ? Colors.white
                              : const Color(0xFF111827),
                        ),
                      ),
                      TextButton(
                        onPressed: _loadBranches,
                        child: Text(AppStringsCatalog04.retry.tr(context)),
                      ),
                      TextButton(
                        onPressed: () => _updateMapState(() => _demoMap = true),
                        child: Text(
                          AppStringsCatalog06.previewDemoMap.tr(context),
                        ),
                      ),
                    ] else if (_demoMap)
                      TextButton(
                        onPressed: _loadBranches,
                        child: Text(
                          AppStringsCatalog06.liveMapResults.tr(context),
                        ),
                      )
                    else
                      Text(
                        AppStringsCatalog07.noMatchingResults.tr(context),
                        style: TextStyle(
                          color: isDark
                              ? Colors.white
                              : const Color(0xFF111827),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
    ];
  }

  Widget _buildTopToolSquare({
    IconData? icon,
    FaIconData? faIcon,
    Widget? customChild,
    required String tooltip,
    bool isLoading = false,
    bool isActive = false,
    required VoidCallback onTap,
  }) {
    final c = AppColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44.r,
        height: 44.r,
        decoration: BoxDecoration(
          color: isActive ? AppColors.roadikRed : c.surface,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isActive ? AppColors.roadikRed : c.border,
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: c.shadow,
              blurRadius: 6,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Center(
          child: isLoading
              ? SizedBox(
                  width: 18.r,
                  height: 18.r,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: c.isDark
                        ? AppColors.roadikYellow
                        : AppColors.roadikRed,
                  ),
                )
              : (customChild ??
                    (faIcon != null
                        ? FaIcon(
                            faIcon,
                            color: isActive ? Colors.white : c.iconPrimary,
                            size: 17.sp,
                          )
                        : Icon(
                            icon,
                            color: isActive ? Colors.white : c.iconPrimary,
                            size: 20.sp,
                          ))),
        ),
      ),
    );
  }

  Widget _buildMiniLegendIcon(IconData icon, Color color) {
    return Container(
      width: 14.r,
      height: 14.r,
      margin: EdgeInsets.only(right: 3.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 1.0),
      ),
      child: Center(
        child: Icon(icon, color: color, size: 8.5.sp),
      ),
    );
  }

  Widget _buildExpandedLegendMenu() {
    final c = AppColors.of(context);
    return Container(
      width: 170.w,
      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 10.w),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: c.border),
        boxShadow: [BoxShadow(color: c.shadow, blurRadius: 16)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: _categoriesLegend.map((cat) {
          final isSelected = _selectedCategory == cat['categoryKey'];
          return InkWell(
            onTap: () {
              _updateMapState(() {
                _selectedCategory = cat['categoryKey'];
                _isLegendMenuOpen = false;
              });
            },
            borderRadius: BorderRadius.circular(8.r),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 4.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    cat['title'],
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                      color: isSelected
                          ? (c.isDark
                              ? AppColors.roadikYellow
                              : AppColors.roadikRed)
                          : c.textPrimary,
                    ),
                  ),
                  Container(
                    width: 20.r,
                    height: 20.r,
                    decoration: BoxDecoration(
                      color: cat['color'],
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.2),
                    ),
                    child: Icon(cat['icon'], color: Colors.white, size: 11.sp),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMapHeader(RoadikThemeColors c, bool isDark) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 44.h,
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: c.border, width: 1.0),
                boxShadow: [
                  BoxShadow(
                    color: c.shadow,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  FaIcon(
                    FontAwesomeIcons.magnifyingGlass,
                    color: isDark ? Colors.grey : const Color(0xFF6B7280),
                    size: 14.sp,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      onChanged: (_) => _updateMapState(() {}),
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        color: isDark ? Colors.white : const Color(0xFF111827),
                      ),
                      textAlign: TextAlign.start,
                      decoration: InputDecoration(
                        hintText: AppStringsCatalog09.searchOnMapHint.tr(
                          context,
                        ),
                        hintStyle: TextStyle(
                          fontSize: 12.sp,
                          color: isDark ? Colors.grey : const Color(0xFF9CA3AF),
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchController.clear();
                        _updateMapState(() {});
                      },
                      child: Icon(
                        Icons.close_rounded,
                        size: 16.sp,
                        color: isDark ? Colors.grey : const Color(0xFF6B7280),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            Row(
              children: [
                _buildTopToolSquare(
                  faIcon: FontAwesomeIcons.sliders,
                  tooltip: AppStringsCatalog09.mapFilters.tr(context),
                  isActive:
                      _selectedCategory != 'الكل' ||
                      _selectedGovernorate != null ||
                      _onlyNear,
                  onTap: () {
                    _searchFocusNode.unfocus();
                    MapFilterSheet.show(
                      context: context,
                      initialCategory: _selectedCategory,
                      initialSearchQuery: _searchController.text,
                      hasUserLocation: _userPosition != null,
                      initialGovernorate: _selectedGovernorate,
                      initialArea: _selectedArea,
                      initialPopularType: _selectedPopularType,
                      initialOnlyNear: _onlyNear,
                      initialNearbyRadiusKm: _nearbyRadiusKm,
                      onApply: (f) {
                        _updateMapState(() {
                          _selectedCategory = f.selectedCategory;
                          _selectedGovernorate = f.governorate;
                          _selectedArea = f.area;
                          _selectedPopularType = f.popularType;
                          _onlyNear = f.onlyNear;
                          _nearbyRadiusKm = f.nearbyRadiusKm;
                          _searchController.text = f.searchQuery;
                        });
                      },
                    );
                  },
                ),
                SizedBox(width: 8.w),
                _buildTopToolSquare(
                  faIcon: FontAwesomeIcons.locationCrosshairs,
                  tooltip: AppStringsCatalog10.myCurrentLocationTooltip.tr(
                    context,
                  ),
                  isLoading: _isLoadingLocation,
                  isActive: _userPosition != null,
                  onTap: () {
                    _searchFocusNode.unfocus();
                    _locateUser();
                  },
                ),
                SizedBox(width: 8.w),
                _buildTopToolSquare(
                  faIcon: FontAwesomeIcons.gasPump,
                  tooltip: AppStringsCatalog09.nearestGasStation.tr(context),
                  isActive: false,
                  onTap: () {
                    _searchFocusNode.unfocus();
                    _findNearestGasStation();
                  },
                ),
                if (_selectedCategory != 'الكل') ...[
                  SizedBox(width: 8.w),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        _searchFocusNode.unfocus();
                        _updateMapState(() => _selectedCategory = 'الكل');
                      },
                      child: Container(
                        height: 40.r,
                        padding: EdgeInsets.symmetric(horizontal: 10.w),
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(
                            color:
                                (c.isDark
                                        ? AppColors.roadikYellow
                                        : AppColors.roadikRed)
                                    .withValues(alpha: 0.6),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                _selectedCategory,
                                style: TextStyle(
                                  color: c.isDark
                                      ? AppColors.roadikYellow
                                      : AppColors.roadikRed,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Icon(
                              Icons.close_rounded,
                              size: 14.sp,
                              color: c.isDark
                                  ? AppColors.roadikYellow
                                  : AppColors.roadikRed,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildMapFloatingWidgets(
    List<Map<String, dynamic>> places,
    RoadikThemeColors c,
  ) {
    if (MediaQuery.viewInsetsOf(context).bottom > 0) {
      return const [];
    }

    final bottomSafe = MediaQuery.paddingOf(context).bottom;
    final listButtonBottom = bottomSafe + 74.h;
    final legendButtonBottom = bottomSafe + 120.h;
    final legendMenuBottom = bottomSafe + 162.h;

    return [
      if (_isLegendMenuOpen)
        Positioned(
          bottom: legendMenuBottom,
          right: 16.w,
          child: _buildExpandedLegendMenu(),
        ),
      Positioned(
        bottom: legendButtonBottom,
        right: 16.w,
        child: GestureDetector(
          onTap: () {
            _searchFocusNode.unfocus();
            _updateMapState(() {
              _isLegendMenuOpen = !_isLegendMenuOpen;
            });
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(22.r),
              border: Border.all(color: c.border, width: 1.0),
              boxShadow: [
                BoxShadow(
                  color: c.shadow,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isLegendMenuOpen
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: c.textPrimary,
                  size: 18.sp,
                ),
                SizedBox(width: 4.w),
                Text(
                  '+10',
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 6.w),
                Text(
                  AppStringsCatalog09.keyLegend.tr(context),
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 8.w),
                _buildMiniLegendIcon(
                  Icons.directions_car_filled_rounded,
                  const Color(0xFF14B8A6),
                ),
                _buildMiniLegendIcon(
                  Icons.car_rental_rounded,
                  const Color(0xFFF43F5E),
                ),
                _buildMiniLegendIcon(
                  Icons.build_rounded,
                  const Color(0xFF10B981),
                ),
                _buildMiniLegendIcon(
                  Icons.electric_bolt_rounded,
                  const Color(0xFFA855F7),
                ),
              ],
            ),
          ),
        ),
      ),
      Positioned(
        bottom: listButtonBottom,
        left: 0,
        right: 0,
        child: Center(
          child: GestureDetector(
            onTap: () {
              _searchFocusNode.unfocus();
              _openPlacesSheet();
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.5.h),
              decoration: BoxDecoration(
                color: AppColors.roadikRed,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 7.w,
                      vertical: 2.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B1E26),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Text(
                      '${places.length}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    AppStringsCatalog09.viewList.tr(context),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ];
  }

  void _openPlacesSheet() {
    _searchFocusNode.unfocus();
    _updateMapState(() {
      _isLegendMenuOpen = false;
    });

    final places = _filteredPlaces;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: BoxDecoration(
            color: AppColors.of(context).surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            border: Border.all(color: AppColors.of(context).border),
          ),
          child: Column(
            children: [
              SizedBox(height: 10.h),
              Center(
                child: Container(
                  width: 44.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.grey.withValues(alpha: 0.3)
                        : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        color: isDark
                            ? Colors.white70
                            : const Color(0xFF374151),
                      ),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          AppStringsCatalog10.locations.tr(context),
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF111827),
                          ),
                        ),
                        Text(
                          '${places.length} ${AppStringsCatalog09.onTheMap.tr(context)}',
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: isDark
                                ? Colors.grey
                                : const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Divider(color: isDark ? Colors.white12 : const Color(0xFFE5E7EB)),
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 8.h,
                  ),
                  itemCount: places.length,
                  separatorBuilder: (_, __) => Divider(
                    color: isDark ? Colors.white10 : const Color(0xFFF3F4F6),
                  ),
                  itemBuilder: (context, index) {
                    final p = places[index];
                    return InkWell(
                      borderRadius: BorderRadius.circular(12.r),
                      onTap: () {
                        Navigator.pop(ctx);
                        _updateMapState(() {
                          _activePlaceId = p['id'];
                        });
                        if (_mapboxMap != null) {
                          _mapboxMap?.setCamera(
                            mapbox.CameraOptions(
                              center: mapbox.Point(
                                coordinates: mapbox.Position(
                                  p['longitude'],
                                  p['latitude'],
                                ),
                              ),
                              zoom: 15.0,
                            ),
                          );
                        }
                        MapPlacePopup.show(
                          context,
                          p,
                          onOpenChat: widget.onSwitchToChat,
                        );
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10.r),
                                  child: p['isLive'] == true
                                      ? Image.network(
                                          p['imageUrl']?.toString() ?? '',
                                          width: 58.r,
                                          height: 58.r,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) => const Icon(
                                            Icons.storefront_outlined,
                                          ),
                                        )
                                      : Image.asset(
                                          p['imageUrl'],
                                          width: 58.r,
                                          height: 58.r,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              Container(
                                                width: 58.r,
                                                height: 58.r,
                                                color: isDark
                                                    ? Colors.grey.shade900
                                                    : Colors.grey.shade200,
                                                child: Icon(
                                                  Icons.business_rounded,
                                                  color: isDark
                                                      ? Colors.white30
                                                      : Colors.grey,
                                                ),
                                              ),
                                        ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p['name'],
                                        style: TextStyle(
                                          fontSize: 13.5.sp,
                                          fontWeight: FontWeight.bold,
                                          color: isDark
                                              ? Colors.white
                                              : const Color(0xFF111827),
                                        ),
                                      ),
                                      SizedBox(height: 3.h),
                                      Text(
                                        p['address'],
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          color: isDark
                                              ? Colors.grey
                                              : const Color(0xFF6B7280),
                                        ),
                                      ),
                                      if (p['distanceInfo'] != null) ...[
                                        SizedBox(height: 2.h),
                                        Text(
                                          p['distanceInfo'],
                                          style: TextStyle(
                                            fontSize: 10.sp,
                                            color: isDark
                                                ? Colors.white54
                                                : const Color(0xFF9CA3AF),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    final lat = p['latitude'];
                                    final lng = p['longitude'];
                                    launchUrl(
                                      Uri.parse(
                                        'https://maps.google.com/?q=$lat,$lng',
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10.w,
                                      vertical: 4.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1E293B),
                                      borderRadius: BorderRadius.circular(8.r),
                                      border: Border.all(
                                        color: const Color(
                                          0xFF38BDF8,
                                        ).withValues(alpha: 0.4),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.directions_rounded,
                                          size: 14.sp,
                                          color: const Color(0xFF38BDF8),
                                        ),
                                        SizedBox(width: 4.w),
                                        Text(
                                          AppStringsCatalog02.directions.tr(
                                            context,
                                          ),
                                          style: TextStyle(
                                            fontSize: 11.sp,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF38BDF8),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final places = _filteredPlaces;
    final colors = AppColors.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: colors.bg,
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => _searchFocusNode.unfocus(),
          child: Stack(
            children: [
              ..._buildMapCanvasWidgets(places),
              ..._buildMapStatusWidgets(colors.isDark),
              _buildMapHeader(colors, colors.isDark),
              ..._buildMapFloatingWidgets(places, colors),
            ],
          ),
        ),
      ),
    );
  }
}

class _CairoMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final waterPaint = Paint()
      ..color = const Color(0xFFBAE6FD)
      ..strokeWidth = 24
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final riverPath = Path();
    riverPath.moveTo(size.width * 0.72, size.height);
    riverPath.quadraticBezierTo(
      size.width * 0.65,
      size.height * 0.6,
      size.width * 0.8,
      size.height * 0.35,
    );
    riverPath.quadraticBezierTo(
      size.width * 0.9,
      size.height * 0.15,
      size.width * 0.75,
      0,
    );
    canvas.drawPath(riverPath, waterPaint);

    final highwayPaint = Paint()
      ..color = AppColors.secondary
      ..strokeWidth = 4.5
      ..style = PaintingStyle.stroke;

    final roadPath = Path();
    roadPath.moveTo(0, size.height * 0.45);
    roadPath.lineTo(size.width, size.height * 0.65);
    canvas.drawPath(roadPath, highwayPaint);

    final secondaryRoadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final roadPath2 = Path();
    roadPath2.moveTo(size.width * 0.3, 0);
    roadPath2.lineTo(size.width * 0.5, size.height);
    canvas.drawPath(roadPath2, secondaryRoadPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
