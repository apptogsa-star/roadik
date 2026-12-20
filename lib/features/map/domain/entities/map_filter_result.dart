import 'map_branch.dart';

class MapFilterResult {
  const MapFilterResult({
    this.searchQuery = '',
    this.governorate,
    this.area,
    required this.selectedCategory,
    this.popularType,
    this.categoryLabel,
    this.onlyNear = false,
    this.nearbyRadiusKm = 10,
    this.focusBranch,
  });
  final String searchQuery;
  final String? governorate;

  /// Canonical city slug; null means all areas in the selected governorate.
  final String? area;
  final String selectedCategory;
  final String? popularType;
  final String? categoryLabel;
  final bool onlyNear;
  final double nearbyRadiusKm;
  final MapBranch? focusBranch;
}
