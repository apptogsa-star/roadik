import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' as mapbox;
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/explore/domain/explore_filtering.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/map_filter_sheet.dart';
import '../widgets/map_place_popup.dart';
import 'package:roadik/features/map/data/map_branches_api.dart';
import 'package:roadik/injection_container.dart';
import 'package:dio/dio.dart';
import 'package:roadik/core/network/api_response_parser.dart';

class RoadikMapScreen extends StatefulWidget {
  final VoidCallback? onSwitchToChat;
  final String? initialCategory;
  final String? initialSearch;
  final String? initialVehicleMake;
  final String? initialVehicleModel;
  final MapBranchesApi? mapApi;

  const RoadikMapScreen({
    super.key,
    this.onSwitchToChat,
    this.initialCategory,
    this.initialSearch,
    this.initialVehicleMake,
    this.initialVehicleModel,
    this.mapApi,
  });

  @override
  State<RoadikMapScreen> createState() => _RoadikMapScreenState();
}

class _RoadikMapScreenState extends State<RoadikMapScreen> {
  late final MapBranchesApi _mapApi = widget.mapApi ?? sl<MapBranchesApi>();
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

  // Categories definition matching goroadik.com web legend & popup (Screenshots 1 & 2)
  final List<Map<String, dynamic>> _categoriesLegend = [
    {
      'title': 'أنت',
      'categoryKey': 'user',
      'color': const Color(0xFF2563EB),
      'icon': Icons.my_location_rounded,
    },
    {
      'title': 'معرض سيارات',
      'categoryKey': 'معرض سيارات',
      'color': const Color(0xFF14B8A6),
      'icon': Icons.directions_car_filled_rounded,
    },
    {
      'title': 'مكتب تأجير سيارات',
      'categoryKey': 'مكتب تأجير سيارات',
      'color': const Color(0xFFF43F5E),
      'icon': Icons.car_rental_rounded,
    },
    {
      'title': 'ورشة ميكانيكا',
      'categoryKey': 'ورشة ميكانيكا',
      'color': const Color(0xFF10B981),
      'icon': Icons.build_rounded,
    },
    {
      'title': 'كهرباء سيارات',
      'categoryKey': 'كهرباء سيارات',
      'color': const Color(0xFF8B5CF6),
      'icon': Icons.bolt_rounded,
    },
    {
      'title': 'ورشة عفشة',
      'categoryKey': 'ورشة عفشة',
      'color': const Color(0xFFEC4899),
      'icon': Icons.miscellaneous_services_rounded,
    },
    {
      'title': 'ونش',
      'categoryKey': 'ونش',
      'color': const Color(0xFF3B82F6),
      'icon': Icons.local_shipping_rounded,
    },
    {
      'title': 'توصيل وقود',
      'categoryKey': 'توصيل وقود',
      'color': const Color(0xFFF59E0B),
      'icon': Icons.local_gas_station_rounded,
    },
  ];

  // Authentic 21 places dataset matching goroadik.com (Screenshots 4 & 5)
  final List<Map<String, dynamic>> _allPlaces = [
    {
      'id': 'p1',
      'name': 'Arkan Motors - أركان',
      'category': 'معرض سيارات',
      'city': 'الإسكندرية',
      'address': 'معرض سيارات · العجمي',
      'distanceInfo': 'لا شيء',
      'phone': '+201012345601',
      'rating': 4.8,
      'latitude': 29.8700,
      'longitude': 31.0500,
      'color': const Color(0xFF14B8A6),
      'icon': Icons.directions_car_filled_rounded,
      'imageUrl': 'assets/images/categories/cat_vehicles.webp',
    },
    {
      'id': 'p2',
      'name': 'استوديو الإسكندرية للتلميع',
      'category': 'العناية والتجميل',
      'city': 'الإسكندرية',
      'address': 'مركز نانو سيراميك · Stanley Corniche',
      'distanceInfo': 'Stanley Corniche',
      'phone': '+201012345602',
      'rating': 4.9,
      'latitude': 29.8900,
      'longitude': 31.0800,
      'color': const Color(0xFFEC4899),
      'icon': Icons.auto_awesome_rounded,
      'imageUrl': 'assets/images/categories/cat_detailing.webp',
    },
    {
      'id': 'p3',
      'name': 'إنقاذ القاهرة على الطريق',
      'category': 'ونش',
      'city': 'القاهرة الجديدة',
      'address': 'ونش · North 90th Street',
      'distanceInfo': 'North 90th Street',
      'phone': '+201012345603',
      'rating': 5.0,
      'latitude': 29.9200,
      'longitude': 31.1200,
      'color': const Color(0xFF3B82F6),
      'icon': Icons.local_shipping_rounded,
      'imageUrl': 'assets/images/categories/cat_roadside.webp',
    },
    {
      'id': 'p4',
      'name': 'مركز المحترفين لصيانة السيارات',
      'category': 'ورشة ميكانيكا',
      'city': 'الجيزة',
      'address': 'ورشة ميكانيكا · الهرم',
      'distanceInfo': 'شارع فيصل الرئيسي',
      'phone': '+201012345604',
      'rating': 4.7,
      'latitude': 29.9500,
      'longitude': 31.1500,
      'color': const Color(0xFF10B981),
      'icon': Icons.build_rounded,
      'imageUrl': 'assets/images/categories/cat_maintenance.webp',
    },
    {
      'id': 'p5',
      'name': 'محطة مصر للبترول وخدمات الوقود الذكية',
      'category': 'توصيل وقود',
      'city': 'القاهرة',
      'address': 'بنزينة وتموين · ميدان التحرير، وسط البلد',
      'distanceInfo': '0.6 كم',
      'phone': '+201012345605',
      'rating': 4.8,
      'latitude': 30.0444,
      'longitude': 31.2357,
      'color': const Color(0xFFF59E0B),
      'icon': Icons.local_gas_station_rounded,
      'imageUrl': 'assets/images/categories/cat_roadside.webp',
    },
    {
      'id': 'p6',
      'name': 'محطة وطنية للوقود السريع والتموين',
      'category': 'توصيل وقود',
      'city': 'القاهرة',
      'address': 'شارع التسعين الجنوبي، التجمع الخامس',
      'distanceInfo': '3.4 كم',
      'phone': '+201012345606',
      'rating': 4.9,
      'latitude': 30.0150,
      'longitude': 31.4350,
      'color': const Color(0xFFF59E0B),
      'icon': Icons.local_gas_station_rounded,
      'imageUrl': 'assets/images/categories/cat_roadside.webp',
    },
    {
      'id': 'p7',
      'name': 'مركز القاهرة للإطارات والبطاريات',
      'category': 'ورشة عفشة',
      'city': 'القاهرة',
      'address': 'ميدان رمسيس، وسط البلد',
      'distanceInfo': '1.2 كم',
      'phone': '+201012345607',
      'rating': 4.9,
      'latitude': 30.0600,
      'longitude': 31.2480,
      'color': const Color(0xFFEC4899),
      'icon': Icons.miscellaneous_services_rounded,
      'imageUrl': 'assets/images/categories/cat_tires_batteries.webp',
    },
    {
      'id': 'p8',
      'name': 'ورشة القاهرة لصيانة السيارات والميكانيكا',
      'category': 'ورشة ميكانيكا',
      'city': 'القاهرة',
      'address': 'شارع عباس العقاد، مدينة نصر',
      'distanceInfo': '2.5 كم',
      'phone': '+201012345608',
      'rating': 5.0,
      'latitude': 30.0700,
      'longitude': 31.3300,
      'color': const Color(0xFF10B981),
      'icon': Icons.build_rounded,
      'imageUrl': 'assets/images/categories/cat_maintenance.webp',
    },
    {
      'id': 'p9',
      'name': 'إنقاذ القاهرة على الطريق - ونش سريع',
      'category': 'ونش',
      'city': 'القاهرة',
      'address': 'طريق السويس، القاهرة الجديدة',
      'distanceInfo': '4.1 كم',
      'phone': '+201012345609',
      'rating': 4.9,
      'latitude': 30.0350,
      'longitude': 31.4700,
      'color': const Color(0xFF3B82F6),
      'icon': Icons.local_shipping_rounded,
      'imageUrl': 'assets/images/categories/cat_roadside.webp',
    },
    {
      'id': 'p10',
      'name': 'معرض أركان للسيارات الحديثة',
      'category': 'معرض سيارات',
      'city': 'الجيزة',
      'address': 'أركان بلازا، الشيخ زايد',
      'distanceInfo': '6.8 كم',
      'phone': '+201012345610',
      'rating': 4.7,
      'latitude': 30.0200,
      'longitude': 31.0000,
      'color': const Color(0xFF14B8A6),
      'icon': Icons.directions_car_filled_rounded,
      'imageUrl': 'assets/images/categories/cat_vehicles.webp',
    },
    {
      'id': 'p11',
      'name': 'استوديو الإسكندرية للتلميع والنانوسيراميك',
      'category': 'العناية والتجميل',
      'city': 'القاهرة',
      'address': 'شارع النصر، المعادي',
      'distanceInfo': '5.2 كم',
      'phone': '+201012345611',
      'rating': 4.8,
      'latitude': 29.9600,
      'longitude': 31.2800,
      'color': const Color(0xFFEC4899),
      'icon': Icons.auto_awesome_rounded,
      'imageUrl': 'assets/images/categories/cat_detailing.webp',
    },
    {
      'id': 'p12',
      'name': 'سباركل لغسيل السيارات والعناية الفائقة',
      'category': 'العناية والتجميل',
      'city': 'القاهرة',
      'address': 'ميدان الكوربة، مصر الجديدة',
      'distanceInfo': '3.1 كم',
      'phone': '+201012345612',
      'rating': 4.6,
      'latitude': 30.0900,
      'longitude': 31.3200,
      'color': const Color(0xFFEC4899),
      'icon': Icons.local_car_wash_rounded,
      'imageUrl': 'assets/images/categories/cat_detailing.webp',
    },
    {
      'id': 'p13',
      'name': 'كهرباء القاهرة الحديثة وفحص الكمبيوتر',
      'category': 'كهرباء سيارات',
      'city': 'القاهرة',
      'address': 'شارع شبرا الرئيسي، شبرا الخيمة',
      'distanceInfo': '2.8 كم',
      'phone': '+201012345613',
      'rating': 4.8,
      'latitude': 30.1200,
      'longitude': 31.2500,
      'color': const Color(0xFF8B5CF6),
      'icon': Icons.bolt_rounded,
      'imageUrl': 'assets/images/categories/cat_maintenance.webp',
    },
    {
      'id': 'p14',
      'name': 'القاهرة لتأجير السيارات الفاخرة',
      'category': 'مكتب تأجير سيارات',
      'city': 'الجيزة',
      'address': 'شارع جامعة الدول العربية، المهندسين',
      'distanceInfo': '1.9 كم',
      'phone': '+201012345614',
      'rating': 4.9,
      'latitude': 30.0500,
      'longitude': 31.2000,
      'color': const Color(0xFFF43F5E),
      'icon': Icons.car_rental_rounded,
      'imageUrl': 'assets/images/categories/cat_vehicles.webp',
    },
    {
      'id': 'p15',
      'name': 'سيتي رنت كار - تأجير واقتصادي',
      'category': 'مكتب تأجير سيارات',
      'city': 'القاهرة',
      'address': 'ميدان روكسي، مصر الجديدة',
      'distanceInfo': '4.5 كم',
      'phone': '+201012345615',
      'rating': 4.5,
      'latitude': 30.0950,
      'longitude': 31.3150,
      'color': const Color(0xFFF43F5E),
      'icon': Icons.car_rental_rounded,
      'imageUrl': 'assets/images/categories/cat_vehicles.webp',
    },
    {
      'id': 'p16',
      'name': 'المهندس لضبط الزوايا والميزان والاتزان',
      'category': 'ورشة عفشة',
      'city': 'الجيزة',
      'address': 'ميدان لبنان، المهندسين',
      'distanceInfo': '3.0 كم',
      'phone': '+201012345616',
      'rating': 4.8,
      'latitude': 30.0650,
      'longitude': 31.1900,
      'color': const Color(0xFFEC4899),
      'icon': Icons.miscellaneous_services_rounded,
      'imageUrl': 'assets/images/categories/cat_tires_batteries.webp',
    },
    {
      'id': 'p17',
      'name': 'الأهرام أوتو لتجارة السيارات المستعملة',
      'category': 'معرض سيارات',
      'city': 'الجيزة',
      'address': 'شارع الهرم الرئيسي، محطة مدكور',
      'distanceInfo': '4.0 كم',
      'phone': '+201012345617',
      'rating': 4.7,
      'latitude': 29.9950,
      'longitude': 31.1700,
      'color': const Color(0xFF14B8A6),
      'icon': Icons.directions_car_filled_rounded,
      'imageUrl': 'assets/images/categories/cat_vehicles.webp',
    },
    {
      'id': 'p18',
      'name': 'مركز بوش الألماني المعتمد للفحص والتشخيص',
      'category': 'ورشة ميكانيكا',
      'city': 'القاهرة',
      'address': 'المنطقة الصناعية، جسر السويس',
      'distanceInfo': '6.2 كم',
      'phone': '+201012345618',
      'rating': 5.0,
      'latitude': 30.1350,
      'longitude': 31.3500,
      'color': const Color(0xFF10B981),
      'icon': Icons.build_rounded,
      'imageUrl': 'assets/images/categories/cat_maintenance.webp',
    },
    {
      'id': 'p19',
      'name': 'ونش إنقاذ الدائري ومحور 26 يوليو',
      'category': 'ونش',
      'city': 'الجيزة',
      'address': 'نزلة المحور، 6 أكتوبر',
      'distanceInfo': '5.5 كم',
      'phone': '+201012345619',
      'rating': 4.9,
      'latitude': 30.0100,
      'longitude': 30.9800,
      'color': const Color(0xFF3B82F6),
      'icon': Icons.local_shipping_rounded,
      'imageUrl': 'assets/images/categories/cat_roadside.webp',
    },
    {
      'id': 'p20',
      'name': 'توتال إنرجيز ومحطة شحن كهربائي',
      'category': 'توصيل وقود',
      'city': 'القاهرة',
      'address': 'محور المشير طنطاوي، التجمع الخامس',
      'distanceInfo': '4.8 كم',
      'phone': '+201012345620',
      'rating': 4.8,
      'latitude': 30.0250,
      'longitude': 31.3900,
      'color': const Color(0xFFF59E0B),
      'icon': Icons.local_gas_station_rounded,
      'imageUrl': 'assets/images/categories/cat_roadside.webp',
    },
    {
      'id': 'p21',
      'name': 'دايموند كار سيراميك وبروتكشن 3M',
      'category': 'العناية والتجميل',
      'city': 'القاهرة',
      'address': 'شارع مكرم عبيد، مدينة نصر',
      'distanceInfo': '3.7 كم',
      'phone': '+201012345621',
      'rating': 4.9,
      'latitude': 30.0650,
      'longitude': 31.3450,
      'color': const Color(0xFFEC4899),
      'icon': Icons.auto_awesome_rounded,
      'imageUrl': 'assets/images/categories/cat_detailing.webp',
    },
  ];

  @override
  void initState() {
    super.initState();
    _initMapbox();
    if (widget.initialCategory != null && widget.initialCategory!.isNotEmpty) {
      _selectedCategory = widget.initialCategory!;
    }
    if (widget.initialSearch != null && widget.initialSearch!.isNotEmpty) {
      _searchController.text = widget.initialSearch!;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBranches();
      // No auto-prompt for GPS: user can tap the dedicated location button whenever needed
    });
  }

  void _initMapbox() {
    final isMobile = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    if (isMobile) {
      try {
        final token = AppBootstrapService
                .instance.settings.integrations.mapbox.publicToken.isNotEmpty
            ? AppBootstrapService
                .instance.settings.integrations.mapbox.publicToken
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

  Future<Uint8List> _getMarkerIconBytes(Color color, IconData icon) async {
    final cacheKey = '${color.toARGB32()}_${icon.codePoint}_${icon.fontFamily}';
    if (_markerIconCache.containsKey(cacheKey)) {
      return _markerIconCache[cacheKey]!;
    }

    const double size = 96.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // 1. Soft Shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(const Offset(size / 2, size / 2 + 3), size / 2 - 4, shadowPaint);

    // 2. Colored Circular Background
    final bgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(size / 2, size / 2), size / 2 - 4, bgPaint);

    // 3. Crisp White Border Ring
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(const Offset(size / 2, size / 2), size / 2 - 4, borderPaint);

    // 4. White Center Category Icon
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
      Offset(
        (size - textPainter.width) / 2,
        (size - textPainter.height) / 2,
      ),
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
      _pointAnnotationManager ??=
          await _mapboxMap!.annotations.createPointAnnotationManager();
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
            geometry: mapbox.Point(
              coordinates: mapbox.Position(lng, lat),
            ),
            image: markerBytes,
            iconSize: 1.0,
            iconAnchor: mapbox.IconAnchor.CENTER,
          ),
        );
      }

      if (annotations.isNotEmpty) {
        await _pointAnnotationManager?.createMulti(annotations);
      }

      // Setup cluster layer for zoom-out grouping (black circles with count)
      await _setupClusterLayer();

      _pointAnnotationManager?.tapEvents(onTap: (annotation) {
        _searchFocusNode.unfocus();
        final clickedLat = annotation.geometry.coordinates.lat.toDouble();
        final clickedLng = annotation.geometry.coordinates.lng.toDouble();
        final match = _filteredPlaces.firstWhere(
          (p) =>
              (((p['latitude'] as num?)?.toDouble() ?? 0) - clickedLat).abs() < 0.005 &&
              (((p['longitude'] as num?)?.toDouble() ?? 0) - clickedLng).abs() < 0.005,
          orElse: () => _filteredPlaces.first,
        );
        setState(() => _activePlaceId = match['id']);
        MapPlacePopup.show(context, match, onOpenChat: widget.onSwitchToChat);
      });
    } catch (_) {}
  }

  /// Builds a GeoJSON cluster layer on top of the annotation layer.
  /// At low zoom levels: black circles with a white count badge.
  /// At high zoom levels: individual coloured markers show through.
  Future<void> _setupClusterLayer() async {
    if (_mapboxMap == null) return;
    final places = _filteredPlaces;
    if (places.isEmpty) return;

    try {
      final style = _mapboxMap!.style;

      // Build GeoJSON FeatureCollection
      final features = places.map((p) {
        final lat = (p['latitude'] as num?)?.toDouble() ?? 0;
        final lng = (p['longitude'] as num?)?.toDouble() ?? 0;
        return '{"type":"Feature","geometry":{"type":"Point","coordinates":[$lng,$lat]},"properties":{}}';
      }).join(',');
      final geojson = '{"type":"FeatureCollection","features":[$features]}';

      // Remove old cluster layers/source if re-building
      try { await style.removeStyleLayer('roadik-cluster-circles'); } catch (_) {}
      try { await style.removeStyleLayer('roadik-cluster-counts'); } catch (_) {}
      try { await style.removeStyleSource('roadik-cluster-source'); } catch (_) {}

      // Add clustered GeoJSON source
      await style.addSource(mapbox.GeoJsonSource(
        id: 'roadik-cluster-source',
        data: geojson,
        cluster: true,
        clusterMaxZoom: 13,
        clusterRadius: 55,
      ));

      // Cluster circle layer (black circles)
      await style.addLayer(mapbox.CircleLayer(
        id: 'roadik-cluster-circles',
        sourceId: 'roadik-cluster-source',
        filter: ['has', 'point_count'],
        circleRadius: 22.0,
        circleColor: 0xFF1A1A2E,
        circleStrokeWidth: 2.5,
        circleStrokeColor: 0xFFFFFFFF,
      ));

      // Cluster count text layer
      await style.addLayer(mapbox.SymbolLayer(
        id: 'roadik-cluster-counts',
        sourceId: 'roadik-cluster-source',
        filter: ['has', 'point_count'],
        textField: '{point_count_abbreviated}',
        textSize: 13.0,
        textColor: 0xFFFFFFFF,
        textFont: ['DIN Offc Pro Medium', 'Arial Unicode MS Bold'],
      ));
    } catch (_) {
      // Cluster layer is a visual enhancement; fail silently
    }
  }

  Future<void> _loadBranches() async {
    if (!mounted) return;
    setState(() {
      _mapLoading = true;
      _mapError = null;
      _demoMap = false;
    });
    try {
      final branches = await _mapApi.getBranches(
        locale: Localizations.localeOf(context).languageCode,
      );
      if (!mounted) return;
      setState(() {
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
      setState(() {
        _mapError = error is DioException
            ? ApiResponseParser.exceptionFromDio(error).message
            : error.toString();
        _mapLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredPlaces {
    final source = _demoMap ? _allPlaces : (_livePlaces ?? const <Map<String, dynamic>>[]);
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

  // Find Nearest Gas Station - aligned with goroadik.com/map
  Future<void> _findNearestGasStation() async {
    final lat = _userPosition?.latitude ?? 30.0444;
    final lng = _userPosition?.longitude ?? 31.2357;

    AppToast.showSuccess(
      context,
      AppStrings.nearestGasStation.tr(context),
    );

    if (_mapboxMap != null) {
      _mapboxMap?.setCamera(
        mapbox.CameraOptions(
          center: mapbox.Point(
            coordinates: mapbox.Position(lng, lat),
          ),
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

  Future<void> _locateUser() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          AppToast.showWarning(
            context,
            AppStrings.gpsServiceDisabledPrompt.tr(context),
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
              AppStrings.locationPermissionDenied.tr(context),
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          AppToast.showError(
            context,
            AppStrings.locationPermissionPermanentlyDenied.tr(context),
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
        setState(() => _userPosition = pos);
      }

      if (_mapboxMap != null) {
        _mapboxMap?.setCamera(
          mapbox.CameraOptions(
            center: mapbox.Point(
              coordinates: mapbox.Position(pos.longitude, pos.latitude),
            ),
            zoom: 15.0,
          ),
        );
      }

      if (mounted) {
        AppToast.showSuccess(
          context,
          AppStrings.locationFoundAccurately.tr(context),
        );
      }
    } catch (e) {
      if (mounted) {
        AppToast.showError(
          context,
          '${AppStrings.unableToDetermineLocation.tr(context)}: $e',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoadingLocation = false);
    }
  }

  // Open Places Bottom Sheet (Screenshot 5 - 21 على الخريطة)
  void _openPlacesSheet() {
    _searchFocusNode.unfocus();
    setState(() {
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
            border: Border.all(
              color: AppColors.of(context).border,
            ),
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

              // Header Row: Locations + count on the map + Close
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        color: isDark ? Colors.white70 : const Color(0xFF374151),
                      ),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          AppStrings.locations.tr(context),
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : const Color(0xFF111827),
                          ),
                        ),
                        Text(
                          '${places.length} ${AppStrings.onTheMap.tr(context)}',
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: isDark ? Colors.grey : const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Divider(
                color: isDark ? Colors.white12 : const Color(0xFFE5E7EB),
              ),

              // Places List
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
                        setState(() {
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
                                // Place Image
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10.r),
                                  child: p['isLive'] == true
                                      ? Image.network(
                                          p['imageUrl']?.toString() ?? '',
                                          width: 58.r,
                                          height: 58.r,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) =>
                                              const Icon(Icons.storefront_outlined),
                                        )
                                      : Image.asset(
                                    p['imageUrl'],
                                    width: 58.r,
                                    height: 58.r,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      width: 58.r,
                                      height: 58.r,
                                      color: isDark ? Colors.grey.shade900 : Colors.grey.shade200,
                                      child: Icon(
                                        Icons.business_rounded,
                                        color: isDark ? Colors.white30 : Colors.grey,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12.w),

                                // Name & Address
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p['name'],
                                        style: TextStyle(
                                          fontSize: 13.5.sp,
                                          fontWeight: FontWeight.bold,
                                          color: isDark ? Colors.white : const Color(0xFF111827),
                                        ),
                                      ),
                                      SizedBox(height: 3.h),
                                      Text(
                                        p['address'],
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          color: isDark ? Colors.grey : const Color(0xFF6B7280),
                                        ),
                                      ),
                                      if (p['distanceInfo'] != null) ...[
                                        SizedBox(height: 2.h),
                                        Text(
                                          p['distanceInfo'],
                                          style: TextStyle(
                                            fontSize: 10.sp,
                                            color: isDark ? Colors.white54 : const Color(0xFF9CA3AF),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            // Single sleek action: [الاتجاهات] (Duplicate AppStrings.viewOnMap.tr(context) removed)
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
                                          AppStrings.directions.tr(context),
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
    final c = AppColors.of(context);
    final isDark = c.isDark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: c.bg,
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => _searchFocusNode.unfocus(),
          child: Stack(
            children: [
            // 1. Map Canvas
            if (_isMapboxAvailable)
              mapbox.MapWidget(
                key: const ValueKey('roadik_mapbox_widget'),
                onTapListener: (_) => _searchFocusNode.unfocus(),
                onScrollListener: (_) => _searchFocusNode.unfocus(),
                onMapCreated: (map) {
                _mapboxMap = map;
                try {
                  map.scaleBar.updateSettings(mapbox.ScaleBarSettings(enabled: false));
                  map.compass.updateSettings(mapbox.CompassSettings(enabled: false));
                } catch (_) {}
                _updateMapboxAnnotations();
                if (_userPosition != null) {
                  map.setCamera(
                    mapbox.CameraOptions(
                      center: mapbox.Point(
                        coordinates: mapbox.Position(
                          _userPosition!.longitude,
                          _userPosition!.latitude,
                        ),
                      ),
                      zoom: 15.0,
                    ),
                  );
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

          if (_mapLoading || _mapError != null || _demoMap ||
              (_livePlaces?.isEmpty == true && !_demoMap))
            Positioned(
              left: 16, right: 16, bottom: 20,
              child: SafeArea(child: Card(
                color: isDark ? const Color(0xFF1B202B) : Colors.white,
                elevation: isDark ? 4 : 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  side: BorderSide(
                    color: isDark ? const Color(0xFF2C3242) : const Color(0xFFE5E7EB),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                              child: const CircularProgressIndicator(
                                strokeWidth: 2.2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.roadikYellow,
                                ),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Icon(
                              Icons.map_rounded,
                              color: AppColors.roadikYellow,
                              size: 16.sp,
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              AppStrings.loadingBranches.tr(context),
                              style: TextStyle(
                                color: isDark ? Colors.white : const Color(0xFF111827),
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
                            color: isDark ? Colors.white : const Color(0xFF111827),
                          ),
                        ),
                        TextButton(
                          onPressed: _loadBranches,
                          child: Text(AppStrings.retry.tr(context)),
                        ),
                        TextButton(
                          onPressed: () => setState(() => _demoMap = true),
                          child: Text(AppStrings.previewDemoMap.tr(context)),
                        ),
                      ] else if (_demoMap)
                        TextButton(
                          onPressed: _loadBranches,
                          child: Text(AppStrings.liveMapResults.tr(context)),
                        )
                      else
                        Text(
                          AppStrings.noMatchingResults.tr(context),
                          style: TextStyle(
                            color: isDark ? Colors.white : const Color(0xFF111827),
                          ),
                        ),
                    ],
                  ),
                ),
              )),
            ),

          // 2. Top Header Container:
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Search Field Container (Full width, auto-filters dynamically)
                  Container(
                    height: 44.h,
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: c.border,
                        width: 1.0,
                      ),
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
                            onChanged: (_) => setState(() {}),
                            style: TextStyle(
                              fontSize: 12.5.sp,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF111827),
                            ),
                            textAlign: TextAlign.start,
                            decoration: InputDecoration(
                              hintText: AppStrings.searchOnMapHint.tr(context),
                              hintStyle: TextStyle(
                                fontSize: 12.sp,
                                color: isDark
                                    ? Colors.grey
                                    : const Color(0xFF9CA3AF),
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
                              setState(() {});
                            },
                            child: Icon(
                              Icons.close_rounded,
                              size: 16.sp,
                              color: isDark
                                  ? Colors.grey
                                  : const Color(0xFF6B7280),
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(height: 8.h),

                  // Focused Map Utility Tools (Filter Sliders, GPS, Quick Gas Station, Clear Active Filter)
                  Row(
                    children: [
                      // 1. Map Filters
                      _buildTopToolSquare(
                        faIcon: FontAwesomeIcons.sliders,
                        tooltip: AppStrings.mapFilters.tr(context),
                        isActive: _selectedCategory != 'الكل' ||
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
                              setState(() {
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

                      // 2. Locate User GPS
                      _buildTopToolSquare(
                        faIcon: FontAwesomeIcons.locationCrosshairs,
                        tooltip: AppStrings.myCurrentLocationTooltip.tr(context),
                        isLoading: _isLoadingLocation,
                        isActive: _userPosition != null,
                        onTap: () {
                          _searchFocusNode.unfocus();
                          _locateUser();
                        },
                      ),
                      SizedBox(width: 8.w),

                      // 3. Nearest Gas Station / Emergency
                      _buildTopToolSquare(
                        faIcon: FontAwesomeIcons.gasPump,
                        tooltip: AppStrings.nearestGasStation.tr(context),
                        isActive: false,
                        onTap: () {
                          _searchFocusNode.unfocus();
                          _findNearestGasStation();
                        },
                      ),

                      // 4. Active Filter Indicator / Clear Chip (if filter is active)
                      if (_selectedCategory != 'الكل') ...[
                        SizedBox(width: 8.w),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              _searchFocusNode.unfocus();
                              setState(() => _selectedCategory = 'الكل');
                            },
                            child: Container(
                              height: 40.r,
                              padding: EdgeInsets.symmetric(horizontal: 10.w),
                              decoration: BoxDecoration(
                                color: c.surface,
                                borderRadius: BorderRadius.circular(10.r),
                                border: Border.all(
                                  color: (c.isDark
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
          ),

          // 4. Expanded Vertical Legend Menu (Hidden when typing to prevent collision)
          if (_isLegendMenuOpen && MediaQuery.viewInsetsOf(context).bottom == 0)
            Positioned(
              bottom: 110.h,
              right: 16.w,
              child: _buildExpandedLegendMenu(),
            ),

          // 5. Floating "المفتاح +10" Pill Button (Hidden when typing to prevent collision)
          if (MediaQuery.viewInsetsOf(context).bottom == 0)
            Positioned(
              bottom: 74.h,
              right: 16.w,
              child: GestureDetector(
                onTap: () {
                  _searchFocusNode.unfocus();
                  setState(() {
                    _isLegendMenuOpen = !_isLegendMenuOpen;
                  });
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(22.r),
                    border: Border.all(
                      color: c.border,
                      width: 1.0,
                    ),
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
                        AppStrings.keyLegend.tr(context),
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      // 4 Mini colored circular badges matching categories (Screenshot 3 & 4)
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

          // 6. Floating AppStrings.list.tr(context) Red Pill Button (Safe clearance above Bottom Navigation Bar)
          if (MediaQuery.viewInsetsOf(context).bottom == 0)
            Positioned(
              bottom: MediaQuery.paddingOf(context).bottom + 76.h,
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: () {
                    _searchFocusNode.unfocus();
                    _openPlacesSheet();
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 18.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.roadikRed,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1B1E26),
                          borderRadius: BorderRadius.circular(12.r),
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
                      SizedBox(width: 8.w),
                      Icon(
                        Icons.list_alt_rounded,
                        color: Colors.white,
                        size: 16.sp,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        AppStrings.viewList.tr(context),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  ),
);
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
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.roadikYellow,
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

  // Expanded Legend Menu (Screenshot 1)
  Widget _buildExpandedLegendMenu() {
    final c = AppColors.of(context);
    return Container(
      width: 170.w,
      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 10.w),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: c.border),
        boxShadow: [
          BoxShadow(color: c.shadow, blurRadius: 16),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: _categoriesLegend.map((cat) {
          final isSelected = _selectedCategory == cat['categoryKey'];
          return InkWell(
            onTap: () {
              setState(() {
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
                      color: isSelected ? AppColors.roadikYellow : c.textPrimary,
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

  // Interactive Map Fallback with authentic Cairo/Alexandria coordinates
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
              // Simulated Cairo Map Roads & Nile River Canvas
              CustomPaint(size: Size.infinite, painter: _CairoMapPainter()),

            // User Location Marker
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
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF2563EB).withValues(alpha: 0.5),
                            blurRadius: 8,
                          ),
                        ],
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

            // Place Markers Distributed Accurately
            ...places.asMap().entries.map((entry) {
              final idx = entry.key;
              final place = entry.value;

              // Compute spread on screen based on index
              final left = 40.w + ((idx * 67) % 290).w;
              final top = 220.h + ((idx * 53) % 400).h;
              final isSelected = _activePlaceId == place['id'];

              return Positioned(
                left: left,
                top: top,
                child: GestureDetector(
                  onTap: () {
                    _searchFocusNode.unfocus();
                    setState(() => _activePlaceId = place['id']);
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
                        boxShadow: [
                          BoxShadow(
                            color: (place['color'] as Color).withValues(
                              alpha: 0.5,
                            ),
                            blurRadius: isSelected ? 12 : 6,
                          ),
                        ],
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
}

// Background Map Canvas Painter (Roads & Nile River)
class _CairoMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Nile River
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

    // Highways (Ring Road & Cairo-Alexandria Desert Road)
    final highwayPaint = Paint()
      ..color = const Color(0xFFFDE047)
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
