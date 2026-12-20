class MapLocationCity {
  const MapLocationCity({required this.slug, required this.name});
  final String slug;
  final String name;
}

class MapLocationRegion {
  const MapLocationRegion({required this.name, required this.cities});
  final String name;
  final List<MapLocationCity> cities;
}

class MapLocationCatalog {
  const MapLocationCatalog(this.regions);
  final List<MapLocationRegion> regions;

  List<MapLocationCity> citiesFor(String? region) {
    for (final item in regions) {
      if (item.name == region) return item.cities;
    }
    return const [];
  }

  String? citySlug(String? region, String? selected) {
    if (selected == null) return null;
    for (final city in citiesFor(region)) {
      if (city.slug == selected || city.name == selected) return city.slug;
    }
    return null;
  }

  bool matchesRegion(String region, Map<String, dynamic> place) {
    final city = (place['city'] ?? '').toString().toLowerCase();
    final address = (place['address'] ?? '').toString().toLowerCase();
    return city.contains(region) ||
        address.contains(region) ||
        citiesFor(region).any(
          (item) => item.name == city || item.slug == city.replaceAll(' ', '-'),
        );
  }
}
