import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shimmer/shimmer.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/widgets/custom_dropdown.dart';
import 'package:roadik/features/home/presentation/widgets/roadik_categories_grid.dart';
import 'package:roadik/features/home/presentation/widgets/roadik_drawer.dart';
import 'package:roadik/features/home/presentation/cubit/home_location_service.dart';
import 'package:roadik/features/reels/presentation/widgets/tiktok_style_reel_player.dart';
import 'package:roadik/features/reels/services/reel_cache_service.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';
import 'package:roadik/features/reels/data/feed_reel_adapter.dart';
import 'package:roadik/features/explore/data/discovery_api.dart';
import 'package:roadik/injection_container.dart';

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
  final Object? discoveryApi;
  final Object? locationService;
  final bool showBackButton;

  const ExploreScreen({
    super.key,
    this.initialCategory,
    this.initialFocus = 'all',
    this.initialCategorySlug,
    this.initialVehicleBrand,
    this.discoveryApi,
    this.locationService,
    this.showBackButton = true,
  });

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _categoryScrollController = ScrollController();
  List<DiscoveryCategory>? _apiCategories;

  List<ReelVideoItem> _liveReels = [];
  List<BusinessSummary> _liveBusinesses = [];
  bool _isLoadingReels = true;
  bool _isLoadingBusinesses = true;
  bool _isNear = false;
  double? _deviceLat;
  double? _deviceLng;
  Timer? _searchDebounceTimer;

  RoadikCategoryItem? _selectedMainCategory;
  String _selectedSubcategory = 'all';
  String _selectedViewTab = 'all';
  String _searchQuery = '';
  bool _isLoadingLocation = false;

  // Active Filters
  String _filterCategory = 'all';
  String? _vehicleMake;
  String? _vehicleModel;
  String? _vehicleYear;
  String? _vehicleGeneration;
  String? _vehicleTrim;
  bool _showAdditionalVehicleFilters = true;

  List<VehicleMakeItem> _apiMakes = [];
  List<VehicleModelItem> _apiModels = [];
  List<VehicleYearItem> _apiYears = [];
  List<VehicleLookupItem> _apiGenerations = [];
  List<VehicleLookupItem> _apiTrims = [];

  bool get _hasActiveFilters =>
      _filterCategory != 'all' ||
      _selectedMainCategory != null ||
      _vehicleMake != null;

  String _t(String key) => AppLocalizations.of(context)?.translate(key) ?? key;

  static const Map<String, List<Map<String, String>>> _categorySubcategories = {
    'maintenance-repair': [
      {'id': 'all', 'nameAr': 'الكل', 'nameEn': 'All'},
      {'id': 'mechanics', 'nameAr': 'ميكانيكا', 'nameEn': 'Mechanics'},
      {'id': 'electrical', 'nameAr': 'كهرباء سيارات', 'nameEn': 'Auto Electric'},
      {'id': 'suspension', 'nameAr': 'عفشة ومساعدين', 'nameEn': 'Suspension'},
      {'id': 'oil-change', 'nameAr': 'زيوت وفلاتر', 'nameEn': 'Oils & Filters'},
      {'id': 'brakes', 'nameAr': 'فرامل', 'nameEn': 'Brakes'},
    ],
    'vehicles': [
      {'id': 'all', 'nameAr': 'الكل', 'nameEn': 'All'},
      {'id': 'buy-new-vehicle', 'nameAr': 'معارض وسيارات', 'nameEn': 'Showrooms & Cars'},
      {'id': 'buy-used-vehicle', 'nameAr': 'سيارات مستعملة', 'nameEn': 'Used Cars'},
      {'id': 'car-dealers', 'nameAr': 'تجار معتمدون', 'nameEn': 'Certified Dealers'},
    ],
    'detailing-protection': [
      {'id': 'all', 'nameAr': 'الكل', 'nameEn': 'All'},
      {'id': 'car-wash', 'nameAr': 'غسيل وتلميع', 'nameEn': 'Wash & Polish'},
      {'id': 'nano-ceramic', 'nameAr': 'نانو سيراميك', 'nameEn': 'Nano Ceramic'},
      {'id': 'ppf-wrap', 'nameAr': 'أفلام PPF', 'nameEn': 'PPF & Protection'},
      {'id': 'tinting', 'nameAr': 'عازل وفاميه', 'nameEn': 'Window Tinting'},
    ],
    'roadside-assistance': [
      {'id': 'all', 'nameAr': 'الكل', 'nameEn': 'All'},
      {'id': 'towing', 'nameAr': 'ونش وإنقاذ', 'nameEn': 'Towing & Rescue'},
      {'id': 'mobile-battery', 'nameAr': 'بطارية متنقلة', 'nameEn': 'Mobile Battery'},
      {'id': 'fuel-delivery', 'nameAr': 'توصيل وقود', 'nameEn': 'Fuel Delivery'},
    ],
    'products': [
      {'id': 'all', 'nameAr': 'الكل', 'nameEn': 'All'},
      {'id': 'accessories', 'nameAr': 'كماليات وزيوت', 'nameEn': 'Accessories & Oils'},
      {'id': 'spare-parts', 'nameAr': 'قطع غيار', 'nameEn': 'Spare Parts'},
      {'id': 'batteries', 'nameAr': 'بطاريات', 'nameEn': 'Batteries'},
      {'id': 'oils', 'nameAr': 'زيوت وسوائل', 'nameEn': 'Oils & Fluids'},
    ],
    'tires-batteries': [
      {'id': 'all', 'nameAr': 'الكل', 'nameEn': 'All'},
      {'id': 'tires', 'nameAr': 'إطارات وبطاريات', 'nameEn': 'Tires & Batteries'},
      {'id': 'batteries', 'nameAr': 'بطاريات سيارات', 'nameEn': 'Car Batteries'},
    ],
  };

  List<Map<String, String>> get _currentSubcategories {
    if (_selectedMainCategory == null) {
      return const [];
    }
    final catId = _selectedMainCategory!.id;
    if (_apiCategories != null && _apiCategories!.isNotEmpty) {
      final matching = _apiCategories!.where(
        (c) => c.slug == catId || c.slug == _selectedMainCategory!.id,
      );
      if (matching.isNotEmpty && matching.first.children.isNotEmpty) {
        return [
          {'id': 'all', 'nameAr': 'الكل', 'nameEn': 'All'},
          ...matching.first.children.map(
            (child) => {
              'id': child.slug,
              'nameAr': child.name,
              'nameEn': child.name,
            },
          ),
        ];
      }
    }
    return _categorySubcategories[catId] ?? const [];
  }

  List<RoadikCategoryItem> get _effectiveMainCategories {
    if (_apiCategories == null || _apiCategories!.isEmpty) {
      return RoadikCategoriesGrid.categories;
    }
    final knownMap = {for (final c in RoadikCategoriesGrid.categories) c.id: c};
    final result = <RoadikCategoryItem>[];
    for (final apiCat in _apiCategories!) {
      if (knownMap.containsKey(apiCat.slug)) {
        result.add(knownMap[apiCat.slug]!);
      } else {
        result.add(
          RoadikCategoryItem(
            id: apiCat.slug,
            titleKey: apiCat.name,
            descriptionKey: apiCat.description ?? '',
            imagePath:
                apiCat.imageUrl ?? 'assets/images/categories/cat_maintenance.webp',
            accentColor: AppColors.roadikYellow,
          ),
        );
      }
    }
    return result.isNotEmpty ? result : RoadikCategoriesGrid.categories;
  }

  String _subCategoryName(Map<String, String> item) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return (isArabic ? item['nameAr'] : item['nameEn']) ?? item['nameAr'] ?? '';
  }

  String _activeVehicleSummary() {
    if (_vehicleMake == null) return '';
    final makeItem = _apiMakes.where((m) => m.slug == _vehicleMake).firstOrNull;
    final brand = makeItem?.name ?? switch (_vehicleMake) {
      'hyundai' => _t(AppStrings.hyundai),
      'nissan' => _t(AppStrings.nissan),
      'mercedes' => _t(AppStrings.mercedesBenz),
      'toyota' => _t(AppStrings.toyota),
      'bmw' => _t(AppStrings.bmw),
      'mazda' => _t(AppStrings.mazda),
      'kia' => _t(AppStrings.kia),
      'chevrolet' => _t(AppStrings.chevrolet),
      'peugeot' => _t(AppStrings.peugeot),
      'mg' => _t(AppStrings.mg),
      'mitsubishi' => _t(AppStrings.mitsubishi),
      'audi' => _t(AppStrings.audi),
      _ => _vehicleMake!,
    };
    final parts = [brand];
    if (_vehicleModel != null) {
      final modelItem = _apiModels.where((m) => m.slug == _vehicleModel).firstOrNull;
      parts.add(modelItem?.name ?? _vehicleModel!);
    }
    if (_vehicleYear != null) parts.add(_vehicleYear!);
    return parts.join(' ');
  }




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
    _selectedViewTab = widget.initialFocus == 'businesses'
        ? 'businesses'
        : (widget.initialFocus == 'reels' ? 'reels' : 'all');
    if (_selectedMainCategory != null) {
      _filterCategory = _selectedMainCategory!.id;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDynamicCategories();
      _scrollToSelectedCategory();
      _fetchExploreData();
    });
  }

  Future<void> _loadDynamicCategories() async {
    try {
      final DiscoveryApi api = widget.discoveryApi is DiscoveryApi
          ? widget.discoveryApi as DiscoveryApi
          : sl<DiscoveryApi>();
      final locale = Localizations.localeOf(context).languageCode;
      final cats = await api.getCategories(locale: locale);
      final makes = await api.getVehicleMakes(locale: locale);
      if (mounted) {
        setState(() {
          _apiCategories = cats;
          _apiMakes = makes;
        });
      }
    } catch (_) {}
  }

  void _scrollToSelectedCategory() {
    if (!_categoryScrollController.hasClients || _selectedMainCategory == null) return;
    final idx = _effectiveMainCategories.indexWhere((c) => c.id == _selectedMainCategory?.id);
    if (idx != -1) {
      final targetOffset = (idx * 80.0) - 20.0;
      _categoryScrollController.animateTo(
        targetOffset.clamp(0.0, _categoryScrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _fetchExploreData({bool isRefresh = false, bool clearOnLoad = false}) async {
    final DiscoveryApi api = widget.discoveryApi is DiscoveryApi
        ? widget.discoveryApi as DiscoveryApi
        : sl<DiscoveryApi>();
    final locale = Localizations.localeOf(context).languageCode;

    final categoryFilter = _selectedSubcategory != 'all'
        ? _selectedSubcategory
        : _selectedMainCategory?.id;

    final query = FeedQuery(
      locale: locale,
      tab: 'for_you',
      near: _isNear,
      latitude: _deviceLat,
      longitude: _deviceLng,
      search: _searchQuery.trim().isEmpty ? null : _searchQuery.trim(),
      category: categoryFilter,
      make: _vehicleMake,
      model: _vehicleModel,
      year: _vehicleYear != null ? int.tryParse(_vehicleYear!) : null,
      generation: _vehicleGeneration,
      trim: _vehicleTrim,
    );

    if (mounted && !isRefresh) {
      setState(() {
        _isLoadingReels = true;
        _isLoadingBusinesses = true;
        if (clearOnLoad) {
          _liveReels = [];
          _liveBusinesses = [];
        }
      });
    }

    try {
      final reelsPage = await api.getReels(query, page: 1, perPage: 30);
      if (mounted) {
        setState(() {
          _liveReels = reelsPage.items.map(feedReelToPlayerItem).toList();
          _isLoadingReels = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingReels = false);
      }
    }

    try {
      final businessesPage =
          await api.getBusinesses(query, page: 1, perPage: 30);
      if (mounted) {
        setState(() {
          _liveBusinesses = businessesPage.items;
          _isLoadingBusinesses = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingBusinesses = false);
      }
    }
  }

  Future<void> _toggleNearLocation() async {
    HapticFeedback.selectionClick();
    if (_isNear) {
      setState(() {
        _isNear = false;
        _deviceLat = null;
        _deviceLng = null;
      });
      if (mounted) {
        AppToast.showInfo(
          context,
          Localizations.localeOf(context).languageCode == 'ar'
              ? 'تم إلغاء الترتيب حسب الأقرب'
              : 'Nearest filter disabled',
        );
      }
      _fetchExploreData();
      return;
    }

    setState(() => _isLoadingLocation = true);

    try {
      final service = widget.locationService is HomeLocationService
          ? widget.locationService as HomeLocationService
          : const HomeLocationService();
      final pos = await service.getCurrentLocation();
      if (mounted) {
        if (pos != null) {
          setState(() {
            _isNear = true;
            _isLoadingLocation = false;
            _deviceLat = pos.latitude;
            _deviceLng = pos.longitude;
          });
          AppToast.showSuccess(
            context,
            Localizations.localeOf(context).languageCode == 'ar'
                ? 'تم تحديد موقعك وترتيب النتائج حسب الأقرب لك'
                : 'Showing results nearest to your location',
          );
        } else {
          setState(() {
            _isNear = true;
            _isLoadingLocation = false;
          });
          AppToast.showWarning(
            context,
            Localizations.localeOf(context).languageCode == 'ar'
                ? 'تم تفعيل الترتيب حسب الأقرب (يرجى التأكد من تشغيل الـ GPS)'
                : 'Nearest enabled (please ensure GPS is on)',
          );
        }
        _fetchExploreData();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isNear = true;
          _isLoadingLocation = false;
        });
        AppToast.showWarning(
          context,
          Localizations.localeOf(context).languageCode == 'ar'
              ? 'تم تفعيل الترتيب حسب الأقرب'
              : 'Nearest filter enabled',
        );
        _fetchExploreData();
      }
    }
  }

  List<ReelVideoItem> get _displayedReels => _liveReels;

  List<BusinessSummary> get _displayedBusinesses => _liveBusinesses;

  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    _categoryScrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _openReelAt(int index) {
    if (_displayedReels.isEmpty) {
      AppToast.showError(context, 'لا توجد ريلز لهذه التصفية حالياً');
      return;
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TikTokStyleReelPlayer(
          reels: _displayedReels,
          initialIndex: index.clamp(0, _displayedReels.length - 1),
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
    _apiModels = [];
    _apiYears = [];
    _apiGenerations = [];
    _apiTrims = [];
    _showAdditionalVehicleFilters = false;
    _fetchExploreData(clearOnLoad: true);
  }

  Future<void> _showVehicleFilterSheet() async {
    HapticFeedback.lightImpact();
    final DiscoveryApi api = widget.discoveryApi is DiscoveryApi
        ? widget.discoveryApi as DiscoveryApi
        : sl<DiscoveryApi>();
    final locale = Localizations.localeOf(context).languageCode;

    if (_apiMakes.isEmpty) {
      try {
        final makes = await api.getVehicleMakes(locale: locale);
        if (mounted) setState(() => _apiMakes = makes);
      } catch (_) {}
    }
    if (_vehicleMake != null && _apiModels.isEmpty) {
      try {
        final models = await api.getVehicleModels(make: _vehicleMake!, locale: locale);
        if (mounted) setState(() => _apiModels = models);
      } catch (_) {}
    }
    if (_vehicleMake != null && _vehicleModel != null && _apiYears.isEmpty) {
      try {
        final years = await api.getVehicleYears(make: _vehicleMake!, model: _vehicleModel!);
        if (mounted) setState(() => _apiYears = years);
      } catch (_) {}
    }

    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final fallbackMakes = <String, String>{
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
          final makes = _apiMakes.isNotEmpty
              ? {for (final m in _apiMakes) m.slug: m.name}
              : fallbackMakes;

          final models = _apiModels.isNotEmpty
              ? {for (final m in _apiModels) m.slug: m.name}
              : switch (_vehicleMake) {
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

          final years = _apiYears.isNotEmpty
              ? _apiYears.map((y) => y.value.toString()).toList()
              : switch ((_vehicleMake, _vehicleModel)) {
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

          final generations = _apiGenerations.isNotEmpty
              ? {for (final g in _apiGenerations) g.slug: g.name}
              : switch ((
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

          final trims = _apiTrims.isNotEmpty
              ? {for (final t in _apiTrims) t.slug: t.name}
              : switch (_vehicleMake) {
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

          final isArabic =
              Localizations.localeOf(context).languageCode == 'ar';
          final c = AppColors.of(context);

          return SafeArea(
            top: false,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.70,
              padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 18.h),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
                border: Border.all(color: c.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 36.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: c.isDark ? Colors.white24 : Colors.black12,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),
                  Row(
                    children: [
                      Icon(
                        Icons.directions_car_filled_rounded,
                        color: c.isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                        size: 20.sp,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          _t(AppStrings.filterVehicles),
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: Icon(
                          Icons.close_rounded,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    _t(AppStrings.vehicleFilterHint),
                    style: TextStyle(
                      color: c.textSecondary,
                      fontSize: 11.5.sp,
                    ),
                  ),
                  SizedBox(height: 14.h),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _vehicleDropdown(
                            AppStrings.selectMake,
                            _vehicleMake,
                            makes,
                            setSheetState,
                            (value) async {
                              _vehicleMake = value;
                              _vehicleModel = null;
                              _vehicleYear = null;
                              _vehicleGeneration = null;
                              _vehicleTrim = null;
                              _apiModels = [];
                              _apiYears = [];
                              _apiGenerations = [];
                              _apiTrims = [];
                              setSheetState(() {});
                              if (value != null) {
                                try {
                                  final mList = await api.getVehicleModels(make: value, locale: locale);
                                  setSheetState(() => _apiModels = mList);
                                } catch (_) {}
                              }
                            },
                          ),
                          SizedBox(height: 12.h),
                          _vehicleDropdown(
                            AppStrings.selectModel,
                            _vehicleModel,
                            models,
                            setSheetState,
                            (value) async {
                              _vehicleModel = value;
                              _vehicleYear = null;
                              _vehicleGeneration = null;
                              _vehicleTrim = null;
                              _apiYears = [];
                              _apiGenerations = [];
                              _apiTrims = [];
                              setSheetState(() {});
                              if (value != null && _vehicleMake != null) {
                                try {
                                  final yList = await api.getVehicleYears(make: _vehicleMake!, model: value);
                                  setSheetState(() => _apiYears = yList);
                                } catch (_) {}
                              }
                            },
                            enabled: _vehicleMake != null,
                          ),
                          SizedBox(height: 12.h),
                          _vehicleDropdown(
                            AppStrings.selectYear,
                            _vehicleYear,
                            {for (final year in years) year: year},
                            setSheetState,
                            (value) async {
                              _vehicleYear = value;
                              _vehicleGeneration = null;
                              _vehicleTrim = null;
                              _apiGenerations = [];
                              _apiTrims = [];
                              setSheetState(() {});
                              if (value != null && _vehicleMake != null && _vehicleModel != null) {
                                final yr = int.tryParse(value);
                                if (yr != null) {
                                  try {
                                    final gList = await api.getVehicleGenerations(make: _vehicleMake!, model: _vehicleModel!, year: yr);
                                    final tList = await api.getVehicleTrims(make: _vehicleMake!, model: _vehicleModel!, year: yr);
                                    setSheetState(() {
                                      _apiGenerations = gList;
                                      _apiTrims = tList;
                                    });
                                  } catch (_) {}
                                }
                              }
                            },
                            enabled: _vehicleModel != null,
                          ),
                          if (generations.isNotEmpty || trims.isNotEmpty) ...[
                            SizedBox(height: 14.h),
                            Builder(
                              builder: (context) {
                                final addFilterColor =
                                    c.isDark ? AppColors.roadikYellow : AppColors.roadikRed;
                                return InkWell(
                                  onTap: () => setSheetState(
                                    () => _showAdditionalVehicleFilters =
                                        !_showAdditionalVehicleFilters,
                                  ),
                                  borderRadius: BorderRadius.circular(10.r),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 8.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: addFilterColor.withValues(
                                        alpha: c.isDark ? 0.08 : 0.06,
                                      ),
                                      borderRadius: BorderRadius.circular(10.r),
                                      border: Border.all(
                                        color: addFilterColor.withValues(
                                          alpha: c.isDark ? 0.3 : 0.25,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.tune_rounded,
                                                size: 15.sp,
                                                color: addFilterColor,
                                              ),
                                              SizedBox(width: 8.w),
                                              Expanded(
                                                child: Text(
                                                  isArabic
                                                      ? 'فلاتر إضافية (الجيل والتجهيز)'
                                                      : 'Additional filters (Generation & Trim)',
                                                  overflow: TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    color: addFilterColor,
                                                    fontSize: 11.5.sp,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Icon(
                                          _showAdditionalVehicleFilters
                                              ? Icons.keyboard_arrow_up_rounded
                                              : Icons.keyboard_arrow_down_rounded,
                                          color: addFilterColor,
                                          size: 18.sp,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                          if (_showAdditionalVehicleFilters) ...[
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
                          SizedBox(height: 16.h),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),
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
                                  _fetchExploreData(clearOnLoad: true);
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: c.isDark
                                ? AppColors.roadikYellow
                                : AppColors.roadikRed,
                            foregroundColor:
                                c.isDark ? Colors.black : Colors.white,
                            disabledBackgroundColor: (c.isDark
                                    ? AppColors.roadikYellow
                                    : AppColors.roadikRed)
                                .withValues(alpha: 0.3),
                            disabledForegroundColor:
                                c.isDark ? Colors.black38 : Colors.white54,
                            minimumSize: Size.fromHeight(44.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                          child: Text(
                            _t(AppStrings.applyFilters),
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      OutlinedButton(
                        onPressed: () {
                          setSheetState(_clearVehicleFilters);
                          setState(_clearVehicleFilters);
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: Size(76.w, 44.h),
                          side: BorderSide(
                            color: c.isDark
                                ? Colors.white24
                                : const Color(0xFFD1D5DB),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          foregroundColor: c.textPrimary,
                        ),
                        child: Text(
                          _t(AppStrings.reset),
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.bold,
                            color: c.textPrimary,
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

    final dropdownItems = <RoadikDropdownItem<String>>[
      if (optional)
        RoadikDropdownItem<String>(
          value: '',
          label: _t(AppStrings.anyVehicleOption),
        ),
      ...options.entries.map(
        (entry) => RoadikDropdownItem<String>(
          value: entry.key,
          label: entry.value.startsWith('explore.')
              ? _t(entry.value)
              : entry.value,
        ),
      ),
    ];

    return CustomDropdown<String>(
      enabled: enabled,
      value: validSelection,
      hint: _t(titleKey),
      sheetTitle: _t(titleKey),
      fillColor: enabled ? const Color(0xFF131722) : const Color(0xFF0E1017),
      borderColor: validSelection != null
          ? AppColors.roadikYellow.withValues(alpha: 0.6)
          : (enabled ? const Color(0xFF262C3A) : const Color(0xFF1B202A)),
      borderRadius: BorderRadius.circular(12.r),
      contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      isSearchable: dropdownItems.length > 6,
      roadikItems: dropdownItems,
      onChanged: (value) => setSheetState(
        () => onChanged(value?.isEmpty == true ? null : value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final businesses = _displayedBusinesses;
    final reels = _displayedReels;
    final c = AppColors.of(context);

    return Scaffold(
      key: _scaffoldKey,
      drawer: const RoadikDrawer(),
      backgroundColor: c.bg,
      body: SafeArea(
        child: RefreshIndicator(
          color: Colors.black,
          backgroundColor: AppColors.roadikYellow,
          onRefresh: () async {
            await Future.wait([
              _loadDynamicCategories(),
              _fetchExploreData(isRefresh: true),
            ]);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
            // 1. Top Controls: Two Segment Tabs + Search & Filter Pop-up + TikTok Gateway + Quick Tabs
            SliverToBoxAdapter(child: _buildSearchAndFilterBlock()),

            if (_vehicleMake != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
                  child: Builder(
                    builder: (context) {
                      final bannerColor = c.isDark ? AppColors.roadikYellow : AppColors.roadikRed;
                      return Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                        decoration: BoxDecoration(
                          color: bannerColor.withValues(alpha: c.isDark ? 0.12 : 0.08),
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(
                            color: bannerColor.withValues(alpha: c.isDark ? 0.4 : 0.25),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.directions_car_filled_rounded,
                                    size: 16.sp,
                                    color: bannerColor,
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: Text(
                                      _activeVehicleSummary(),
                                      style: TextStyle(
                                        color: bannerColor,
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () => setState(_clearVehicleFilters),
                              child: Icon(
                                Icons.close_rounded,
                                size: 16.sp,
                                color: bannerColor,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),

            if ((_isLoadingReels || _isLoadingBusinesses) &&
                (reels.isNotEmpty || businesses.isNotEmpty))
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 2.h),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2.r),
                    child: LinearProgressIndicator(
                      color: AppColors.roadikYellow,
                      backgroundColor: Colors.transparent,
                      minHeight: 2.h,
                    ),
                  ),
                ),
              ),

            // 1. All Tab (Preview of Latest Reels + Businesses List)
            if (_selectedViewTab == 'all') ...[
              // Reels Section Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 6.h),
                  child: Row(
                    children: [
                      Container(
                        width: 3.w,
                        height: 13.h,
                        decoration: BoxDecoration(
                          color: c.isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        Localizations.localeOf(context).languageCode == 'ar'
                            ? 'أحدث الريلات'
                            : 'Latest Reels',
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.bold,
                          color: c.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${reels.length} ${_t(AppStrings.reelsCount)}',
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (_isLoadingReels && reels.isEmpty)
                _buildReelsGridShimmer(c, count: 6)
              else if (reels.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Text(
                      _t(AppStrings.noMatchingReelsTryOther),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.textSecondary, fontSize: 12.sp),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 5.w,
                      mainAxisSpacing: 5.h,
                      childAspectRatio: 0.62,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _buildInstagramReelGridTile(reels[index], index),
                      childCount: reels.length > 6 ? 6 : reels.length,
                    ),
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 12)),

              // Businesses Section Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 6.h),
                  child: Row(
                    children: [
                      Container(
                        width: 3.w,
                        height: 13.h,
                        decoration: BoxDecoration(
                          color: c.isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          _t(AppStrings.trustedBusinessesAndMerchants),
                          style: TextStyle(
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.bold,
                            color: c.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        '${businesses.length} ${_t(AppStrings.activitiesCount)}',
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (_isLoadingBusinesses && businesses.isEmpty)
                _buildBusinessesListShimmer(c, count: 4)
              else if (businesses.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Text(
                      'لا توجد أنشطة تجارية مطابقة',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.textSecondary, fontSize: 12.sp),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _buildVerifiedBusinessCard(businesses[index]),
                      childCount: businesses.length > 6 ? 6 : businesses.length,
                    ),
                  ),
                ),
            ],

            // 2. Reels Grid (When 'reels' is active)
            if (_selectedViewTab == 'reels') ...[
              if (_isLoadingReels && reels.isEmpty)
                _buildReelsGridShimmer(c, count: 9)
              else if (reels.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(24.w),
                    child: Column(
                      children: [
                        Text(
                          _t(AppStrings.noMatchingReelsTryOther),
                          textAlign: TextAlign.center,
                          style: TextStyle(color: c.textSecondary),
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

            // 3. Businesses Section (When 'businesses' is active)
            if (_selectedViewTab == 'businesses') ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 6.h),
                  child: Row(
                    children: [
                      Container(
                        width: 3.w,
                        height: 13.h,
                        decoration: BoxDecoration(
                          color: c.isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          _t(AppStrings.trustedBusinessesAndMerchants),
                          style: TextStyle(
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.bold,
                            color: c.textPrimary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        '${businesses.length} ${_t(AppStrings.activitiesCount)}',
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (_isLoadingBusinesses && businesses.isEmpty)
                _buildBusinessesListShimmer(c, count: 6)
              else if (businesses.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(24.w),
                    child: Text(
                      'لا توجد أنشطة تجارية مطابقة',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.textSecondary),
                    ),
                  ),
                )
              else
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
                color: AppColors.of(context).surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
                border: Border.all(color: AppColors.of(context).border, width: 1.0),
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
                            _t(AppStrings.filtersAndCategories),
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.of(context).textPrimary,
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
                  Divider(color: AppColors.of(context).border, height: 20),

                  // Section: التصنيف
                  Text(
                    _t(AppStrings.serviceOrBusinessCategory),
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.of(context).textSecondary,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 6.h,
                    children: [
                      _buildFilterChoiceChip(
                        _t(AppStrings.allCategories),
                        _filterCategory == 'all',
                        () {
                          setSheetState(() => _filterCategory = 'all');
                        },
                      ),
                      ..._effectiveMainCategories.map((cat) {
                        final label = cat.titleKey.startsWith('app_') ||
                                cat.titleKey.startsWith('category_')
                            ? _t(cat.titleKey)
                            : (Localizations.localeOf(context).languageCode == 'ar'
                                ? _t(cat.titleKey)
                                : cat.titleKey);
                        return _buildFilterChoiceChip(
                          label,
                          _filterCategory == cat.id,
                          () {
                            setSheetState(() => _filterCategory = cat.id);
                          },
                        );
                      }),
                    ],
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
                                  _selectedMainCategory = _effectiveMainCategories
                                      .where((c) => c.id == _filterCategory)
                                      .firstOrNull;
                                }
                                _selectedSubcategory = 'all';
                              });
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                _scrollToSelectedCategory();
                              });
                              _fetchExploreData(clearOnLoad: true);
                            },
                            child: Text(
                              _t(AppStrings.applyFilters),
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
                              _filterCategory = 'all';
                            });
                            setState(() {
                              _selectedMainCategory = null;
                              _selectedSubcategory = 'all';
                              _filterCategory = 'all';
                              _clearVehicleFilters();
                            });
                            Navigator.pop(ctx);
                          },
                          child: Text(
                            _t(AppStrings.reset),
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
    final c = AppColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.roadikYellow : c.chipBg,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isSelected ? AppColors.roadikYellow : c.chipBorder,
            width: 1.0,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : c.textSecondary,
            fontSize: 11.sp,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // Search & Filter Block: Top 2 Tabs + Search & Instagram Pop-up + TikTok Gateway + Quick Subcategory Tabs
  Widget _buildSearchAndFilterBlock() {
    final c = AppColors.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Padding(
      padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 4.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Search Bar + Filter Pop-up Button (FIRST, at the very top)
          Row(
            children: [
              if (widget.showBackButton && Navigator.canPop(context)) ...[
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 38.h,
                    height: 38.h,
                    margin: EdgeInsets.only(
                      left: Localizations.localeOf(context).languageCode == 'ar'
                          ? 8.w
                          : 0,
                      right: Localizations.localeOf(context).languageCode == 'ar'
                          ? 0
                          : 8.w,
                    ),
                    decoration: BoxDecoration(
                      color: c.inputBg,
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(
                        color: c.inputBorder,
                        width: 1.0,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Localizations.localeOf(context).languageCode == 'ar'
                            ? Icons.arrow_forward_ios_rounded
                            : Icons.arrow_back_ios_rounded,
                        size: 15.sp,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
              Expanded(
                child: Container(
                  height: 38.h,
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  decoration: BoxDecoration(
                    color: c.inputBg,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: c.inputBorder,
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      FaIcon(
                        FontAwesomeIcons.magnifyingGlass,
                        color: c.textMuted,
                        size: 13.sp,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (val) {
                            setState(() => _searchQuery = val);
                            _searchDebounceTimer?.cancel();
                            _searchDebounceTimer = Timer(
                              const Duration(milliseconds: 350),
                              () {
                                _fetchExploreData(clearOnLoad: true);
                              },
                            );
                          },
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: c.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: isArabic
                                ? 'البحث في الريلز'
                                : 'Search in reels',
                            hintStyle: TextStyle(
                              fontSize: 11.5.sp,
                              color: c.textMuted,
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
                            _fetchExploreData(clearOnLoad: true);
                          },
                          child: Padding(
                            padding: EdgeInsets.only(left: 4.w),
                            child: Icon(
                              Icons.close_rounded,
                              size: 16.sp,
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 6.w),

              // Nearest / Near Location Icon Button (Placed after search, before filter pop-up)
              Semantics(
                button: true,
                label: Localizations.localeOf(context).languageCode == 'ar'
                    ? 'الأقرب'
                    : 'Nearest',
                child: GestureDetector(
                  key: const Key('explore_near_me_button'),
                  onTap: _toggleNearLocation,
                  child: Tooltip(
                    message: Localizations.localeOf(context).languageCode == 'ar'
                        ? 'الأقرب'
                        : 'Nearest',
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 38.h,
                      height: 38.h,
                      decoration: BoxDecoration(
                        color: _isNear ? AppColors.roadikYellow : c.inputBg,
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(
                          color: _isNear
                              ? AppColors.roadikYellow
                              : c.inputBorder,
                          width: 1.0,
                        ),
                      ),
                      child: Center(
                        child: _isLoadingLocation
                            ? SizedBox(
                                width: 14.sp,
                                height: 14.sp,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.roadikYellow,
                                ),
                              )
                            : Icon(
                                Icons.my_location_rounded,
                                size: 16.sp,
                                color: _isNear ? Colors.black : AppColors.roadikYellow,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 6.w),

              // Filter Pop-up Button
              GestureDetector(
                onTap: _showInstagramFilterSheet,
                child: Container(
                  width: 38.h,
                  height: 38.h,
                  decoration: BoxDecoration(
                    color: _hasActiveFilters
                        ? AppColors.roadikYellow
                        : c.inputBg,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: _hasActiveFilters
                          ? AppColors.roadikYellow
                          : c.inputBorder,
                      width: 1.0,
                    ),
                  ),
                  child: Center(
                    child: FaIcon(
                      FontAwesomeIcons.sliders,
                      color: _hasActiveFilters ? Colors.black : c.textPrimary,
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
                          : c.inputBg,
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(
                        color: _vehicleMake != null
                            ? AppColors.roadikYellow
                            : c.inputBorder,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.directions_car_filled_rounded,
                        color: _vehicleMake != null
                            ? Colors.black
                            : c.textPrimary,
                        size: 17.sp,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),

          // 2. Primary Toggle Tabs: [الكل / All] vs [الريلات / Reels] vs [الأنشطة / Businesses]
          Container(
            padding: EdgeInsets.all(3.r),
            decoration: BoxDecoration(
              color: c.surfaceSecondary,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: c.border, width: 1.0),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildTopSegmentTab(
                    title: Localizations.localeOf(context).languageCode == 'ar'
                        ? 'الكل'
                        : 'All',
                    icon: FontAwesomeIcons.layerGroup,
                    isSelected: _selectedViewTab == 'all',
                    onTap: () => setState(() => _selectedViewTab = 'all'),
                  ),
                ),
                Expanded(
                  child: _buildTopSegmentTab(
                    title: Localizations.localeOf(context).languageCode == 'ar'
                        ? 'الريلات'
                        : 'Reels',
                    icon: FontAwesomeIcons.circlePlay,
                    isSelected: _selectedViewTab == 'reels',
                    onTap: () => setState(() => _selectedViewTab = 'reels'),
                  ),
                ),
                Expanded(
                  child: _buildTopSegmentTab(
                    title: Localizations.localeOf(context).languageCode == 'ar'
                        ? 'الأنشطة'
                        : 'Businesses',
                    icon: FontAwesomeIcons.shop,
                    isSelected: _selectedViewTab == 'businesses',
                    onTap: () =>
                        setState(() => _selectedViewTab = 'businesses'),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),

          // 3. Primary Categories Bar (Pinned "الكل" + Scrollable Main Categories)
          SizedBox(
            height: 32.h,
            child: Row(
              children: [
                // Pinned "الكل" Chip
                GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _selectedMainCategory = null;
                      _filterCategory = 'all';
                      _selectedSubcategory = 'all';
                    });
                    if (_categoryScrollController.hasClients) {
                      _categoryScrollController.animateTo(
                        0,
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOutCubic,
                      );
                    }
                    _fetchExploreData(clearOnLoad: true);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 5.h),
                    decoration: BoxDecoration(
                      color: _selectedMainCategory == null
                          ? AppColors.roadikYellow
                          : c.surface,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: _selectedMainCategory == null
                            ? AppColors.roadikYellow
                            : c.border,
                        width: 1.0,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        Localizations.localeOf(context).languageCode == 'ar'
                            ? 'الكل'
                            : 'All',
                        style: TextStyle(
                          color: _selectedMainCategory == null
                              ? Colors.black
                              : c.textSecondary,
                          fontWeight: _selectedMainCategory == null
                              ? FontWeight.bold
                              : FontWeight.w500,
                          fontSize: 11.sp,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                // Scrollable categories
                Expanded(
                  child: ListView.separated(
                    controller: _categoryScrollController,
                    scrollDirection: Axis.horizontal,
                    itemCount: _effectiveMainCategories.length,
                    separatorBuilder: (_, __) => SizedBox(width: 8.w),
                    itemBuilder: (context, idx) {
                      final cat = _effectiveMainCategories[idx];
                      final isSelected = _selectedMainCategory?.id == cat.id;
                      final label = cat.titleKey.startsWith('app_') ||
                              cat.titleKey.startsWith('category_')
                          ? _t(cat.titleKey)
                          : (Localizations.localeOf(context).languageCode == 'ar'
                              ? _t(cat.titleKey)
                              : cat.titleKey);

                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            if (_selectedMainCategory?.id == cat.id) {
                              _selectedMainCategory = null;
                              _filterCategory = 'all';
                            } else {
                              _selectedMainCategory = cat;
                              _filterCategory = cat.id;
                            }
                            _selectedSubcategory = 'all';
                          });
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            _scrollToSelectedCategory();
                          });
                          _fetchExploreData(clearOnLoad: true);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 5.h,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.roadikYellow : c.surface,
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: isSelected ? AppColors.roadikYellow : c.border,
                              width: 1.0,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              label,
                              style: TextStyle(
                                color: isSelected ? Colors.black : c.textSecondary,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                fontSize: 11.sp,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // 4. Subcategories Bar (Dynamic: Only displayed when a main category is selected!)
          if (_selectedMainCategory != null &&
              _currentSubcategories.isNotEmpty) ...[
            SizedBox(height: 6.h),
            SizedBox(
              height: 28.h,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _currentSubcategories.length,
                separatorBuilder: (_, __) => SizedBox(width: 6.w),
                itemBuilder: (context, idx) {
                  final item = _currentSubcategories[idx];
                  final isSelected = _selectedSubcategory == item['id'];
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        if (_selectedSubcategory == item['id']) {
                          _selectedSubcategory = 'all';
                        } else {
                          _selectedSubcategory = item['id']!;
                        }
                      });
                      _fetchExploreData(clearOnLoad: true);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: EdgeInsets.symmetric(
                        horizontal: 11.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.roadikYellow.withValues(alpha: 0.18)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.roadikYellow
                              : c.border.withValues(alpha: 0.6),
                          width: 1.0,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          _subCategoryName(item),
                          style: TextStyle(
                            color: isSelected
                                ? AppColors.roadikYellow
                                : c.textMuted,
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
          ],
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
    final c = AppColors.of(context);
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(vertical: 7.h),
        decoration: BoxDecoration(
          color: isSelected
              ? (c.isDark ? Colors.white : Colors.white)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(9.r),
          boxShadow: isSelected && !c.isDark
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FaIcon(
              icon,
              size: 13.sp,
              color: isSelected
                  ? (c.isDark ? Colors.black : AppColors.roadikRed)
                  : c.textSecondary,
            ),
            SizedBox(width: 7.w),
            Flexible(
              child: Text(
                title,
                style: TextStyle(
                  color: isSelected
                      ? (c.isDark ? Colors.black : AppColors.roadikRed)
                      : c.textSecondary,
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
  Widget _buildVerifiedBusinessCard(BusinessSummary item) {
    final hasLogo = item.logoUrl != null && item.logoUrl!.isNotEmpty;

    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.sellerProfile,
        arguments: <String, dynamic>{
          'business_slug': item.slug,
          'public_id': item.id?.toString() ?? item.slug,
          'name': item.name,
          'category': item.businessType,
          'city': item.city,
          'rating': item.reviewsAverage != null
              ? item.reviewsAverage!.toStringAsFixed(1)
              : '',
          'reviews': item.reviewsCount.toString(),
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
                      if (item.verified) ...[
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
                      ],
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
                  Row(
                    children: [
                      Text(
                        item.businessType,
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          color: AppColors.roadikYellow,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (item.city.isNotEmpty) ...[
                        Text(
                          ' • ',
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: Colors.white38,
                          ),
                        ),
                        Flexible(
                          child: Text(
                            item.city,
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: Colors.white60,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (item.reviewsAverage != null && item.reviewsAverage! > 0) ...[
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
                          '${item.reviewsAverage!.toStringAsFixed(1)} (${item.reviewsCount})',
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
                color: const Color(0xFF2C3240),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white12),
              ),
              child: ClipOval(
                child: hasLogo
                    ? Image.network(
                        item.logoUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildFallbackLogo(item.name),
                      )
                    : _buildFallbackLogo(item.name),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackLogo(String name) {
    final initials = name.trim().isNotEmpty
        ? name
            .trim()
            .split(' ')
            .map((s) => s.isNotEmpty ? s[0] : '')
            .take(2)
            .join()
        : 'R';
    return Center(
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white70,
          fontWeight: FontWeight.bold,
          fontSize: 9.sp,
        ),
      ),
    );
  }

  // 4. Instagram 3-in-a-Row Reel Tile
  Widget _buildInstagramReelGridTile(ReelVideoItem item, int index) {
    final posterUrl = item.thumbnailUrl;
    final isNetwork = posterUrl.startsWith('http');

    return GestureDetector(
      onTap: () => _openReelAt(index),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (isNetwork)
              Image.network(
                posterUrl,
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
              )
            else
              Image.asset(
                posterUrl.isNotEmpty
                    ? posterUrl
                    : 'assets/images/reels/reel_new_cars.webp',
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
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9.5.sp,
                  fontWeight: FontWeight.bold,
                  height: 1.15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReelsGridShimmer(RoadikThemeColors c, {int count = 6}) {
    final baseColor = c.isDark ? const Color(0xFF161922) : const Color(0xFFE5E7EB);
    final highlightColor = c.isDark ? const Color(0xFF262C3A) : const Color(0xFFF3F4F6);

    return SliverPadding(
      key: const Key('explore_reels_shimmer'),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 5.w,
          mainAxisSpacing: 5.h,
          childAspectRatio: 0.62,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => Shimmer.fromColors(
            baseColor: baseColor,
            highlightColor: highlightColor,
            child: Container(
              decoration: BoxDecoration(
                color: baseColor,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(
                  color: c.isDark ? const Color(0xFF242A38) : Colors.grey.withValues(alpha: 0.15),
                  width: 0.8,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    bottom: 8.h,
                    left: 8.w,
                    child: Container(
                      width: 14.r,
                      height: 14.r,
                      decoration: BoxDecoration(
                        color: highlightColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8.h,
                    right: 8.w,
                    left: 28.w,
                    child: Container(
                      height: 8.h,
                      decoration: BoxDecoration(
                        color: highlightColor,
                        borderRadius: BorderRadius.circular(3.r),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          childCount: count,
        ),
      ),
    );
  }

  Widget _buildBusinessesListShimmer(RoadikThemeColors c, {int count = 4}) {
    final baseColor = c.isDark ? const Color(0xFF14171E) : const Color(0xFFF3F4F6);
    final highlightColor = c.isDark ? const Color(0xFF262C3A) : Colors.white;
    final placeholderColor = c.isDark ? const Color(0xFF222838) : const Color(0xFFE5E7EB);

    return SliverPadding(
      key: const Key('explore_businesses_shimmer'),
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => Shimmer.fromColors(
            baseColor: baseColor,
            highlightColor: highlightColor,
            child: Container(
              margin: EdgeInsets.only(bottom: 8.h),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: baseColor,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: c.isDark ? const Color(0xFF262C3A) : Colors.grey.withValues(alpha: 0.2),
                  width: 1.0,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 13.r,
                              height: 13.r,
                              decoration: BoxDecoration(
                                color: placeholderColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: 6.w),
                            Container(
                              width: 120.w,
                              height: 12.h,
                              decoration: BoxDecoration(
                                color: placeholderColor,
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 7.h),
                        Container(
                          width: 80.w,
                          height: 10.h,
                          decoration: BoxDecoration(
                            color: placeholderColor,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Row(
                          children: [
                            Container(
                              width: 10.r,
                              height: 10.r,
                              decoration: BoxDecoration(
                                color: placeholderColor,
                                borderRadius: BorderRadius.circular(2.r),
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Container(
                              width: 45.w,
                              height: 9.h,
                              decoration: BoxDecoration(
                                color: placeholderColor,
                                borderRadius: BorderRadius.circular(3.r),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Container(
                    width: 38.r,
                    height: 38.r,
                    decoration: BoxDecoration(
                      color: placeholderColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          ),
          childCount: count,
        ),
      ),
    );
  }
}
