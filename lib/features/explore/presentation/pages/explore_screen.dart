import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/home/presentation/widgets/roadik_categories_grid.dart';
import 'package:roadik/features/home/presentation/widgets/roadik_drawer.dart';
import 'package:roadik/features/reels/presentation/widgets/tiktok_style_reel_player.dart';
import 'package:roadik/features/reels/data/reel_demo_media.dart';
import 'package:roadik/features/reels/services/reel_cache_service.dart';
import 'package:roadik/features/explore/domain/explore_filtering.dart';

class VerifiedBusinessItem {
  final String id;
  final String name;
  final String categoryName;
  final String categoryId;
  final String subCategory;
  final String city;
  final String rating;
  final String reviewsCount;
  final String logoText;
  final Color logoBg;
  final bool isVerified;

  const VerifiedBusinessItem({
    required this.id,
    required this.name,
    required this.categoryName,
    required this.categoryId,
    required this.subCategory,
    required this.city,
    required this.rating,
    required this.reviewsCount,
    required this.logoText,
    required this.logoBg,
    this.isVerified = true,
  });
}

class ExploreScreen extends StatefulWidget {
  final RoadikCategoryItem? initialCategory;
  final String initialFocus; // 'businesses', 'reels'
  final String? initialCategorySlug;
  final String? initialVehicleBrand;

  const ExploreScreen({
    super.key,
    this.initialCategory,
    this.initialFocus = 'reels',
    this.initialCategorySlug,
    this.initialVehicleBrand,
  });

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();

  RoadikCategoryItem? _selectedMainCategory;
  String _selectedSubcategory = 'all';
  String _selectedViewTab = 'الريلات';
  String _searchQuery = '';

  // Instagram-style Filter options
  String _sortOption = 'latest'; // 'latest', 'views', 'likes'
  String _filterCategory = 'all';
  bool _verifiedOnly = false;
  String? _vehicleMake;
  String? _vehicleModel;
  String? _vehicleYear;
  String? _vehicleGeneration;
  String? _vehicleTrim;

  bool get _hasActiveFilters =>
      _sortOption != 'latest' ||
      _filterCategory != 'all' ||
      _verifiedOnly ||
      _vehicleMake != null;

  String _t(String key) => AppLocalizations.of(context)?.translate(key) ?? key;

  static const List<Map<String, String>> _allQuickSubcategories = [
    {'id': 'all', 'nameAr': 'الكل'},
    {'id': 'towing', 'nameAr': 'ونش وإنقاذ'},
    {'id': 'mobile-battery', 'nameAr': 'بطارية متنقلة'},
    {'id': 'fuel-delivery', 'nameAr': 'توصيل وقود'},
    {'id': 'mechanics', 'nameAr': 'ميكانيكا'},
    {'id': 'electrical', 'nameAr': 'كهرباء'},
    {'id': 'car-wash', 'nameAr': 'غسيل وتلميع'},
    {'id': 'nano-ceramic', 'nameAr': 'نانو سيراميك'},
    {'id': 'ppf-wrap', 'nameAr': 'أفلام PPF'},
    {'id': 'tires', 'nameAr': 'إطارات وبطاريات'},
    {'id': 'buy-new-vehicle', 'nameAr': 'معارض وسيارات'},
    {'id': 'accessories', 'nameAr': 'كماليات وزيوت'},
  ];

  static final Map<String, RoadikCategoryItem> _categoryMap = {
    for (final c in RoadikCategoriesGrid.categories) c.id: c,
  };

  // Authentic Verified Businesses dataset matching Screenshots 3, 4, 5 Batch 1 & Screenshot 2 Batch 2
  static const List<VerifiedBusinessItem> _allBusinesses = [
    // Maintenance
    VerifiedBusinessItem(
      id: 'b1',
      name: 'ورشة القاهرة للسيارات',
      categoryName: 'ورشة ميكانيكا',
      categoryId: 'maintenance-repair',
      subCategory: 'mechanics',
      city: 'مدينة نصر',
      rating: '5.0',
      reviewsCount: '1',
      logoText: 'SILVER EDGE',
      logoBg: Color(0xFF2C3240),
    ),
    VerifiedBusinessItem(
      id: 'b2',
      name: 'كهرباء القاهرة للسيارات',
      categoryName: 'كهرباء سيارات',
      categoryId: 'maintenance-repair',
      subCategory: 'electrical',
      city: 'المعادي',
      rating: '',
      reviewsCount: '',
      logoText: 'WORKSHOP',
      logoBg: Colors.white,
    ),
    VerifiedBusinessItem(
      id: 'b3',
      name: 'مركز أكتوبر للعفشة',
      categoryName: 'ورشة عفشة',
      categoryId: 'maintenance-repair',
      subCategory: 'suspension',
      city: 'السادس من أكتوبر',
      rating: '',
      reviewsCount: '',
      logoText: 'SUPERIOR',
      logoBg: Color(0xFF1E2430),
    ),
    VerifiedBusinessItem(
      id: 'b4',
      name: 'صيانة نصر الشاملة',
      categoryName: 'ورشة ميكانيكا',
      categoryId: 'maintenance-repair',
      subCategory: 'mechanics',
      city: 'مدينة نصر',
      rating: '',
      reviewsCount: '',
      logoText: 'PRECISION',
      logoBg: Color(0xFF161922),
    ),

    // Roadside Assistance
    VerifiedBusinessItem(
      id: 'b5',
      name: 'إنقاذ القاهرة على الطريق',
      categoryName: 'ونش',
      categoryId: 'roadside-assistance',
      subCategory: 'towing',
      city: 'القاهرة الجديدة',
      rating: '',
      reviewsCount: '',
      logoText: 'BRAND NAME',
      logoBg: Color(0xFF262A34),
    ),
    VerifiedBusinessItem(
      id: 'b6',
      name: 'دلتا للسحب والنقل',
      categoryName: 'ونش',
      categoryId: 'roadside-assistance',
      subCategory: 'towing',
      city: 'الجيزة',
      rating: '5.0',
      reviewsCount: '5',
      logoText: 'AUTOGARAGE',
      logoBg: Color(0xFF1C2028),
    ),
    VerifiedBusinessItem(
      id: 'b7',
      name: 'ونش سريع الإسكندرية',
      categoryName: 'ونش',
      categoryId: 'roadside-assistance',
      subCategory: 'towing',
      city: 'العجمي',
      rating: '4.8',
      reviewsCount: '3',
      logoText: 'TOW TRUCK',
      logoBg: Color(0xFF1E2838),
    ),

    // Products
    VerifiedBusinessItem(
      id: 'b8',
      name: 'القاهرة لمستلزمات السيارات',
      categoryName: 'مركز زيوت وفلاتر',
      categoryId: 'products',
      subCategory: 'oils',
      city: 'مدينة نصر',
      rating: '',
      reviewsCount: '',
      logoText: 'BRAND',
      logoBg: Color(0xFF222632),
    ),
    VerifiedBusinessItem(
      id: 'b9',
      name: 'بطاريات القاهرة السريعة',
      categoryName: 'محل بطاريات',
      categoryId: 'products',
      subCategory: 'batteries',
      city: 'السادس من أكتوبر',
      rating: '',
      reviewsCount: '',
      logoText: 'MOTORZ',
      logoBg: Color(0xFF1B1F2A),
    ),

    // Vehicles
    VerifiedBusinessItem(
      id: 'b10',
      name: 'معرض أركان للسيارات الحديثة',
      categoryName: 'معرض سيارات',
      categoryId: 'vehicles',
      subCategory: 'buy-new-vehicle',
      city: 'أركان بلازا، الشيخ زايد',
      rating: '4.9',
      reviewsCount: '8',
      logoText: 'ARKAN',
      logoBg: Color(0xFF1C2434),
    ),
  ];

  // Instagram-style Reels Items
  final List<Map<String, dynamic>> _reelsItems = [
    {
      'id': '1',
      'title': 'Mercedes-Benz C-Class 2023 زيرو',
      'category': 'vehicles',
      'subCategory': 'buy-new-vehicle',
      'authorName': 'معارض أركان',
      'authorCategory': 'معارض وسيارات',
      'imagePath': 'assets/images/reels/reel_new_cars.webp',
      'views': '18.4K',
      'likes': 1240,
      'make': 'mercedes',
      'model': 'c-class',
      'year': '2023',
      'generation': 'w206',
      'trim': 'amg-line',
      'verified': true,
    },
    {
      'id': '2',
      'title': 'سحب آمن لسيارة برافعة هيدروليك دون خدش',
      'category': 'roadside-assistance',
      'subCategory': 'towing',
      'authorName': 'إنقاذ القاهرة على الطريق',
      'authorCategory': 'ونش وإنقاذ',
      'imagePath': 'assets/images/reels/reel_roadside.webp',
      'views': '29.1K',
      'likes': 2890,
      'verified': true,
    },
    {
      'id': '3',
      'title': 'فحص نيسان باترول 2020 على 120 نقطة فحص',
      'category': 'vehicles',
      'subCategory': 'buy-used-vehicle',
      'authorName': 'معرض الأهرام أوتو',
      'authorCategory': 'سيارات مستعملة',
      'imagePath': 'assets/images/reels/reel_used_cars.webp',
      'views': '14.2K',
      'likes': 980,
      'make': 'nissan',
      'model': 'patrol',
      'year': '2020',
      'generation': 'y62',
      'trim': 'titanium',
      'verified': true,
    },
    {
      'id': '4',
      'title': 'تغليف نانو سيراميك 9H وفيلم PPF',
      'category': 'detailing-protection',
      'subCategory': 'ppf-wrap',
      'authorName': 'سباركل كار ديتيلنج',
      'authorCategory': 'حماية وتلميع',
      'imagePath': 'assets/images/reels/reel_ppf.webp',
      'views': '41.8K',
      'likes': 4150,
      'verified': false,
    },
    {
      'id': '5',
      'title': 'برمجة كمبيوتر وحساسات وفحص شورت كهرباء',
      'category': 'maintenance-repair',
      'subCategory': 'electrical',
      'authorName': 'كهرباء القاهرة للسيارات',
      'authorCategory': 'كهرباء سيارات',
      'imagePath': 'assets/images/reels/reel_electrical.webp',
      'views': '9.6K',
      'likes': 620,
      'verified': true,
    },
    {
      'id': '6',
      'title': 'تركيب بطاريات فارتا وبوش الألمانية مع الضمان',
      'category': 'tires-batteries',
      'subCategory': 'batteries',
      'authorName': 'المركز الدولي للبطاريات',
      'authorCategory': 'إطارات وبطاريات',
      'imagePath': 'assets/images/reels/reel_batteries.webp',
      'views': '22.0K',
      'likes': 1530,
      'verified': true,
    },
    {
      'id': '7',
      'title': 'هيونداي إلنترا 2020 — فحص وتجهيز',
      'category': 'vehicles',
      'subCategory': 'buy-used-vehicle',
      'authorName': 'معرض اختبار Roadik',
      'authorCategory': 'سيارات مستعملة',
      'imagePath': 'assets/images/reels/reel_used_cars.webp',
      'views': '6.2K',
      'likes': 410,
      'make': 'hyundai',
      'model': 'elantra',
      'year': '2020',
      'generation': 'ad',
      'trim': 'premium',
      'verified': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedMainCategory = widget.initialCategory;
    final requestedMake = widget.initialVehicleBrand?.trim().toLowerCase();
    if (requestedMake != null && requestedMake.isNotEmpty) {
      _vehicleMake = switch (requestedMake) {
        'hyundai' || 'هيونداي' => 'hyundai',
        'nissan' || 'نيسان' => 'nissan',
        'mercedes' || 'mercedes-benz' || 'مرسيدس' => 'mercedes',
        'mazda' || 'مازدا' => 'mazda',
        'bmw' || 'بي إم دبليو' => 'bmw',
        'toyota' || 'تويوتا' => 'toyota',
        'peugeot' || 'بيجو' => 'peugeot',
        'mg' || 'إم جي' => 'mg',
        'kia' || 'كيا' => 'kia',
        'chevrolet' || 'شيفروليه' => 'chevrolet',
        'mitsubishi' || 'ميتسوبيشي' => 'mitsubishi',
        'audi' || 'أودي' => 'audi',
        _ => null,
      };
    }
    final categorySlug = widget.initialCategorySlug;
    if (_selectedMainCategory == null && categorySlug != null) {
      for (final category in RoadikCategoriesGrid.categories) {
        if (category.id == categorySlug) {
          _selectedMainCategory = category;
          break;
        }
      }
    }
    _selectedViewTab =
        widget.initialFocus == 'businesses' || _selectedMainCategory != null
        ? 'الأنشطة التجارية'
        : 'الريلات';
    if (_selectedMainCategory != null) {
      _filterCategory = _selectedMainCategory!.id;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<VerifiedBusinessItem> get _filteredBusinesses {
    return _allBusinesses.where((b) {
      if (_selectedMainCategory != null &&
          b.categoryId != _selectedMainCategory!.id) {
        return false;
      }
      if (_selectedSubcategory != 'all' &&
          b.subCategory != _selectedSubcategory) {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.toLowerCase().trim();
        if (!b.name.toLowerCase().contains(q) &&
            !b.categoryName.toLowerCase().contains(q) &&
            !b.city.toLowerCase().contains(q)) {
          return false;
        }
      }
      if (_verifiedOnly && !b.isVerified) return false;
      return true;
    }).toList();
  }

  List<Map<String, dynamic>> get _filteredReels {
    final list = _reelsItems.where((r) {
      if (_selectedMainCategory != null &&
          r['category'] != _selectedMainCategory!.id) {
        return false;
      }
      if (_selectedSubcategory != 'all' &&
          r['subCategory'] != _selectedSubcategory) {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.toLowerCase().trim();
        if (!(r['title'] as String).toLowerCase().contains(q) &&
            !(r['authorName'] as String).toLowerCase().contains(q)) {
          return false;
        }
      }
      if (_verifiedOnly && r['verified'] != true) return false;
      if (_vehicleMake != null &&
          !matchesVehicleFilters(
            r,
            make: _vehicleMake,
            model: _vehicleModel,
            year: _vehicleYear,
            generation: _vehicleGeneration,
            trim: _vehicleTrim,
          )) {
        return false;
      }
      return true;
    }).toList();

    if (_sortOption == 'likes') {
      list.sort(
        (a, b) =>
            ((b['likes'] as int?) ?? 0).compareTo((a['likes'] as int?) ?? 0),
      );
    } else if (_sortOption == 'views') {
      list.sort(
        (a, b) => _viewCount(b['views']).compareTo(_viewCount(a['views'])),
      );
    }
    return list;
  }

  int _viewCount(dynamic value) {
    final text = value?.toString().trim().toUpperCase() ?? '';
    final multiplier = text.endsWith('K') ? 1000 : 1;
    final number =
        double.tryParse(text.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
    return (number * multiplier).round();
  }

  void _openReelAt(int index) {
    if (_filteredReels.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا توجد ريلز لهذه التصفية حالياً')),
      );
      return;
    }
    HapticFeedback.mediumImpact();
    final List<ReelVideoItem> reels = _filteredReels.map((item) {
      return ReelVideoItem(
        id: item['id'] as String,
        videoUrl: ReelDemoMedia.videoForPoster(item['imagePath'] as String),
        thumbnailUrl: item['imagePath'] as String,
        authorName: item['authorName'] as String,
        authorCategory: item['authorCategory'] as String,
        title: item['title'] as String,
        likesCount: item['likes'] as int? ?? 1200,
      );
    }).toList();

    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: true,
        transitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (_, __, ___) => TikTokStyleReelPlayer(
          reels: reels,
          initialIndex: index.clamp(0, reels.length - 1),
        ),
      ),
    );
  }

  void _clearVehicleFilters() {
    _vehicleMake = null;
    _vehicleModel = null;
    _vehicleYear = null;
    _vehicleGeneration = null;
    _vehicleTrim = null;
  }

  Future<void> _showVehicleFilterSheet() async {
    HapticFeedback.lightImpact();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final makes = <String, String>{
            'mazda': AppStrings.mazda,
            'bmw': AppStrings.bmw,
            'toyota': AppStrings.toyota,
            'peugeot': AppStrings.peugeot,
            'mg': AppStrings.mg,
            'hyundai': AppStrings.hyundai,
            'kia': AppStrings.kia,
            'chevrolet': AppStrings.chevrolet,
            'nissan': AppStrings.nissan,
            'mitsubishi': AppStrings.mitsubishi,
            'audi': AppStrings.audi,
            'mercedes': AppStrings.mercedesBenz,
          };
          final models = switch (_vehicleMake) {
            'mazda' => <String, String>{'mazda-3': AppStrings.mazda3},
            'bmw' => <String, String>{'3-series': AppStrings.bmw3Series},
            'toyota' => <String, String>{'corolla': AppStrings.corolla},
            'peugeot' => <String, String>{'301': AppStrings.peugeot301},
            'mg' => <String, String>{'zs': AppStrings.mgZs},
            'hyundai' => <String, String>{
              'elantra': AppStrings.elantra,
              'tucson': AppStrings.tucson,
            },
            'kia' => <String, String>{'sportage': AppStrings.sportage},
            'chevrolet' => <String, String>{'optra': AppStrings.optra},
            'nissan' => <String, String>{'patrol': AppStrings.patrol},
            'mitsubishi' => <String, String>{'lancer': AppStrings.lancer},
            'audi' => <String, String>{'a4': AppStrings.audiA4},
            'mercedes' => <String, String>{'c-class': AppStrings.cClass},
            _ => <String, String>{},
          };
          final years = switch ((_vehicleMake, _vehicleModel)) {
            ('mazda', 'mazda-3') => ['2020', '2021', '2022', '2023', '2024'],
            ('bmw', '3-series') => ['2020', '2021', '2022', '2023', '2024'],
            ('toyota', 'corolla') => ['2020', '2021', '2022', '2023', '2024'],
            ('peugeot', '301') => ['2020', '2021', '2022', '2023', '2024'],
            ('mg', 'zs') => ['2020', '2021', '2022', '2023', '2024'],
            ('hyundai', 'elantra') => ['2020', '2021', '2022', '2023', '2024'],
            ('hyundai', 'tucson') => ['2020', '2021', '2022', '2023', '2024'],
            ('kia', 'sportage') => ['2020', '2021', '2022', '2023', '2024'],
            ('chevrolet', 'optra') => ['2020', '2021', '2022', '2023', '2024'],
            ('nissan', 'patrol') => ['2020', '2021', '2022', '2023', '2024'],
            ('mitsubishi', 'lancer') => [
              '2020',
              '2021',
              '2022',
              '2023',
              '2024',
            ],
            ('audi', 'a4') => ['2020', '2021', '2022', '2023', '2024'],
            ('mercedes', 'c-class') => ['2021', '2022', '2023', '2024', '2025'],
            _ => <String>[],
          };
          final generations = switch ((
            _vehicleMake,
            _vehicleModel,
            _vehicleYear,
          )) {
            ('hyundai', 'elantra', '2020') => <String, String>{
              'ad': 'AD (2016–2020)',
            },
            ('hyundai', 'elantra', _) => <String, String>{
              'cn7': 'CN7 (2021–الآن)',
            },
            ('hyundai', 'tucson', _) => <String, String>{
              'nx4': 'NX4 (2020–الآن)',
            },
            ('nissan', 'patrol', _) => <String, String>{
              'y62': _t(AppStrings.generationY62),
            },
            ('mercedes', 'c-class', _) => <String, String>{
              'w206': _t(AppStrings.generationW206),
            },
            _ => <String, String>{},
          };
          final trims = switch (_vehicleMake) {
            'hyundai' => <String, String>{
              'premium': _t(AppStrings.trimPremium),
            },
            'nissan' => <String, String>{
              'titanium': _t(AppStrings.trimTitanium),
            },
            'mercedes' => <String, String>{
              'amg-line': _t(AppStrings.trimAmgLine),
            },
            _ => <String, String>{},
          };

          return SafeArea(
            top: false,
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * .82,
              ),
              padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 18.h),
              decoration: BoxDecoration(
                color: const Color(0xFF141720),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
                border: Border.all(color: const Color(0xFF262C3A)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 36.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),
                  Row(
                    children: [
                      Icon(
                        Icons.directions_car_filled_rounded,
                        color: AppColors.roadikYellow,
                        size: 20.sp,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          _t(AppStrings.filterVehicles),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    _t(AppStrings.vehicleFilterHint),
                    style: TextStyle(color: Colors.white60, fontSize: 11.5.sp),
                  ),
                  SizedBox(height: 12.h),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          _vehicleDropdown(
                            AppStrings.selectMake,
                            _vehicleMake,
                            makes,
                            setSheetState,
                            (value) {
                              _vehicleMake = value;
                              _vehicleModel = null;
                              _vehicleYear = null;
                              _vehicleGeneration = null;
                              _vehicleTrim = null;
                            },
                          ),
                          SizedBox(height: 10.h),
                          _vehicleDropdown(
                            AppStrings.selectModel,
                            _vehicleModel,
                            models,
                            setSheetState,
                            (value) {
                              _vehicleModel = value;
                              _vehicleYear = null;
                              _vehicleGeneration = null;
                              _vehicleTrim = null;
                            },
                            enabled: _vehicleMake != null,
                          ),
                          SizedBox(height: 10.h),
                          _vehicleDropdown(
                            AppStrings.selectYear,
                            _vehicleYear,
                            {for (final year in years) year: year},
                            setSheetState,
                            (value) {
                              _vehicleYear = value;
                              _vehicleGeneration = null;
                              _vehicleTrim = null;
                            },
                            enabled: _vehicleModel != null,
                          ),
                          if (generations.isNotEmpty &&
                              _vehicleYear != null) ...[
                            SizedBox(height: 10.h),
                            _vehicleDropdown(
                              AppStrings.selectGeneration,
                              _vehicleGeneration,
                              generations,
                              setSheetState,
                              (value) => _vehicleGeneration = value,
                              optional: true,
                            ),
                          ],
                          if (trims.isNotEmpty && _vehicleYear != null) ...[
                            SizedBox(height: 10.h),
                            _vehicleDropdown(
                              AppStrings.selectTrim,
                              _vehicleTrim,
                              trims,
                              setSheetState,
                              (value) => _vehicleTrim = value,
                              optional: true,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed:
                              _vehicleMake == null ||
                                  _vehicleModel == null ||
                                  _vehicleYear == null
                              ? null
                              : () {
                                  setState(() {});
                                  Navigator.pop(sheetContext);
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.roadikYellow,
                            foregroundColor: Colors.black,
                            minimumSize: Size.fromHeight(44.h),
                          ),
                          child: Text(_t(AppStrings.applyFilters)),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      TextButton(
                        onPressed: () {
                          setSheetState(_clearVehicleFilters);
                          setState(_clearVehicleFilters);
                        },
                        child: Text(_t(AppStrings.reset)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _vehicleDropdown(
    String titleKey,
    String? selected,
    Map<String, String> options,
    StateSetter setSheetState,
    ValueChanged<String?> onChanged, {
    bool enabled = true,
    bool optional = false,
  }) {
    final validSelection = options.containsKey(selected) ? selected : null;
    return Container(
      height: 48.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1E29),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: const Color(0xFF303647)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: validSelection,
          isExpanded: true,
          dropdownColor: const Color(0xFF1A1E29),
          hint: Text(
            _t(titleKey),
            style: TextStyle(color: enabled ? Colors.white70 : Colors.white30),
          ),
          items: [
            if (optional)
              DropdownMenuItem(
                value: '',
                child: Text(
                  _t(AppStrings.anyVehicleOption),
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            ...options.entries.map(
              (entry) => DropdownMenuItem(
                value: entry.key,
                child: Text(
                  entry.value.startsWith('explore.')
                      ? _t(entry.value)
                      : entry.value,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
          onChanged: enabled
              ? (value) => setSheetState(
                  () => onChanged(value?.isEmpty == true ? null : value),
                )
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final businesses = _filteredBusinesses;
    final reels = _filteredReels;

    return Scaffold(
      key: _scaffoldKey,
      drawer: const RoadikDrawer(),
      backgroundColor: const Color(0xFF0C0E12),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // 1. Top Controls: Two Segment Tabs + Search & Filter Pop-up + TikTok Gateway + Quick Tabs
            SliverToBoxAdapter(child: _buildSearchAndFilterBlock()),

            // 2. Reels Grid (Default View: Opens directly on Reels!)
            if (_selectedViewTab == 'الريلات') ...[
              if (reels.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(24.w),
                    child: Column(
                      children: [
                        const Text(
                          'لا توجد ريلز مطابقة. جرّب فئة أو كلمة بحث أخرى.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70),
                        ),
                        if (_vehicleMake != null) ...[
                          SizedBox(height: 10.h),
                          TextButton.icon(
                            onPressed: () => setState(_clearVehicleFilters),
                            icon: const Icon(Icons.filter_alt_off_rounded),
                            label: Text(_t(AppStrings.clearVehicleFilters)),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.roadikYellow,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 5.w,
                    mainAxisSpacing: 5.h,
                    childAspectRatio: 0.62,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final reel = reels[index];
                    return _buildInstagramReelGridTile(reel, index);
                  }, childCount: reels.length),
                ),
              ),
            ],

            // 3. Businesses Section (When 'الأنشطة التجارية' is active)
            if (_selectedViewTab == 'الأنشطة التجارية') ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 6.h),
                  child: Row(
                    children: [
                      Container(
                        width: 3.w,
                        height: 13.h,
                        decoration: BoxDecoration(
                          color: AppColors.roadikYellow,
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          'الأنشطة والتجار الموثوقون',
                          style: TextStyle(
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        '${businesses.length} أنشطة',
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          color: Colors.white54,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Businesses Cards List
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final item = businesses[index];
                    return _buildVerifiedBusinessCard(item);
                  }, childCount: businesses.length),
                ),
              ),
            ],

            SliverToBoxAdapter(child: SizedBox(height: 24.h)),
          ],
        ),
      ),
    );
  }

  // Instagram-style Filter Sheet Pop-up
  void _showInstagramFilterSheet() {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              decoration: BoxDecoration(
                color: const Color(0xFF141720),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
                border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag Handle
                  Center(
                    child: Container(
                      width: 36.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),

                  // Header: Title + Close Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          FaIcon(
                            FontAwesomeIcons.sliders,
                            size: 14.sp,
                            color: AppColors.roadikYellow,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            'فلاتر التصفية والتصنيف',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18.sp,
                          color: Colors.white70,
                        ),
                        onPressed: () => Navigator.pop(ctx),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const Divider(color: Color(0xFF262C3A), height: 20),

                  // Section 1: ترتيب حسب
                  Text(
                    'ترتيب الريلز والنتائج',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 6.h,
                    children: [
                      _buildFilterChoiceChip(
                        'الأحدث',
                        _sortOption == 'latest',
                        () {
                          setSheetState(() => _sortOption = 'latest');
                        },
                      ),
                      _buildFilterChoiceChip(
                        'الأكثر مشاهدة',
                        _sortOption == 'views',
                        () {
                          setSheetState(() => _sortOption = 'views');
                        },
                      ),
                      _buildFilterChoiceChip(
                        'الأكثر تفاعلاً',
                        _sortOption == 'likes',
                        () {
                          setSheetState(() => _sortOption = 'likes');
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 14.h),

                  // Section 2: التصنيف
                  Text(
                    'تصنيف الخدمة أو النشاط',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 6.h,
                    children: [
                      _buildFilterChoiceChip(
                        'جميع الفئات',
                        _filterCategory == 'all',
                        () {
                          setSheetState(() => _filterCategory = 'all');
                        },
                      ),
                      _buildFilterChoiceChip(
                        'معارض وسيارات',
                        _filterCategory == 'vehicles',
                        () {
                          setSheetState(() => _filterCategory = 'vehicles');
                        },
                      ),
                      _buildFilterChoiceChip(
                        'مساعدة على الطريق',
                        _filterCategory == 'roadside-assistance',
                        () {
                          setSheetState(
                            () => _filterCategory = 'roadside-assistance',
                          );
                        },
                      ),
                      _buildFilterChoiceChip(
                        'صيانة وإصلاح',
                        _filterCategory == 'maintenance-repair',
                        () {
                          setSheetState(
                            () => _filterCategory = 'maintenance-repair',
                          );
                        },
                      ),
                      _buildFilterChoiceChip(
                        'حماية وتلميع',
                        _filterCategory == 'detailing-protection',
                        () {
                          setSheetState(
                            () => _filterCategory = 'detailing-protection',
                          );
                        },
                      ),
                      _buildFilterChoiceChip(
                        'إطارات وبطاريات',
                        _filterCategory == 'tires-batteries',
                        () {
                          setSheetState(
                            () => _filterCategory = 'tires-batteries',
                          );
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 14.h),

                  // Section 3: Verified Only Switch
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1E29),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(2.5),
                              decoration: const BoxDecoration(
                                color: Color(0xFF0284C7),
                                shape: BoxShape.circle,
                              ),
                              child: FaIcon(
                                FontAwesomeIcons.check,
                                size: 8.sp,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              'الأنشطة والحسابات الموثقة فقط',
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Switch(
                          value: _verifiedOnly,
                          activeThumbColor: AppColors.roadikYellow,
                          onChanged: (val) {
                            setSheetState(() => _verifiedOnly = val);
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 18.h),

                  // Action Buttons: Apply & Reset
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 40.h,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.roadikYellow,
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(ctx);
                              setState(() {
                                if (_filterCategory == 'all') {
                                  _selectedMainCategory = null;
                                } else {
                                  _selectedMainCategory =
                                      _categoryMap[_filterCategory];
                                }
                              });
                            },
                            child: Text(
                              'تطبيق الفلاتر',
                              style: TextStyle(
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      SizedBox(
                        height: 40.h,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white70,
                            side: const BorderSide(color: Color(0xFF262C3A)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                          onPressed: () {
                            setSheetState(() {
                              _sortOption = 'latest';
                              _filterCategory = 'all';
                              _verifiedOnly = false;
                            });
                            setState(() {
                              _selectedMainCategory = null;
                              _selectedSubcategory = 'all';
                              _sortOption = 'latest';
                              _filterCategory = 'all';
                              _verifiedOnly = false;
                              _clearVehicleFilters();
                            });
                            Navigator.pop(ctx);
                          },
                          child: Text(
                            'إعادة ضبط',
                            style: TextStyle(fontSize: 12.sp),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFilterChoiceChip(
    String label,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.roadikYellow : const Color(0xFF1E222D),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isSelected ? AppColors.roadikYellow : Colors.white12,
            width: 1.0,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white70,
            fontSize: 11.sp,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // Search & Filter Block: Top 2 Tabs + Search & Instagram Pop-up + TikTok Gateway + Quick Subcategory Tabs
  Widget _buildSearchAndFilterBlock() {
    return Padding(
      padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 4.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Search Bar + Filter Pop-up Button (FIRST, at the very top)
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 38.h,
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFF14171E),
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: const Color(0xFF262C3A),
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      FaIcon(
                        FontAwesomeIcons.magnifyingGlass,
                        color: Colors.white38,
                        size: 13.sp,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (val) =>
                              setState(() => _searchQuery = val),
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.white,
                          ),
                          decoration: InputDecoration(
                            hintText:
                                'البحث في الريلز، الفيديوهات، والخدمات...',
                            hintStyle: TextStyle(
                              fontSize: 11.5.sp,
                              color: Colors.white38,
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
                            setState(() => _searchQuery = '');
                          },
                          child: Padding(
                            padding: EdgeInsets.only(left: 4.w),
                            child: Icon(
                              Icons.close_rounded,
                              size: 16.sp,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 8.w),

              // Filter Pop-up Button
              GestureDetector(
                onTap: _showInstagramFilterSheet,
                child: Container(
                  width: 38.h,
                  height: 38.h,
                  decoration: BoxDecoration(
                    color: _hasActiveFilters
                        ? AppColors.roadikYellow
                        : const Color(0xFF14171E),
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: _hasActiveFilters
                          ? AppColors.roadikYellow
                          : const Color(0xFF262C3A),
                      width: 1.0,
                    ),
                  ),
                  child: Center(
                    child: FaIcon(
                      FontAwesomeIcons.sliders,
                      color: _hasActiveFilters ? Colors.black : Colors.white,
                      size: 14.sp,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 6.w),
              Semantics(
                button: true,
                label: _t(AppStrings.filterVehicles),
                child: GestureDetector(
                  onTap: _showVehicleFilterSheet,
                  child: Container(
                    width: 38.h,
                    height: 38.h,
                    decoration: BoxDecoration(
                      color: _vehicleMake != null
                          ? AppColors.roadikYellow
                          : const Color(0xFF14171E),
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(
                        color: _vehicleMake != null
                            ? AppColors.roadikYellow
                            : const Color(0xFF262C3A),
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.directions_car_filled_rounded,
                        color: _vehicleMake != null
                            ? Colors.black
                            : Colors.white,
                        size: 17.sp,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),

          // 2. Two Primary Toggle Tabs: [الريلات] vs [الأنشطة]
          Container(
            padding: EdgeInsets.all(3.r),
            decoration: BoxDecoration(
              color: const Color(0xFF14171E),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildTopSegmentTab(
                    title: 'الريلات',
                    icon: FontAwesomeIcons.circlePlay,
                    isSelected: _selectedViewTab == 'الريلات',
                    onTap: () => setState(() => _selectedViewTab = 'الريلات'),
                  ),
                ),
                Expanded(
                  child: _buildTopSegmentTab(
                    title: 'الأنشطة',
                    icon: FontAwesomeIcons.shop,
                    isSelected: _selectedViewTab == 'الأنشطة التجارية',
                    onTap: () =>
                        setState(() => _selectedViewTab = 'الأنشطة التجارية'),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),

          // 4. Quick Subcategory Tabs (التابات السريعة الفرعية)
          Padding(
            padding: EdgeInsets.only(top: 8.h, bottom: 4.h),
            child: SizedBox(
              height: 28.h,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _allQuickSubcategories.length,
                separatorBuilder: (_, __) => SizedBox(width: 6.w),
                itemBuilder: (context, idx) {
                  final item = _allQuickSubcategories[idx];
                  final isSelected = _selectedSubcategory == item['id'];
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedSubcategory = item['id']!);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: EdgeInsets.symmetric(
                        horizontal: 11.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.roadikYellow
                            : const Color(0xFF161922),
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.roadikYellow
                              : const Color(0xFF262C3A),
                          width: 1.0,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          item['nameAr']!,
                          style: TextStyle(
                            color: isSelected ? Colors.black : Colors.white70,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            fontSize: 10.5.sp,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopSegmentTab({
    required String title,
    required FaIconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(vertical: 7.h),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(9.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FaIcon(
              icon,
              size: 13.sp,
              color: isSelected ? Colors.black : Colors.white60,
            ),
            SizedBox(width: 7.w),
            Flexible(
              child: Text(
                title,
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white70,
                  fontSize: 12.sp,
                  fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Compact Verified Business Card
  Widget _buildVerifiedBusinessCard(VerifiedBusinessItem item) {
    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.sellerProfile,
        arguments: {
          'public_id': item.id,
          'name': item.name,
          'category': item.categoryName,
          'category_id': item.categoryId,
          'city': item.city,
          'rating': item.rating,
          'reviews': item.reviewsCount,
          'is_verified': item.isVerified,
        },
      ),
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
        decoration: BoxDecoration(
          color: const Color(0xFF14171E),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
        ),
        child: Row(
          children: [
            // Business Info on Left/Center
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2.5),
                        decoration: const BoxDecoration(
                          color: Color(0xFF0284C7),
                          shape: BoxShape.circle,
                        ),
                        child: FaIcon(
                          FontAwesomeIcons.check,
                          size: 8.sp,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          item.name,
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    '${item.categoryName} · ${item.city}',
                    style: TextStyle(fontSize: 10.5.sp, color: Colors.grey),
                  ),
                  if (item.rating.isNotEmpty) ...[
                    SizedBox(height: 3.h),
                    Row(
                      children: [
                        FaIcon(
                          FontAwesomeIcons.solidStar,
                          size: 9.sp,
                          color: AppColors.roadikYellow,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          '${item.rating} (${item.reviewsCount})',
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: 10.w),

            // Compact Circular Logo on Right
            Container(
              width: 38.r,
              height: 38.r,
              decoration: BoxDecoration(
                color: item.logoBg,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white12),
              ),
              child: Center(
                child: Text(
                  item.logoText,
                  style: TextStyle(
                    color: item.logoBg == Colors.white
                        ? Colors.black
                        : Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 7.sp,
                    letterSpacing: 0.2,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 4. Instagram 3-in-a-Row Reel Tile
  Widget _buildInstagramReelGridTile(Map<String, dynamic> item, int index) {
    final imagePath = item['imagePath'] as String;

    return GestureDetector(
      onTap: () => _openReelAt(index),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              imagePath,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFF1E2430),
                child: const Center(
                  child: FaIcon(
                    FontAwesomeIcons.film,
                    color: Colors.grey,
                    size: 24,
                  ),
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.55),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 4.h,
              left: 4.w,
              right: 4.w,
              child: Text(
                item['title'] as String,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9.5.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
