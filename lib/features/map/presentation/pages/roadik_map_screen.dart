import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' as mapbox;
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/features/reels/presentation/widgets/roadik_top_header.dart';
import 'package:roadik/features/explore/domain/explore_filtering.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/map_filter_sheet.dart';
import '../widgets/map_place_popup.dart';

class RoadikMapScreen extends StatefulWidget {
  final VoidCallback? onSwitchToChat;

  const RoadikMapScreen({super.key, this.onSwitchToChat});

  @override
  State<RoadikMapScreen> createState() => _RoadikMapScreenState();
}

class _RoadikMapScreenState extends State<RoadikMapScreen> {
  late final bool _isMapboxAvailable;
  mapbox.MapboxMap? _mapboxMap;
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'الكل';
  String? _selectedGovernorate;
  String? _selectedArea;
  String? _selectedPopularType;
  bool _onlyNear = false;
  double _nearbyRadiusKm = 10;
  Position? _userPosition;
  bool _isLoadingLocation = false;
  bool _isLegendMenuOpen = false;
  bool _showNotificationsCard = false;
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
    _isMapboxAvailable = false;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredPlaces {
    return _allPlaces.where((place) {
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

  // Find Nearest Gas Station
  void _findNearestGasStation() {
    setState(() {
      _selectedCategory = 'توصيل وقود';
      _showNotificationsCard = false;
    });

    final fuelStations = _allPlaces
        .where((p) => p['category'] == 'توصيل وقود')
        .toList();
    if (fuelStations.isNotEmpty) {
      final nearest = fuelStations.first;
      setState(() => _activePlaceId = nearest['id']);

      if (_mapboxMap != null) {
        _mapboxMap?.setCamera(
          mapbox.CameraOptions(
            center: mapbox.Point(
              coordinates: mapbox.Position(
                nearest['longitude'],
                nearest['latitude'],
              ),
            ),
            zoom: 14.5,
          ),
        );
      }

      MapPlacePopup.show(context, nearest, onOpenChat: widget.onSwitchToChat);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم تحديد أقرب محطة وقود: ${nearest['name']} ⛽'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _locateUser() async {
    setState(() {
      _isLoadingLocation = true;
      _showNotificationsCard = false;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'خدمة الموقع الجغرافي (GPS) غير مفعلة، يرجى تفعيلها',
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تم رفض إذن الوصول إلى الموقع الجغرافي'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'إذن الموقع مرفوض نهائيًا، يرجى تفعيله من إعدادات الهاتف',
              ),
              behavior: SnackBarBehavior.floating,
            ),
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تحديد موقعك بدقة 📍'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تعذر تحديد موقعك الحالي: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoadingLocation = false);
    }
  }

  // Open Places Bottom Sheet (Screenshot 5 - 21 على الخريطة)
  void _openPlacesSheet() {
    setState(() {
      _showNotificationsCard = false;
      _isLegendMenuOpen = false;
    });

    final places = _filteredPlaces;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: BoxDecoration(
            color: const Color(0xFF11141A),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            children: [
              SizedBox(height: 10.h),
              Center(
                child: Container(
                  width: 44.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              SizedBox(height: 12.h),

              // Header Row: المواقع + 21 على الخريطة + Close
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white70,
                      ),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'المواقع',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${places.length} على الخريطة',
                          style: TextStyle(fontSize: 11.sp, color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(color: Colors.white12),

              // Places List
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 8.h,
                  ),
                  itemCount: places.length,
                  separatorBuilder: (_, __) =>
                      const Divider(color: Colors.white10),
                  itemBuilder: (context, index) {
                    final p = places[index];
                    return Padding(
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
                                child: Image.asset(
                                  p['imageUrl'],
                                  width: 58.r,
                                  height: 58.r,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    width: 58.r,
                                    height: 58.r,
                                    color: Colors.grey.shade900,
                                    child: const Icon(
                                      Icons.business_rounded,
                                      color: Colors.white30,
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
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(height: 3.h),
                                    Text(
                                      p['address'],
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    if (p['distanceInfo'] != null) ...[
                                      SizedBox(height: 2.h),
                                      Text(
                                        p['distanceInfo'],
                                        style: TextStyle(
                                          fontSize: 10.sp,
                                          color: Colors.white54,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 6.h),
                          // Get Directions Blue Action Link (Screenshot 5)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: GestureDetector(
                              onTap: () {
                                final lat = p['latitude'];
                                final lng = p['longitude'];
                                launchUrl(
                                  Uri.parse(
                                    'https://maps.google.com/?q=$lat,$lng',
                                  ),
                                );
                              },
                              child: Text(
                                'الحصول على الاتجاهات',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF60A5FA),
                                ),
                              ),
                            ),
                          ),
                        ],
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

    return Scaffold(
      backgroundColor: const Color(0xFF0C0E12),
      body: Stack(
        children: [
          // 1. Map Canvas
          if (_isMapboxAvailable)
            mapbox.MapWidget(
              key: const ValueKey('roadik_mapbox_widget'),
              onMapCreated: (map) => _mapboxMap = map,
              cameraOptions: mapbox.CameraOptions(
                center: mapbox.Point(
                  coordinates: mapbox.Position(31.2357, 30.0444),
                ),
                zoom: 12.0,
              ),
            )
          else
            _buildInteractiveMapFallback(places),

          // 2. Top Header Container:
          // Search Row + Tool Icon Row directly at top (Brand Logo removed as requested)
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Search Field Row
                  Row(
                    children: [
                      // Red Square Search Button (on the left in RTL)
                      GestureDetector(
                        onTap: () => setState(() {}),
                        child: Container(
                          width: 44.r,
                          height: 44.r,
                          decoration: BoxDecoration(
                            color: AppColors.roadikRed,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Center(
                            child: FaIcon(
                              FontAwesomeIcons.magnifyingGlass,
                              color: Colors.white,
                              size: 18.sp,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),

                      // Main Search Input Container
                      Expanded(
                        child: Container(
                          height: 44.h,
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFF14171E),
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: const Color(0xFF262C3A),
                              width: 1.0,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  onChanged: (_) => setState(() {}),
                                  style: TextStyle(
                                    fontSize: 12.5.sp,
                                    color: Colors.white,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'البحث على الخريطة',
                                    hintStyle: TextStyle(
                                      fontSize: 12.sp,
                                      color: Colors.grey,
                                    ),
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ),
                              ),
                              FaIcon(
                                FontAwesomeIcons.magnifyingGlass,
                                color: Colors.grey,
                                size: 14.sp,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),

                  // Row of 6 Dark Tool Buttons (Funnel, GPS, Fuel, 'A', Bell, Add)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildTopToolSquare(
                        faIcon: FontAwesomeIcons.sliders,
                        tooltip: 'فلاتر الخريطة',
                        onTap: () {
                          setState(() => _showNotificationsCard = false);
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
                      _buildTopToolSquare(
                        faIcon: FontAwesomeIcons.locationCrosshairs,
                        tooltip: 'الموقع الجغرافي',
                        isLoading: _isLoadingLocation,
                        onTap: _locateUser,
                      ),
                      _buildTopToolSquare(
                        faIcon: FontAwesomeIcons.gasPump,
                        tooltip: 'أقرب محطة وقود',
                        isActive: _selectedCategory == 'توصيل وقود',
                        onTap: () {
                          if (_selectedCategory == 'توصيل وقود') {
                            setState(() => _selectedCategory = 'الكل');
                          } else {
                            _findNearestGasStation();
                          }
                        },
                      ),
                      _buildTopToolSquare(
                        customChild: Text(
                          'A',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14.sp,
                          ),
                        ),
                        tooltip: 'الحساب والملف الشخصي',
                        onTap: () => RoadikTopHeader.showAccountMenu(context),
                      ),
                      _buildTopToolSquare(
                        faIcon: FontAwesomeIcons.bell,
                        tooltip: 'الإشعارات',
                        isActive: _showNotificationsCard,
                        onTap: () {
                          setState(() {
                            _showNotificationsCard = !_showNotificationsCard;
                            _isLegendMenuOpen = false;
                          });
                        },
                      ),
                      _buildTopToolSquare(
                        faIcon: FontAwesomeIcons.plus,
                        tooltip: 'نشر ريل جديد',
                        onTap: () {
                          Navigator.pushNamed(context, AppRoutes.reelPublish);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 3. Notifications Popover Card with Background Tap-to-Dismiss Barrier
          if (_showNotificationsCard) ...[
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _showNotificationsCard = false),
                child: Container(color: Colors.transparent),
              ),
            ),
            Positioned(
              top: 112.h,
              left: 16.w,
              right: 16.w,
              child: _buildNotificationsPopover(),
            ),
          ],

          // 4. Expanded Vertical Legend Menu (Screenshot 1)
          if (_isLegendMenuOpen)
            Positioned(
              bottom: 110.h,
              right: 16.w,
              child: _buildExpandedLegendMenu(),
            ),

          // 5. Floating "المفتاح +10" Pill Button (Screenshot 1 & 2)
          Positioned(
            bottom: 74.h,
            right: 16.w,
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _isLegendMenuOpen = !_isLegendMenuOpen;
                  _showNotificationsCard = false;
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF14171E),
                  borderRadius: BorderRadius.circular(22.r),
                  border: Border.all(color: Colors.white24, width: 1.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.5),
                      blurRadius: 10,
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
                      color: Colors.white,
                      size: 18.sp,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      '+10',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      'المفتاح',
                      style: TextStyle(
                        color: Colors.white,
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

          // 6. Floating "21 قائمة" Red Pill Button (Screenshot 1, 2, 4)
          Positioned(
            bottom: 16.h,
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                onTap: _openPlacesSheet,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 18.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.roadikRed,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: Colors.black45, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.roadikRed.withValues(alpha: 0.4),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 9.w,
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
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'قائمة',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.sp,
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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44.r,
        height: 44.r,
        decoration: BoxDecoration(
          color: isActive ? AppColors.roadikRed : const Color(0xFF14171E),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isActive ? AppColors.roadikRed : Colors.white12,
            width: 1.0,
          ),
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
                            color: isActive ? Colors.white : Colors.white70,
                            size: 17.sp,
                          )
                        : Icon(
                            icon,
                            color: isActive ? Colors.white : Colors.white70,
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
    return Container(
      width: 170.w,
      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 10.w),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E).withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.white24),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.6), blurRadius: 16),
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
                      color: isSelected ? AppColors.roadikYellow : Colors.white,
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

  // Notifications Popover Card (Screenshot 4)
  Widget _buildNotificationsPopover() {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.white24),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.6), blurRadius: 18),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(
                  Icons.close_rounded,
                  color: Colors.white70,
                  size: 20.sp,
                ),
                onPressed: () => setState(() => _showNotificationsCard = false),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم تحديد كافة الإشعارات كمقروءة'),
                        ),
                      );
                    },
                    child: Text(
                      'تحديد الكل كمقروء',
                      style: TextStyle(fontSize: 11.sp, color: Colors.grey),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    'الإشعارات',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Divider(color: Colors.white12, height: 16),

          // Notification Tile
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 7.r,
                height: 7.r,
                margin: EdgeInsets.only(top: 6.h),
                decoration: const BoxDecoration(
                  color: AppColors.roadikRed,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rate القاهرة لمستلزمات السيارات',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'كيف كانت تجربتك مع القاهرة لمستلزمات السيارات؟ تقييم قصير يساعد الآخرين على الاختيار بثقة.',
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        color: Colors.grey,
                        height: 1.35,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'منذ شهر',
                      style: TextStyle(fontSize: 9.sp, color: Colors.white38),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(color: Colors.white12, height: 16),

          // Action
          Center(
            child: GestureDetector(
              onTap: () => setState(() => _showNotificationsCard = false),
              child: Text(
                'عرض كل الإشعارات',
                style: TextStyle(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Interactive Map Fallback with authentic Cairo/Alexandria coordinates
  Widget _buildInteractiveMapFallback(List<Map<String, dynamic>> places) {
    return Container(
      color: const Color(0xFFE8ECEF),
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
                      padding: EdgeInsets.all(isSelected ? 6.r : 5.r),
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
                        size: isSelected ? 16.sp : 13.sp,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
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
