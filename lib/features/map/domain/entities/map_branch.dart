class MapBranch {
  const MapBranch({
    required this.id,
    required this.name,
    required this.businessName,
    required this.businessSlug,
    required this.category,
    required this.city,
    required this.latitude,
    required this.longitude,
    this.address,
    this.phone,
    this.logoUrl,
    this.distanceKm,
    this.legendGroup,
  });

  final String id;
  final String name;
  final String businessName;
  final String businessSlug;
  final String category;
  final String city;
  final double latitude;
  final double longitude;
  final String? address;
  final String? phone;
  final String? logoUrl;
  final double? distanceKm;
  final String? legendGroup;

  factory MapBranch.fromFeature(Map<String, dynamic> feature) {
    final geometry = feature['geometry'];
    final properties = feature['properties'];
    final coordinates = geometry is Map ? geometry['coordinates'] : null;
    if (geometry is! Map ||
        geometry['type'] != 'Point' ||
        coordinates is! List ||
        coordinates.length < 2 ||
        properties is! Map) {
      throw const FormatException('Invalid map feature');
    }
    final lng = _decimal(coordinates[0]);
    final lat = _decimal(coordinates[1]);
    if (lat == null || lng == null || lat.abs() > 90 || lng.abs() > 180) {
      throw const FormatException('Invalid map coordinates');
    }
    return MapBranch(
      id: properties['branch_id']?.toString() ?? '',
      name: properties['branch_name']?.toString() ?? '',
      businessName: properties['business_name']?.toString() ?? '',
      businessSlug: properties['business_slug']?.toString() ?? '',
      category: properties['category']?.toString() ?? '',
      city: properties['city']?.toString() ?? '',
      latitude: lat,
      longitude: lng,
      address: _str(properties['address']),
      phone: _str(properties['phone']),
      logoUrl: _str(properties['logo_url']),
      distanceKm: _decimal(properties['distance_km']),
      legendGroup: _str(properties['legend_group']),
    );
  }

  Map<String, dynamic> toPlace() => {
    'id': id,
    'name': businessName,
    'branch': name,
    'slug': businessSlug,
    'category': category,
    'city': city,
    'address': address ?? '',
    'phone': phone,
    'latitude': latitude,
    'longitude': longitude,
    'imageUrl': logoUrl ?? '',
    'distance_km': distanceKm,
    'legend_group': legendGroup,
    'isLive': true,
  };
}

double? _decimal(dynamic value) =>
    value is num ? value.toDouble() : double.tryParse(value?.toString() ?? '');

String? _str(dynamic value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}
