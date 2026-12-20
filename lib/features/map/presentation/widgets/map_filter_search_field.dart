import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/map_filter_strings.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import '../../domain/entities/map_branch.dart';
import '../../domain/entities/map_branch_filters.dart';
import '../../domain/repositories/map_branches_repository.dart';
import '../../domain/entities/map_location_catalog.dart';
import '../controllers/map_search_controller.dart';
import 'map_search_results.dart';

class MapFilterSearchField extends StatefulWidget {
  const MapFilterSearchField({
    super.key,
    required this.controller,
    required this.filters,
    required this.onSubmitted,
    required this.onSelected,
    this.repository,
    this.region,
    this.catalog = const MapLocationCatalog([]),
  });
  final TextEditingController controller;
  final MapBranchFilters filters;
  final MapBranchesRepository? repository;
  final VoidCallback onSubmitted;
  final ValueChanged<MapBranch> onSelected;
  final String? region;
  final MapLocationCatalog catalog;

  @override
  State<MapFilterSearchField> createState() => _MapFilterSearchFieldState();
}

class _MapFilterSearchFieldState extends State<MapFilterSearchField> {
  MapSearchController? _search;
  final _focus = FocusNode();
  String? _locale;

  @override
  void initState() {
    super.initState();
    _search = widget.repository == null
        ? null
        : MapSearchController(widget.repository!);
    _focus.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context).languageCode;
    if (_locale != null && _locale != locale) _runSearch();
    _locale = locale;
  }

  @override
  void didUpdateWidget(covariant MapFilterSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) {
      _search?.dispose();
      _search = widget.repository == null
          ? null
          : MapSearchController(widget.repository!);
    }
    if (_focus.hasFocus &&
        !mapEquals(
          oldWidget.filters.toQueryParameters(),
          widget.filters.toQueryParameters(),
        )) {
      _runSearch();
    }
  }

  void _runSearch({bool immediate = false}) => _search?.search(
    locale: Localizations.localeOf(context).languageCode,
    filters: widget.filters.withSearch(widget.controller.text),
    immediate: immediate,
  );

  @override
  void dispose() {
    _focus.removeListener(_changed);
    _focus.dispose();
    _search?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('map-filter-search'),
          controller: widget.controller,
          focusNode: _focus,
          textInputAction: TextInputAction.search,
          onChanged: (_) => setState(() {
            _runSearch();
          }),
          onSubmitted: (_) => widget.onSubmitted(),
          style: TextStyle(fontSize: 13.sp, color: c.textPrimary),
          decoration: InputDecoration(
            hintText: AppStringsCatalog03.searchMapPlaces.tr(context),
            hintStyle: TextStyle(fontSize: 12.sp, color: c.textSecondary),
            prefixIcon: Icon(Icons.search_rounded, color: c.textSecondary),
            suffixIcon: widget.controller.text.isEmpty
                ? null
                : IconButton(
                    tooltip: MapFilterStrings.clearSearch.tr(context),
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => setState(() {
                      widget.controller.clear();
                      _runSearch();
                    }),
                  ),
            filled: true,
            fillColor: c.inputBg,
            contentPadding: EdgeInsets.symmetric(
              vertical: 10.h,
              horizontal: 12.w,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: BorderSide(color: c.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: BorderSide(
                color: c.isDark ? AppColors.roadikYellow : AppColors.roadikRed,
              ),
            ),
          ),
        ),
        if (_search != null)
          ListenableBuilder(
            listenable: _search!,
            builder: (context, _) {
              final search = _search!;
              if (!_focus.hasFocus || search.status == MapSearchStatus.idle) {
                return const SizedBox.shrink();
              }
              return MapSearchResults(
                items: widget.region == null || widget.filters.city != null
                    ? search.results
                    : search.results
                          .where(
                            (branch) => widget.catalog.matchesRegion(
                              widget.region!,
                              branch.toPlace(),
                            ),
                          )
                          .toList(),
                loading: search.status == MapSearchStatus.loading,
                failed: search.status == MapSearchStatus.failed,
                onRetry: () => _runSearch(immediate: true),
                onSelected: widget.onSelected,
              );
            },
          ),
      ],
    );
  }
}
