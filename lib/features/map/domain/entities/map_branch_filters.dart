/// Filters supported by the mobile map endpoint. Coordinates are a pair.
class MapBranchFilters {
  const MapBranchFilters({
    this.category,
    this.city,
    this.search = '',
    this.latitude,
    this.longitude,
    this.onlyNear = false,
    this.radiusKm = 10,
  });

  final String? category;
  final String? city;
  final String search;
  final double? latitude;
  final double? longitude;
  final bool onlyNear;
  final double radiusKm;

  bool get hasLocation => latitude != null && longitude != null;

  MapBranchFilters withSearch(String value) => MapBranchFilters(
    category: category,
    city: city,
    search: value,
    latitude: latitude,
    longitude: longitude,
    onlyNear: onlyNear,
    radiusKm: radiusKm,
  );

  Map<String, dynamic> toQueryParameters() {
    if ((latitude == null) != (longitude == null) ||
        (latitude != null && (!latitude!.isFinite || latitude!.abs() > 90)) ||
        (longitude != null &&
            (!longitude!.isFinite || longitude!.abs() > 180))) {
      throw ArgumentError(
        'Map coordinates must be a valid latitude/longitude pair',
      );
    }
    if (onlyNear && !hasLocation) {
      throw ArgumentError('Nearby map filtering requires a location');
    }
    return {
      if (category?.trim().isNotEmpty == true) 'category': category!.trim(),
      if (city?.trim().isNotEmpty == true) 'city': city!.trim(),
      if (search.trim().isNotEmpty) 'search': search.trim(),
      if (hasLocation) 'lat': latitude,
      if (hasLocation) 'lng': longitude,
      if (onlyNear) 'nearby_only': 1,
      if (onlyNear) 'radius_km': radiusKm.clamp(1, 50),
    };
  }
}
