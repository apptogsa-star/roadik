import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/injection_container.dart' show sl;
import '../../../categories/domain/entities/category.dart';
import '../../../categories/domain/repositories/category_repository.dart';
import '../../data/map_filter_locations_asset.dart';
import '../../domain/entities/map_filter_result.dart';
import '../../domain/entities/map_location_catalog.dart';
import '../../domain/entities/map_branch.dart';
import '../../domain/entities/map_branch_filters.dart';
import '../../domain/repositories/map_branches_repository.dart';
import '../../domain/map_category_filter.dart';
import 'map_filter_location_fields.dart';
import 'map_filter_category_choices.dart';
import 'map_nearby_filter.dart';
import 'map_category_label.dart';
import 'map_filter_header.dart';
import 'map_filter_apply_button.dart';
import 'map_filter_search_field.dart';
export '../../domain/entities/map_filter_result.dart';

class MapFilterSheet extends StatefulWidget {
  final String initialCategory;
  final String initialSearchQuery;
  final String? initialGovernorate;
  final String? initialArea;
  final String? initialPopularType;
  final bool initialOnlyNear;
  final double initialNearbyRadiusKm;
  final bool hasUserLocation;
  final Future<bool> Function()? requestUserLocation;
  final CategoryRepository? categoryRepository;
  final MapBranchesRepository? mapRepository;
  final MapBranchFilters searchContext;
  final MapBranchFilters Function()? searchContextProvider;
  final bool allowLiveSearch;
  final Function(MapFilterResult) onApply;

  const MapFilterSheet({
    super.key,
    this.initialCategory = 'الكل',
    this.initialSearchQuery = '',
    this.initialGovernorate,
    this.initialArea,
    this.initialPopularType,
    this.initialOnlyNear = false,
    this.initialNearbyRadiusKm = 10,
    this.hasUserLocation = false,
    this.requestUserLocation,
    this.categoryRepository,
    this.mapRepository,
    this.searchContext = const MapBranchFilters(),
    this.searchContextProvider,
    this.allowLiveSearch = true,
    required this.onApply,
  });

  static Future<void> show({
    required BuildContext context,
    String initialCategory = 'الكل',
    String initialSearchQuery = '',
    String? initialGovernorate,
    String? initialArea,
    String? initialPopularType,
    bool initialOnlyNear = false,
    double initialNearbyRadiusKm = 10,
    bool hasUserLocation = false,
    Future<bool> Function()? requestUserLocation,
    CategoryRepository? categoryRepository,
    MapBranchesRepository? mapRepository,
    MapBranchFilters searchContext = const MapBranchFilters(),
    MapBranchFilters Function()? searchContextProvider,
    bool allowLiveSearch = true,
    required Function(MapFilterResult) onApply,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: MapFilterSheet(
          initialCategory: initialCategory,
          initialSearchQuery: initialSearchQuery,
          initialGovernorate: initialGovernorate,
          initialArea: initialArea,
          initialPopularType: initialPopularType,
          initialOnlyNear: initialOnlyNear,
          initialNearbyRadiusKm: initialNearbyRadiusKm,
          hasUserLocation: hasUserLocation,
          requestUserLocation: requestUserLocation,
          categoryRepository: categoryRepository,
          mapRepository: mapRepository,
          searchContext: searchContext,
          searchContextProvider: searchContextProvider,
          allowLiveSearch: allowLiveSearch,
          onApply: onApply,
        ),
      ),
    );
  }

  @override
  State<MapFilterSheet> createState() => _MapFilterSheetState();
}

class _MapFilterSheetState extends State<MapFilterSheet> {
  late String _selectedCategory;
  String? _selectedGovernorate;
  String? _selectedArea;
  String? _selectedPopular;
  bool _onlyNear = false;
  double _nearbyRadiusKm = 10;
  late final TextEditingController _searchController;
  bool _locating = false;
  MapLocationCatalog _locations = const MapLocationCatalog([]);
  List<Category> _categories = const [];
  late final MapBranchesRepository? _mapRepository =
      widget.mapRepository ??
      (sl.isRegistered<MapBranchesRepository>()
          ? sl<MapBranchesRepository>()
          : null);

  MapBranchFilters get _searchFilters {
    final location =
        widget.searchContextProvider?.call() ?? widget.searchContext;
    return MapBranchFilters(
      category: _selectedCategory,
      city:
          _locations.citySlug(_selectedGovernorate, _selectedArea) ??
          _selectedArea,
      latitude: location.latitude,
      longitude: location.longitude,
      onlyNear: _onlyNear && location.hasLocation,
      radiusKm: _nearbyRadiusKm,
    );
  }

  void _apply({MapBranch? focusBranch}) {
    if (_locating) return;
    widget.onApply(
      MapFilterResult(
        governorate: _selectedGovernorate,
        area: _selectedArea,
        selectedCategory: _selectedCategory.isEmpty
            ? 'الكل'
            : _selectedCategory,
        popularType: _selectedPopular,
        categoryLabel: mapCategoryLabel(
          context,
          _selectedCategory,
          categories: _categories,
        ),
        onlyNear: _onlyNear,
        nearbyRadiusKm: _nearbyRadiusKm,
        searchQuery: _searchController.text.trim(),
        focusBranch: focusBranch,
      ),
    );
    Navigator.pop(context);
  }

  Future<void> _loadOptions() async {
    await Future.wait([_loadLocations(), _loadCategories()]);
  }

  Future<void> _loadLocations() async {
    try {
      final locations = await MapFilterLocationsAsset.load();
      if (!mounted) return;
      setState(() {
        _locations = locations;
        _selectedArea = locations.citySlug(_selectedGovernorate, _selectedArea);
      });
    } catch (_) {}
  }

  Future<void> _loadCategories() async {
    final repository =
        widget.categoryRepository ??
        (sl.isRegistered<CategoryRepository>()
            ? sl<CategoryRepository>()
            : null);
    if (repository == null) return;
    try {
      final result = await repository.getCategories();
      if (!mounted) return;
      result.fold((_) {}, (items) => setState(() => _categories = items));
    } catch (_) {} // Keep the supported local root categories.
  }

  @override
  void initState() {
    super.initState();
    _selectedCategory = MapCategoryFilter.slug(widget.initialCategory) ?? '';
    _selectedGovernorate = widget.initialGovernorate;
    _selectedArea = widget.initialArea;
    _selectedPopular = widget.initialPopularType;
    _onlyNear = widget.initialOnlyNear && widget.hasUserLocation;
    _nearbyRadiusKm = widget.initialNearbyRadiusKm.clamp(1, 50).toDouble();
    _searchController = TextEditingController(text: widget.initialSearchQuery);
    _loadOptions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _updateFilters(VoidCallback update) => setState(update);

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.90,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        border: Border.all(color: c.border, width: 1.0),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MapFilterHeader(),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
              children: [
                MapFilterSearchField(
                  controller: _searchController,
                  repository: widget.allowLiveSearch ? _mapRepository : null,
                  filters: _searchFilters,
                  onSubmitted: _apply,
                  region: _selectedGovernorate,
                  catalog: _locations,
                  onSelected: (branch) => _apply(focusBranch: branch),
                ),
                SizedBox(height: 10.h),
                MapFilterLocationFields(
                  catalog: _locations,
                  governorate: _selectedGovernorate,
                  area: _selectedArea,
                  onGovernorateChanged: (value) => _updateFilters(() {
                    _selectedGovernorate = value;
                    _selectedArea = null;
                  }),
                  onAreaChanged: (value) =>
                      _updateFilters(() => _selectedArea = value),
                ),
                MapFilterCategoryChoices(
                  categories: _categories,
                  selectedCategory: _selectedCategory,
                  popularType: _selectedPopular,
                  onChanged: (category, popular) => _updateFilters(() {
                    _selectedCategory = category;
                    _selectedPopular = popular;
                  }),
                ),
                MapNearbyFilter(
                  enabled: _onlyNear,
                  radiusKm: _nearbyRadiusKm,
                  hasLocation: widget.hasUserLocation,
                  requestLocation: widget.requestUserLocation,
                  onChanged: (value) => _updateFilters(() => _onlyNear = value),
                  onRadiusChanged: (value) =>
                      _updateFilters(() => _nearbyRadiusKm = value),
                  onLoadingChanged: (value) {
                    if (mounted) _updateFilters(() => _locating = value);
                  },
                ),
              ],
            ),
          ),
          MapFilterApplyButton(onPressed: _locating ? null : _apply),
        ],
      ),
    );
  }
}
