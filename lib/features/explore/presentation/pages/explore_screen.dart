import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shimmer/shimmer.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/explore/domain/vehicle_filter_selection.dart';
import 'package:roadik/features/explore/presentation/controllers/vehicle_filter_controller.dart';
import 'package:roadik/features/explore/presentation/widgets/vehicle_filter_fields.dart';
import 'package:roadik/features/explore/presentation/widgets/vehicle_filter_sheet.dart';
import 'package:roadik/features/home/presentation/widgets/roadik_categories_grid.dart';
import 'package:roadik/features/home/presentation/widgets/roadik_drawer.dart';
import 'package:roadik/features/home/presentation/cubit/home_location_service.dart';
import 'package:roadik/features/reels/presentation/pages/reels_screen.dart';
import 'package:roadik/features/reels/presentation/widgets/reel_grid_card_components.dart';
import 'package:roadik/features/reels/services/reel_cache_service.dart';
import 'package:roadik/features/reels/services/reel_thumbnail_service.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';
import 'package:roadik/features/reels/data/feed_reel_adapter.dart';
import 'package:roadik/features/explore/data/discovery_api.dart';
import 'package:roadik/injection_container.dart';

class ExploreScreen extends StatefulWidget {
  final RoadikCategoryItem? initialCategory;
  final String initialFocus; // 'businesses', 'reels'
  final String? initialCategorySlug;
  final String? initialVehicleBrand;
  final String? initialIntent;
  final String? initialSearch;
  final Object? discoveryApi;
  final Object? locationService;
  final bool showBackButton;
  final bool openFiltersInitially;

  const ExploreScreen({
    super.key,
    this.initialCategory,
    this.initialFocus = 'all',
    this.initialCategorySlug,
    this.initialVehicleBrand,
    this.initialIntent,
    this.initialSearch,
    this.discoveryApi,
    this.locationService,
    this.showBackButton = true,
    this.openFiltersInitially = false,
  });

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _categoryScrollController = ScrollController();
  List<DiscoveryCategory>? _apiCategories;
  String? _lastLocaleCode;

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
  String? _filterIntent;
  String? _vehicleMake;
  String? _vehicleModel;
  String? _vehicleYear;
  String? _vehicleGeneration;
  String? _vehicleTrim;
  int? _vehicleModelId;
  int? _vehicleGenerationId;
  int? _vehicleTrimId;
  int _exploreRequestRevision = 0;

  List<VehicleMakeItem> _apiMakes = [];
  List<VehicleModelItem> _apiModels = [];

  bool get _hasActiveFilters =>
      _filterCategory != 'all' ||
      _selectedMainCategory != null ||
      _selectedSubcategory != 'all' ||
      _filterIntent != null ||
      _vehicleMake != null ||
      _vehicleModel != null ||
      _vehicleYear != null ||
      _vehicleGeneration != null ||
      _vehicleTrim != null ||
      _isNear;

  String _t(String key) => AppLocalizations.of(context)?.translate(key) ?? key;

  static const Map<String, List<Map<String, String>>> _categorySubcategories = {
    'maintenance-repair': [
      {'id': 'all', 'nameAr': 'الكل', 'nameEn': 'All'},
      {'id': 'mechanics', 'nameAr': 'ميكانيكا', 'nameEn': 'Mechanics'},
      {
        'id': 'electrical',
        'nameAr': 'كهرباء سيارات',
        'nameEn': 'Auto Electric',
      },
      {'id': 'suspension', 'nameAr': 'عفشة ومساعدين', 'nameEn': 'Suspension'},
      {'id': 'oil-change', 'nameAr': 'زيوت وفلاتر', 'nameEn': 'Oils & Filters'},
      {'id': 'brakes', 'nameAr': 'فرامل', 'nameEn': 'Brakes'},
    ],
    'vehicles': [
      {'id': 'all', 'nameAr': 'الكل', 'nameEn': 'All'},
      {
        'id': 'buy-new-vehicle',
        'nameAr': 'سيارات جديدة',
        'nameEn': 'New Cars',
        'intent': 'vehicle',
      },
      {
        'id': 'buy-used-vehicle',
        'nameAr': 'سيارات مستعملة',
        'nameEn': 'Used Cars',
        'intent': 'vehicle',
      },
      {
        'id': 'rent-vehicle',
        'nameAr': 'تأجير سيارات',
        'nameEn': 'Car Rental',
        'intent': 'vehicle',
      },
      {
        'id': 'car-dealers',
        'nameAr': 'تجار معتمدون',
        'nameEn': 'Certified Dealers',
      },
    ],
    'detailing-protection': [
      {'id': 'all', 'nameAr': 'الكل', 'nameEn': 'All'},
      {'id': 'car-wash', 'nameAr': 'غسيل وتلميع', 'nameEn': 'Wash & Polish'},
      {
        'id': 'nano-ceramic',
        'nameAr': 'نانو سيراميك',
        'nameEn': 'Nano Ceramic',
      },
      {'id': 'ppf-wrap', 'nameAr': 'أفلام PPF', 'nameEn': 'PPF & Protection'},
      {'id': 'tinting', 'nameAr': 'عازل وفاميه', 'nameEn': 'Window Tinting'},
    ],
    'roadside-assistance': [
      {'id': 'all', 'nameAr': 'الكل', 'nameEn': 'All'},
      {'id': 'towing', 'nameAr': 'ونش وإنقاذ', 'nameEn': 'Towing & Rescue'},
      {
        'id': 'mobile-battery',
        'nameAr': 'بطارية متنقلة',
        'nameEn': 'Mobile Battery',
      },
      {
        'id': 'fuel-delivery',
        'nameAr': 'توصيل وقود',
        'nameEn': 'Fuel Delivery',
      },
    ],
    'products': [
      {'id': 'all', 'nameAr': 'الكل', 'nameEn': 'All'},
      {
        'id': 'accessories',
        'nameAr': 'كماليات وزيوت',
        'nameEn': 'Accessories & Oils',
      },
      {'id': 'spare-parts', 'nameAr': 'قطع غيار', 'nameEn': 'Spare Parts'},
      {'id': 'batteries', 'nameAr': 'بطاريات', 'nameEn': 'Batteries'},
      {'id': 'oils', 'nameAr': 'زيوت وسوائل', 'nameEn': 'Oils & Fluids'},
    ],
    'tires-batteries': [
      {'id': 'all', 'nameAr': 'الكل', 'nameEn': 'All'},
      {
        'id': 'tires',
        'nameAr': 'إطارات وبطاريات',
        'nameEn': 'Tires & Batteries',
      },
      {
        'id': 'batteries',
        'nameAr': 'بطاريات سيارات',
        'nameEn': 'Car Batteries',
      },
    ],
  };

  @override
  void initState() {
    super.initState();
    _selectedMainCategory = widget.initialCategory;
    final rawSearch = widget.initialSearch?.trim();
    if (rawSearch != null && rawSearch.isNotEmpty) {
      _searchQuery = rawSearch;
      _searchController.text = rawSearch;
    }
    final rawIntent = widget.initialIntent?.trim();
    if (rawIntent != null && rawIntent.isNotEmpty) {
      _filterIntent = rawIntent;
    }
    final rawMake = widget.initialVehicleBrand?.trim();
    final requestedMake = rawMake?.toLowerCase();
    if (requestedMake != null && requestedMake.isNotEmpty) {
      _vehicleMake = switch (requestedMake) {
        'hyundai' || 'هيونداي' => 'hyundai',
        'nissan' || 'نيسان' => 'nissan',
        'mercedes' || 'mercedes-benz' || 'مرسيدس' => 'mercedes-benz',
        'mazda' || 'مازدا' => 'mazda',
        'bmw' || 'بي إم دبليو' => 'bmw',
        'toyota' || 'تويوتا' => 'Toyota',
        'peugeot' || 'بيجو' => 'peugeot',
        'mg' || 'إم جي' => 'mg',
        'kia' || 'كيا' => 'kia',
        'chevrolet' || 'شيفروليه' => 'chevrolet',
        'mitsubishi' || 'ميتسوبيشي' => 'mitsubishi',
        'audi' || 'أودي' => 'Audi',
        _ => rawMake!,
      };
    }
    final categorySlug = widget.initialCategorySlug?.trim();
    if (_selectedMainCategory == null &&
        categorySlug != null &&
        categorySlug.isNotEmpty) {
      for (final category in RoadikCategoriesGrid.categories) {
        if (category.id == categorySlug) {
          _selectedMainCategory = category;
          break;
        }
      }
      if (_selectedMainCategory == null) {
        for (final entry in _categorySubcategories.entries) {
          final matchedSub = entry.value.any(
            (sub) => sub['id'] == categorySlug && categorySlug != 'all',
          );
          if (matchedSub) {
            _selectedMainCategory = RoadikCategoriesGrid.categories
                .where((c) => c.id == entry.key)
                .firstOrNull;
            _selectedSubcategory = categorySlug;
            break;
          }
        }
      }
      if (_selectedMainCategory == null) {
        // Backend-only category/sub-category slug: send immediately in FeedQuery
        // and sync the visual selection once _loadDynamicCategories completes.
        _selectedSubcategory = categorySlug;
        _filterCategory = categorySlug;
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
      if (widget.openFiltersInitially) {
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) {
            _showInstagramFilterSheet();
          }
        });
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context).languageCode;
    if (_lastLocaleCode != null && _lastLocaleCode != locale) {
      _lastLocaleCode = locale;
      unawaited(_loadDynamicCategories());
      unawaited(_fetchExploreData());
    } else {
      _lastLocaleCode ??= locale;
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

  void _updateExploreState(VoidCallback update) => setState(update);

  // =========================================================================
  // Category & Data Getters
  // =========================================================================

  List<Map<String, String>> _getSubcategoriesFor(String? categoryId) {
    if (categoryId == null || categoryId == 'all') {
      return const [];
    }
    if (_apiCategories != null && _apiCategories!.isNotEmpty) {
      final matching = _apiCategories!.where((c) => c.slug == categoryId);
      if (matching.isNotEmpty && matching.first.children.isNotEmpty) {
        return [
          {'id': 'all', 'nameAr': 'الكل', 'nameEn': 'All'},
          ...matching.first.children.map(
            (child) => {
              'id': child.slug,
              'nameAr': child.name,
              'nameEn': child.name,
              if (categoryId == 'vehicles') 'intent': 'vehicle',
            },
          ),
        ];
      }
    }
    return _categorySubcategories[categoryId] ?? const [];
  }

  List<Map<String, String>> get _currentSubcategories =>
      _getSubcategoriesFor(_selectedMainCategory?.id);

  List<RoadikCategoryItem> get _effectiveMainCategories {
    if (_apiCategories == null || _apiCategories!.isEmpty) {
      return RoadikCategoriesGrid.categories;
    }
    final knownMap = {for (final c in RoadikCategoriesGrid.categories) c.id: c};
    final result = <RoadikCategoryItem>[];
    for (final apiCat in _apiCategories!) {
      final fallback = knownMap[apiCat.slug];
      final apiName = apiCat.name.trim();
      result.add(
        RoadikCategoryItem(
          id: apiCat.slug,
          titleKey: apiName.isNotEmpty
              ? apiName
              : (fallback?.titleKey ?? apiCat.slug),
          descriptionKey: apiCat.description?.trim().isNotEmpty == true
              ? apiCat.description!.trim()
              : (fallback?.descriptionKey ?? ''),
          imagePath: apiCat.imageUrl?.trim().isNotEmpty == true
              ? apiCat.imageUrl!.trim()
              : (fallback?.imagePath ??
                    'assets/images/categories/cat_maintenance.webp'),
          accentColor: fallback?.accentColor ?? AppColors.roadikYellow,
        ),
      );
    }
    return result.isNotEmpty ? result : RoadikCategoriesGrid.categories;
  }

  /// Displays the backend-provided category name directly without local
  /// re-translation; falls back to `_t` only while using static placeholders.
  String _categoryDisplayLabel(RoadikCategoryItem cat) {
    if (_apiCategories != null && _apiCategories!.isNotEmpty) {
      return cat.titleKey;
    }
    return _t(cat.titleKey);
  }

  String _subCategoryName(Map<String, String> item) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return (isArabic ? item['nameAr'] : item['nameEn']) ?? item['nameAr'] ?? '';
  }

  String _activeVehicleSummary() {
    if (_vehicleMake == null) return '';
    final normalizedMake = _vehicleMake!.toLowerCase();
    final makeItem = _apiMakes
        .where((m) => m.slug.toLowerCase() == normalizedMake)
        .firstOrNull;
    final brand =
        makeItem?.name ??
        switch (normalizedMake) {
          'hyundai' => _t(AppStringsCatalog03.hyundai),
          'nissan' => _t(AppStringsCatalog03.nissan),
          'mercedes' || 'mercedes-benz' => _t(AppStringsCatalog03.mercedesBenz),
          'toyota' => _t(AppStringsCatalog03.toyota),
          'bmw' => _t(AppStringsCatalog03.bmw),
          'mazda' => _t(AppStringsCatalog03.mazda),
          'kia' => _t(AppStringsCatalog03.kia),
          'chevrolet' => _t(AppStringsCatalog03.chevrolet),
          'peugeot' => _t(AppStringsCatalog03.peugeot),
          'mg' => _t(AppStringsCatalog03.mg),
          'mitsubishi' => _t(AppStringsCatalog03.mitsubishi),
          'audi' => _t(AppStringsCatalog03.audi),
          _ => _vehicleMake!,
        };
    final parts = [brand];
    if (_vehicleModel != null) {
      final modelItem = _apiModels
          .where((m) => m.slug == _vehicleModel)
          .firstOrNull;
      parts.add(modelItem?.name ?? _vehicleModel!);
    }
    if (_vehicleYear != null) parts.add(_vehicleYear!);
    return parts.join(' ');
  }

  // =========================================================================
  // Vehicle Options
  // =========================================================================

  Future<void> _loadDynamicCategories() async {
    try {
      final DiscoveryApi api = widget.discoveryApi is DiscoveryApi
          ? widget.discoveryApi as DiscoveryApi
          : sl<DiscoveryApi>();
      final locale = Localizations.localeOf(context).languageCode;
      final cats = await api.getCategories(locale: locale);
      final makes = await api.getVehicleMakes(locale: locale);
      if (mounted) {
        _updateExploreState(() {
          _apiCategories = cats;
          _apiMakes = makes;
          _syncInitialDynamicCategory(cats);
        });
        _scrollToSelectedCategory();
      }
    } catch (_) {}
  }

  void _syncInitialDynamicCategory(List<DiscoveryCategory> cats) {
    final target = widget.initialCategorySlug?.trim().toLowerCase();
    if (target == null || target.isEmpty || _selectedMainCategory != null) {
      return;
    }
    for (final cat in cats) {
      if (cat.slug.toLowerCase() == target) {
        final item = _effectiveMainCategories
            .where((c) => c.id.toLowerCase() == cat.slug.toLowerCase())
            .firstOrNull;
        if (item != null) {
          _selectedMainCategory = item;
          _selectedSubcategory = 'all';
          _filterCategory = item.id;
        }
        return;
      }
      for (final child in cat.children) {
        if (child.slug.toLowerCase() == target) {
          final item = _effectiveMainCategories
              .where((c) => c.id.toLowerCase() == cat.slug.toLowerCase())
              .firstOrNull;
          if (item != null) {
            _selectedMainCategory = item;
            _selectedSubcategory = child.slug;
            _filterCategory = item.id;
          }
          return;
        }
      }
    }
  }

  void _scrollToSelectedCategory() {
    if (!_categoryScrollController.hasClients ||
        _selectedMainCategory == null) {
      return;
    }
    final idx = _effectiveMainCategories.indexWhere(
      (c) => c.id == _selectedMainCategory?.id,
    );
    if (idx != -1) {
      final targetOffset = (idx * 80.0) - 20.0;
      _categoryScrollController.animateTo(
        targetOffset.clamp(
          0.0,
          _categoryScrollController.position.maxScrollExtent,
        ),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  FeedQuery get _currentFilters {
    final categoryFilter = _selectedSubcategory != 'all'
        ? _selectedSubcategory
        : _selectedMainCategory?.id;

    return FeedQuery(
      locale: Localizations.localeOf(context).languageCode,
      tab: 'for_you',
      near: _isNear,
      latitude: _deviceLat,
      longitude: _deviceLng,
      search: _searchQuery.trim().isEmpty ? null : _searchQuery.trim(),
      category: categoryFilter,
      intent: _filterIntent,
      make: _vehicleMake,
      model: _vehicleModel,
      modelId: _vehicleModelId,
      generationId: _vehicleGenerationId,
      trimId: _vehicleTrimId,
      year: _vehicleYear != null ? int.tryParse(_vehicleYear!) : null,
      generation: _vehicleGeneration,
      trim: _vehicleTrim,
    );
  }

  Future<void> _fetchExploreData({
    bool isRefresh = false,
    bool clearOnLoad = false,
  }) async {
    final requestRevision = ++_exploreRequestRevision;
    final DiscoveryApi api = widget.discoveryApi is DiscoveryApi
        ? widget.discoveryApi as DiscoveryApi
        : sl<DiscoveryApi>();
    final query = _currentFilters;

    if (mounted && !isRefresh) {
      _updateExploreState(() {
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
      ReelThumbnailService.instance.seedFromFeedReels(reelsPage.items);
      if (mounted && requestRevision == _exploreRequestRevision) {
        _updateExploreState(() {
          _liveReels = reelsPage.items.map(feedReelToPlayerItem).toList();
          _isLoadingReels = false;
        });
      }
    } catch (_) {
      if (mounted && requestRevision == _exploreRequestRevision) {
        _updateExploreState(() => _isLoadingReels = false);
      }
    }

    try {
      final businessesPage = await api.getBusinesses(
        query,
        page: 1,
        perPage: 30,
      );
      if (mounted && requestRevision == _exploreRequestRevision) {
        _updateExploreState(() {
          _liveBusinesses = businessesPage.items;
          _isLoadingBusinesses = false;
        });
      }
    } catch (_) {
      if (mounted && requestRevision == _exploreRequestRevision) {
        _updateExploreState(() => _isLoadingBusinesses = false);
      }
    }
  }

  Future<void> _toggleNearLocation() async {
    if (_isNear) {
      _updateExploreState(() {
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

    _updateExploreState(() => _isLoadingLocation = true);

    try {
      final service = widget.locationService is HomeLocationService
          ? widget.locationService as HomeLocationService
          : const HomeLocationService();
      final pos = await service.getCurrentLocationWithRecovery(context);
      if (mounted) {
        if (pos != null) {
          _updateExploreState(() {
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
          _updateExploreState(() {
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
        _updateExploreState(() {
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

  void _openReelAt(int index) {
    if (_displayedReels.isEmpty) {
      AppToast.showError(context, 'لا توجد ريلز لهذه التصفية حالياً');
      return;
    }
    final reel = _displayedReels[index.clamp(0, _displayedReels.length - 1)];
    final slug = reel.backendReference ?? reel.id;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            ReelsScreen(initialReelSlug: slug, initialFilters: _currentFilters),
      ),
    );
  }

  void _resetVehicleSelection() {
    _vehicleMake = null;
    _vehicleModel = null;
    _vehicleYear = null;
    _vehicleGeneration = null;
    _vehicleTrim = null;
    _vehicleModelId = null;
    _vehicleGenerationId = null;
    _vehicleTrimId = null;
    _apiModels = [];
  }

  void _clearVehicleFilters() {
    _resetVehicleSelection();
    _fetchExploreData(clearOnLoad: true);
  }

  VehicleFilterController _createVehicleFilterController(
    DiscoveryApi api,
    String locale,
  ) => VehicleFilterController(
    api: api,
    locale: locale,
    makes: _apiMakes,
    initial: VehicleFilterSelection(
      make: _vehicleMake,
      model: _vehicleModel,
      year: int.tryParse(_vehicleYear ?? ''),
      generation: _vehicleGeneration,
      trim: _vehicleTrim,
      modelId: _vehicleModelId,
      generationId: _vehicleGenerationId,
      trimId: _vehicleTrimId,
    ),
  );

  void _applyVehicleSelection(
    VehicleFilterSelection selection,
    VehicleFilterController controller,
  ) {
    _vehicleMake = selection.make;
    _vehicleModel = selection.model;
    _vehicleYear = selection.year?.toString();
    _vehicleGeneration = selection.generation;
    _vehicleTrim = selection.trim;
    _vehicleModelId = selection.modelId;
    _vehicleGenerationId = selection.generationId;
    _vehicleTrimId = selection.trimId;
    _apiMakes = controller.makes;
    _apiModels = controller.models;
  }

  @visibleForTesting
  Future<void> showVehicleFilterSheet() => _showVehicleFilterSheet();

  Future<void> _showVehicleFilterSheet() async {
    final api = widget.discoveryApi is DiscoveryApi
        ? widget.discoveryApi as DiscoveryApi
        : sl<DiscoveryApi>();
    final controller = _createVehicleFilterController(
      api,
      Localizations.localeOf(context).languageCode,
    );
    unawaited(controller.initialize());
    try {
      final selection = await showModalBottomSheet<VehicleFilterSelection>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => VehicleFilterSheet(controller: controller),
      );
      if (mounted && selection != null) {
        _updateExploreState(
          () => _applyVehicleSelection(selection, controller),
        );
        _fetchExploreData(clearOnLoad: true);
      }
    } finally {
      controller.dispose();
    }
  }

  void _showInstagramFilterSheet() {
    final DiscoveryApi api = widget.discoveryApi is DiscoveryApi
        ? widget.discoveryApi as DiscoveryApi
        : sl<DiscoveryApi>();
    final locale = Localizations.localeOf(context).languageCode;
    final isArabic = locale == 'ar';

    String tempCategory = _filterCategory;
    String tempSubcategory = _selectedSubcategory;
    String? tempIntent = _filterIntent;
    bool tempNear = _isNear;
    final vehicleController = _createVehicleFilterController(api, locale);
    unawaited(vehicleController.initialize());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return ListenableBuilder(
          listenable: vehicleController,
          builder: (context, _) => StatefulBuilder(
            builder: (context, setSheetState) {
              final c = AppColors.of(context);

              final activeSubcategories = _getSubcategoriesFor(tempCategory);

              return Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.88,
                ),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(24.r),
                  ),
                  border: Border.all(color: c.border, width: 1.0),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Drag Handle
                    Center(
                      child: Container(
                        width: 40.w,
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
                        Expanded(
                          child: Row(
                            children: [
                              FaIcon(
                                FontAwesomeIcons.sliders,
                                size: 14.sp,
                                color: c.isDark
                                    ? AppColors.roadikYellow
                                    : AppColors.roadikRed,
                              ),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: Text(
                                  _t(AppStringsCatalog09.filtersAndCategories),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.bold,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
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
                    Divider(color: c.border, height: 20),

                    // Scrollable Body
                    Flexible(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. Categories Section
                            Text(
                              _t(AppStringsCatalog09.serviceOrBusinessCategory),
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.bold,
                                color: c.textSecondary,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Wrap(
                              spacing: 8.w,
                              runSpacing: 6.h,
                              children: [
                                _buildFilterChoiceChip(
                                  _t(AppStringsCatalog09.allCategories),
                                  tempCategory == 'all',
                                  () {
                                    setSheetState(() {
                                      tempCategory = 'all';
                                      tempSubcategory = 'all';
                                      tempIntent = null;
                                    });
                                  },
                                ),
                                ..._effectiveMainCategories.map((cat) {
                                  final label = _categoryDisplayLabel(cat);
                                  return _buildFilterChoiceChip(
                                    label,
                                    tempCategory == cat.id,
                                    () {
                                      setSheetState(() {
                                        tempCategory = cat.id;
                                        tempSubcategory = 'all';
                                        tempIntent = null;
                                      });
                                    },
                                  );
                                }),
                              ],
                            ),

                            // 1.5. Subcategories / Types Section (Web parity: New/Used/Rental)
                            if (tempCategory != 'all' &&
                                activeSubcategories.isNotEmpty) ...[
                              SizedBox(height: 16.h),
                              Text(
                                tempCategory == 'vehicles'
                                    ? (isArabic
                                          ? 'النوع (سيارات جديدة / مستعملة / تأجير)'
                                          : 'Type (New / Used / Rental)')
                                    : (isArabic
                                          ? 'الخدمة الفرعية'
                                          : 'Subcategory'),
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.bold,
                                  color: c.textSecondary,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Wrap(
                                spacing: 8.w,
                                runSpacing: 6.h,
                                children: activeSubcategories.map((sub) {
                                  final subId = sub['id'] ?? '';
                                  final subName = isArabic
                                      ? (sub['nameAr'] ?? subId)
                                      : (sub['nameEn'] ?? subId);
                                  final isSelected = tempSubcategory == subId;
                                  return _buildFilterChoiceChip(
                                    subName,
                                    isSelected,
                                    () {
                                      setSheetState(() {
                                        tempSubcategory = subId;
                                        if (tempCategory == 'vehicles') {
                                          tempIntent = (subId != 'all')
                                              ? (sub['intent'] ?? 'vehicle')
                                              : null;
                                        } else {
                                          tempIntent = null;
                                        }
                                      });
                                    },
                                  );
                                }).toList(),
                              ),
                            ],

                            SizedBox(height: 18.h),

                            VehicleFilterFields(controller: vehicleController),
                            SizedBox(height: 18.h),

                            // 3. Location / Near Me Section
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 10.h,
                              ),
                              decoration: BoxDecoration(
                                color: c.inputBg,
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(
                                  color: tempNear
                                      ? (c.isDark
                                                ? AppColors.roadikYellow
                                                : AppColors.roadikRed)
                                            .withValues(alpha: 0.5)
                                      : c.border,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.my_location_rounded,
                                    size: 18.sp,
                                    color: tempNear
                                        ? (c.isDark
                                              ? AppColors.roadikYellow
                                              : AppColors.roadikRed)
                                        : c.textSecondary,
                                  ),
                                  SizedBox(width: 10.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          isArabic
                                              ? 'ترتيب حسب الأقرب لموقعي (GPS)'
                                              : 'Sort by nearest to my location',
                                          style: TextStyle(
                                            fontSize: 12.5.sp,
                                            fontWeight: FontWeight.bold,
                                            color: c.textPrimary,
                                          ),
                                        ),
                                        SizedBox(height: 2.h),
                                        Text(
                                          isArabic
                                              ? 'إظهار الورش والخدمات الأقرب لك أولاً'
                                              : 'Show closest businesses and services first',
                                          style: TextStyle(
                                            fontSize: 10.5.sp,
                                            color: c.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Switch.adaptive(
                                    value: tempNear,
                                    activeTrackColor: c.isDark
                                        ? AppColors.roadikYellow
                                        : AppColors.roadikRed,
                                    onChanged: (val) {
                                      setSheetState(() => tempNear = val);
                                    },
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 16.h),
                          ],
                        ),
                      ),
                    ),

                    // Action Buttons: Apply & Reset
                    Divider(color: c.border, height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 42.h,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: c.isDark
                                    ? AppColors.roadikYellow
                                    : AppColors.roadikRed,
                                foregroundColor: c.isDark
                                    ? Colors.black
                                    : Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                              ),
                              onPressed: vehicleController.isBusy
                                  ? null
                                  : () {
                                      Navigator.pop(ctx);
                                      _updateExploreState(() {
                                        _filterCategory = tempCategory;
                                        if (_filterCategory == 'all') {
                                          _selectedMainCategory = null;
                                        } else {
                                          _selectedMainCategory =
                                              _effectiveMainCategories
                                                  .where(
                                                    (c) =>
                                                        c.id == _filterCategory,
                                                  )
                                                  .firstOrNull;
                                        }
                                        _selectedSubcategory = tempSubcategory;
                                        _filterIntent = tempIntent;
                                        _applyVehicleSelection(
                                          vehicleController.selection,
                                          vehicleController,
                                        );
                                        _isNear = tempNear;
                                        if (!tempNear) {
                                          _deviceLat = null;
                                          _deviceLng = null;
                                        }
                                      });
                                      WidgetsBinding.instance
                                          .addPostFrameCallback((_) {
                                            _scrollToSelectedCategory();
                                          });
                                      if (_isNear && _deviceLat == null) {
                                        _isNear = false;
                                        _toggleNearLocation();
                                      } else {
                                        _fetchExploreData(clearOnLoad: true);
                                      }
                                    },
                              child: Text(
                                _t(AppStringsCatalog05.applyFiltersLabel),
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.bold,
                                  color: c.isDark ? Colors.black : Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        SizedBox(
                          height: 42.h,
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
                                tempCategory = 'all';
                                tempSubcategory = 'all';
                                tempIntent = null;
                                tempNear = false;
                              });
                              _updateExploreState(() {
                                _selectedMainCategory = null;
                                _selectedSubcategory = 'all';
                                _filterCategory = 'all';
                                _filterIntent = null;
                                _resetVehicleSelection();
                                _isNear = false;
                                _deviceLat = null;
                                _deviceLng = null;
                              });
                              Navigator.pop(ctx);
                              _fetchExploreData(clearOnLoad: true);
                            },
                            child: Text(
                              _t(AppStringsCatalog06.reset),
                              style: TextStyle(fontSize: 12.sp),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                  ],
                ),
              );
            },
          ),
        );
      },
    ).whenComplete(vehicleController.dispose);
  }

  Widget _buildFilterChoiceChip(
    String label,
    bool isSelected,
    VoidCallback onTap,
  ) {
    final c = AppColors.of(context);
    final activeColor = c.isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : c.chipBg,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isSelected ? activeColor : c.chipBorder,
            width: 1.0,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? (c.isDark ? Colors.black : Colors.white)
                : c.textSecondary,
            fontSize: 11.sp,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // Search and Top Controls
  // =========================================================================

  Widget _buildSearchAndFilterBlock() {
    final colors = AppColors.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Padding(
      padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 4.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildExploreSearchRow(colors, isArabic),
          SizedBox(height: 8.h),
          _buildExploreViewTabs(colors),
          SizedBox(height: 8.h),
          _buildExploreCategoryBar(colors),
          ..._buildExploreSubcategoryWidgets(colors),
        ],
      ),
    );
  }

  Widget _buildExploreSearchRow(RoadikThemeColors c, bool isArabic) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 38.h,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            decoration: BoxDecoration(
              color: c.inputBg,
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: c.inputBorder, width: 1.0),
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
                      _updateExploreState(() => _searchQuery = val);
                      _searchDebounceTimer?.cancel();
                      _searchDebounceTimer = Timer(
                        const Duration(milliseconds: 350),
                        () {
                          _fetchExploreData(clearOnLoad: true);
                        },
                      );
                    },
                    style: TextStyle(fontSize: 12.sp, color: c.textPrimary),
                    decoration: InputDecoration(
                      hintText: isArabic
                          ? 'ابحث في روديك...'
                          : 'Search Roadik...',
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
                      _updateExploreState(() => _searchQuery = '');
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

        // Nearest / Near Location Icon Button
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
                  color: _isNear
                      ? (c.isDark
                            ? AppColors.roadikYellow
                            : AppColors.roadikRed)
                      : c.inputBg,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: _isNear
                        ? (c.isDark
                              ? AppColors.roadikYellow
                              : AppColors.roadikRed)
                        : c.inputBorder,
                    width: 1.0,
                  ),
                ),
                child: Center(
                  child: _isLoadingLocation
                      ? SizedBox(
                          width: 14.sp,
                          height: 14.sp,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: c.isDark
                                ? AppColors.roadikYellow
                                : AppColors.roadikRed,
                          ),
                        )
                      : Icon(
                          Icons.my_location_rounded,
                          size: 16.sp,
                          color: _isNear
                              ? (c.isDark ? Colors.black : Colors.white)
                              : (c.isDark
                                    ? AppColors.roadikYellow
                                    : AppColors.roadikRed),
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
                  ? (c.isDark ? AppColors.roadikYellow : AppColors.roadikRed)
                  : c.inputBg,
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(
                color: _hasActiveFilters
                    ? (c.isDark ? AppColors.roadikYellow : AppColors.roadikRed)
                    : c.inputBorder,
                width: 1.0,
              ),
            ),
            child: Center(
              child: FaIcon(
                FontAwesomeIcons.sliders,
                color: _hasActiveFilters
                    ? (c.isDark ? Colors.black : Colors.white)
                    : c.textPrimary,
                size: 14.sp,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExploreViewTabs(RoadikThemeColors c) {
    return Container(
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
              onTap: () => _updateExploreState(() => _selectedViewTab = 'all'),
            ),
          ),
          Expanded(
            child: _buildTopSegmentTab(
              title: Localizations.localeOf(context).languageCode == 'ar'
                  ? 'الريلات'
                  : 'Reels',
              icon: FontAwesomeIcons.circlePlay,
              isSelected: _selectedViewTab == 'reels',
              onTap: () =>
                  _updateExploreState(() => _selectedViewTab = 'reels'),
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
                  _updateExploreState(() => _selectedViewTab = 'businesses'),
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
    final c = AppColors.of(context);
    return GestureDetector(
      onTap: () {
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

  Widget _buildExploreCategoryBar(RoadikThemeColors c) {
    return SizedBox(
      height: 32.h,
      child: Row(
        children: [
          // Pinned "الكل" Chip
          GestureDetector(
            onTap: () {
              _updateExploreState(() {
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
                    ? (c.isDark ? AppColors.roadikYellow : AppColors.roadikRed)
                    : c.surface,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: _selectedMainCategory == null
                      ? (c.isDark
                            ? AppColors.roadikYellow
                            : AppColors.roadikRed)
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
                        ? (c.isDark ? Colors.black : Colors.white)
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
                final label = _categoryDisplayLabel(cat);

                return GestureDetector(
                  onTap: () {
                    _updateExploreState(() {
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
                      color: isSelected
                          ? (c.isDark
                                ? AppColors.roadikYellow
                                : AppColors.roadikRed)
                          : c.surface,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: isSelected
                            ? (c.isDark
                                  ? AppColors.roadikYellow
                                  : AppColors.roadikRed)
                            : c.border,
                        width: 1.0,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        label,
                        style: TextStyle(
                          color: isSelected
                              ? (c.isDark ? Colors.black : Colors.white)
                              : c.textSecondary,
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
    );
  }

  List<Widget> _buildExploreSubcategoryWidgets(RoadikThemeColors c) {
    return [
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
                  _updateExploreState(() {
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
                        ? (c.isDark
                              ? AppColors.roadikYellow.withValues(alpha: 0.18)
                              : AppColors.roadikRed.withValues(alpha: 0.12))
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: isSelected
                          ? (c.isDark
                                ? AppColors.roadikYellow
                                : AppColors.roadikRed)
                          : c.border.withValues(alpha: 0.6),
                      width: 1.0,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      _subCategoryName(item),
                      style: TextStyle(
                        color: isSelected
                            ? (c.isDark
                                  ? AppColors.roadikYellow
                                  : AppColors.roadikRed)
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
    ];
  }

  // =========================================================================
  // Slivers & Content
  // =========================================================================

  List<Widget> _buildExploreTopSlivers(
    RoadikThemeColors c,
    List<ReelVideoItem> reels,
    List<BusinessSummary> businesses,
  ) {
    return [
      // 1. Top Controls
      SliverToBoxAdapter(child: _buildSearchAndFilterBlock()),

      if (_vehicleMake != null)
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
            child: Builder(
              builder: (context) {
                final bannerColor = c.isDark
                    ? AppColors.roadikYellow
                    : AppColors.roadikRed;
                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 7.h,
                  ),
                  decoration: BoxDecoration(
                    color: bannerColor.withValues(
                      alpha: c.isDark ? 0.12 : 0.08,
                    ),
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: bannerColor.withValues(
                        alpha: c.isDark ? 0.4 : 0.25,
                      ),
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
                        onTap: () => _updateExploreState(_clearVehicleFilters),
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
                color: c.isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                backgroundColor: Colors.transparent,
                minHeight: 2.h,
              ),
            ),
          ),
        ),
    ];
  }

  List<Widget> _buildExploreAllTabSlivers(
    RoadikThemeColors c,
    List<ReelVideoItem> reels,
    List<BusinessSummary> businesses,
  ) {
    return [
      if (_selectedViewTab == 'all') ...[
        // 1. Businesses Section Header (On Top)
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 6.h),
            child: Row(
              children: [
                Container(
                  width: 3.w,
                  height: 13.h,
                  decoration: BoxDecoration(
                    color: c.isDark
                        ? AppColors.roadikYellow
                        : AppColors.roadikRed,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    _t(AppStringsCatalog09.trustedBusinessesAndMerchants),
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
                InkWell(
                  enableFeedback: false,
                  onTap: () => _updateExploreState(
                    () => _selectedViewTab = 'businesses',
                  ),
                  borderRadius: BorderRadius.circular(4.r),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 2.w,
                      vertical: 2.h,
                    ),
                    child: Text(
                      Localizations.localeOf(context).languageCode == 'ar'
                          ? '${businesses.length} نشاط'
                          : '${businesses.length} businesses',
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        color: c.textSecondary,
                        decoration: TextDecoration.underline,
                        decorationColor: c.textSecondary,
                      ),
                    ),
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
                (context, index) =>
                    _buildVerifiedBusinessCard(businesses[index]),
                childCount: businesses.length > 6 ? 6 : businesses.length,
              ),
            ),
          ),

        const SliverToBoxAdapter(child: SizedBox(height: 16)),

        // 2. Reels Section Header
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 6.h),
            child: Row(
              children: [
                Container(
                  width: 3.w,
                  height: 13.h,
                  decoration: BoxDecoration(
                    color: c.isDark
                        ? AppColors.roadikYellow
                        : AppColors.roadikRed,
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
                InkWell(
                  enableFeedback: false,
                  onTap: () =>
                      _updateExploreState(() => _selectedViewTab = 'reels'),
                  borderRadius: BorderRadius.circular(4.r),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 2.w,
                      vertical: 2.h,
                    ),
                    child: Text(
                      Localizations.localeOf(context).languageCode == 'ar'
                          ? '${reels.length} ريل'
                          : '${reels.length} reels',
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        color: c.textSecondary,
                        decoration: TextDecoration.underline,
                        decorationColor: c.textSecondary,
                      ),
                    ),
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
                _t(AppStringsCatalog09.noMatchingReelsTryOther),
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
                (context, index) =>
                    _buildInstagramReelGridTile(reels[index], index),
                childCount: reels.length > 6 ? 6 : reels.length,
              ),
            ),
          ),
      ],
    ];
  }

  List<Widget> _buildExploreReelTabSlivers(
    RoadikThemeColors c,
    List<ReelVideoItem> reels,
  ) {
    return [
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
                    _t(AppStringsCatalog09.noMatchingReelsTryOther),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: c.textSecondary),
                  ),
                  if (_vehicleMake != null) ...[
                    SizedBox(height: 10.h),
                    TextButton.icon(
                      onPressed: () =>
                          _updateExploreState(_clearVehicleFilters),
                      icon: const Icon(Icons.filter_alt_off_rounded),
                      label: Text(_t(AppStringsCatalog03.clearVehicleFilters)),
                      style: TextButton.styleFrom(
                        foregroundColor: c.isDark
                            ? AppColors.roadikYellow
                            : AppColors.roadikRed,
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
    ];
  }

  List<Widget> _buildExploreBusinessTabSlivers(
    RoadikThemeColors c,
    List<BusinessSummary> businesses,
  ) {
    return [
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
                    color: c.isDark
                        ? AppColors.roadikYellow
                        : AppColors.roadikRed,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    _t(AppStringsCatalog09.trustedBusinessesAndMerchants),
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
                  '${businesses.length} ${_t(AppStringsCatalog09.activitiesCount)}',
                  style: TextStyle(fontSize: 10.5.sp, color: c.textSecondary),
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
    ];
  }

  Widget _buildInstagramReelGridTile(ReelVideoItem item, int index) {
    return ExploreStyleReelGridCard(
      posterUrl: item.thumbnailUrl,
      slug: item.id,
      videoUrl: item.videoUrl,
      businessLogoUrl: item.sellerAvatarUrl,
      title: item.title,
      metricIcon: Icons.favorite,
      metricLabel: '${item.likesCount}',
      intent: item.intent,
      categoryText: item.authorCategory,
      onTap: () => _openReelAt(index),
    );
  }

  Widget _buildReelsGridShimmer(RoadikThemeColors c, {int count = 6}) {
    final baseColor = c.isDark
        ? const Color(0xFF161922)
        : const Color(0xFFE5E7EB);
    final highlightColor = c.isDark
        ? const Color(0xFF262C3A)
        : const Color(0xFFF3F4F6);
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
                  color: c.isDark
                      ? const Color(0xFF242A38)
                      : Colors.grey.withValues(alpha: 0.15),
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
    final baseColor = c.isDark
        ? const Color(0xFF14171E)
        : const Color(0xFFF3F4F6);
    final highlightColor = c.isDark ? const Color(0xFF262C3A) : Colors.white;
    final placeholderColor = c.isDark
        ? const Color(0xFF222838)
        : const Color(0xFFE5E7EB);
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
                  color: c.isDark
                      ? const Color(0xFF262C3A)
                      : Colors.grey.withValues(alpha: 0.2),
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

  Widget _buildVerifiedBusinessCard(BusinessSummary item) {
    final hasLogo = item.logoUrl != null && item.logoUrl!.isNotEmpty;
    return InkWell(
      enableFeedback: false,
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
                  if (item.reviewsAverage != null &&
                      item.reviewsAverage! > 0) ...[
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
                        errorBuilder: (_, __, ___) =>
                            _buildFallbackLogo(item.name),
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

  // =========================================================================
  // Main Page View
  // =========================================================================

  Widget _buildExplorePage() {
    final businesses = _displayedBusinesses;
    final reels = _displayedReels;
    final colors = AppColors.of(context);

    return Scaffold(
      key: _scaffoldKey,
      drawer: const RoadikDrawer(),
      backgroundColor: colors.bg,
      body: SafeArea(
        child: RefreshIndicator(
          color: Colors.black,
          backgroundColor: Theme.of(context).colorScheme.primary,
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
              ..._buildExploreTopSlivers(colors, reels, businesses),
              ..._buildExploreAllTabSlivers(colors, reels, businesses),
              ..._buildExploreReelTabSlivers(colors, reels),
              ..._buildExploreBusinessTabSlivers(colors, businesses),
              SliverToBoxAdapter(child: SizedBox(height: 24.h)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _buildExplorePage();
}
