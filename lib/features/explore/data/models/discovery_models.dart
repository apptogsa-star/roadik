class DiscoveryPage<T> {
  const DiscoveryPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  final List<T> items;
  final int currentPage;
  final int lastPage;
  final int total;

  bool get hasMore => currentPage < lastPage;
}

class BusinessSummary {
  const BusinessSummary({
    required this.slug,
    required this.name,
    required this.businessType,
    required this.city,
    required this.verified,
    required this.reviewsAverage,
    required this.reviewsCount,
    this.id,
    this.tagline,
    this.followersCount = 0,
    this.campaignBadge,
    this.logoUrl,
  });

  final Object? id;
  final String slug;
  final String name;
  final String? tagline;
  final String businessType;
  final String city;
  final bool verified;
  final double? reviewsAverage;
  final int reviewsCount;
  final int followersCount;
  final Object? campaignBadge;
  final String? logoUrl;

  factory BusinessSummary.fromJson(Map<String, dynamic> json) =>
      BusinessSummary(
        id: json['id'],
        slug: json['slug']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        tagline: json['tagline']?.toString(),
        businessType: json['business_type']?.toString() ?? '',
        city: json['city']?.toString() ?? '',
        verified: json['verified'] == true,
        reviewsAverage: double.tryParse(json['reviews_avg']?.toString() ?? ''),
        reviewsCount: _int(json['reviews_count']),
        followersCount: _int(json['followers_count']),
        campaignBadge: json['campaign_badge'],
        logoUrl: json['logo_url']?.toString(),
      );
}

class DiscoveryCategory {
  const DiscoveryCategory({
    this.id,
    required this.slug,
    required this.name,
    required this.children,
    this.description,
    this.imageUrl,
    this.isServiceListing = false,
    this.requiresVehicleFields = false,
    this.requiresVehiclePicker = false,
    this.requiresPrice = false,
    this.listingKind,
    this.depth = 0,
  });

  final Object? id;
  final String slug;
  final String name;
  final List<DiscoveryCategory> children;
  final String? description;
  final String? imageUrl;
  final bool isServiceListing;
  final bool requiresVehicleFields;
  final bool requiresVehiclePicker;
  final bool requiresPrice;
  final String? listingKind;
  final int depth;

  factory DiscoveryCategory.fromJson(Map<String, dynamic> json) {
    final rawChildren = json['children'];
    return DiscoveryCategory(
      id: json['id'],
      slug: json['slug']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      imageUrl: json['image_url']?.toString(),
      isServiceListing: json['is_service_listing'] == true,
      requiresVehicleFields: json['requires_vehicle_fields'] == true,
      requiresVehiclePicker: json['requires_vehicle_picker'] == true,
      requiresPrice: json['requires_price'] == true,
      listingKind: json['listing_kind']?.toString().trim(),
      depth: _int(json['depth']),
      children: rawChildren is List
          ? rawChildren
                .whereType<Map>()
                .map(
                  (child) => DiscoveryCategory.fromJson(
                    Map<String, dynamic>.from(child),
                  ),
                )
                .toList()
          : const [],
    );
  }
}

class VehicleMakeItem {
  const VehicleMakeItem({
    required this.id,
    required this.slug,
    required this.name,
    this.imageUrl,
  });

  final int id;
  final String slug;
  final String name;
  final String? imageUrl;

  factory VehicleMakeItem.fromJson(Map<String, dynamic> json) {
    final rawImg =
        (json['image_url'] ?? json['logo_url'] ?? json['logo'] ?? json['image'])
            ?.toString()
            .trim();
    return VehicleMakeItem(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse('${json['id']}') ?? 0,
      slug: json['slug']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      imageUrl: rawImg != null && rawImg.isNotEmpty ? rawImg : null,
    );
  }
}

class VehicleModelItem {
  const VehicleModelItem({
    required this.id,
    required this.slug,
    required this.name,
    this.bodyType,
  });

  final int id;
  final String slug;
  final String name;
  final String? bodyType;

  factory VehicleModelItem.fromJson(Map<String, dynamic> json) =>
      VehicleModelItem(
        id: json['id'] is int
            ? json['id'] as int
            : int.tryParse('${json['id']}') ?? 0,
        slug: json['slug']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        bodyType: json['body_type']?.toString(),
      );
}

class VehicleYearItem {
  const VehicleYearItem({required this.value, required this.label});

  final int value;
  final String label;

  factory VehicleYearItem.fromJson(Map<String, dynamic> json) =>
      VehicleYearItem(
        value: json['value'] is int
            ? json['value'] as int
            : int.tryParse('${json['value']}') ?? 0,
        label: json['label']?.toString() ?? '${json['value']}',
      );
}

class VehicleLookupItem {
  const VehicleLookupItem({
    required this.slug,
    required this.name,
    this.id,
  });

  final String slug;
  final String name;
  final int? id;

  factory VehicleLookupItem.fromJson(Map<String, dynamic> json) {
    final idVal = json['id'] is int
        ? json['id'] as int
        : int.tryParse(json['id']?.toString() ?? '');
    final nameVal =
        json['name']?.toString() ?? json['label']?.toString() ?? '';
    final yr = json['year_range']?.toString();
    final displayName =
        (yr != null && yr.isNotEmpty) ? '$nameVal ($yr)' : nameVal;
    return VehicleLookupItem(
      id: idVal,
      slug: json['slug']?.toString() ?? json['id']?.toString() ?? '',
      name: displayName,
    );
  }
}

int _int(dynamic value) =>
    value is int ? value : int.tryParse(value?.toString() ?? '') ?? 0;
