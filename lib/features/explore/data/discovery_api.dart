import 'package:dio/dio.dart';
import 'package:roadik/core/constants/end_points.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';

class DiscoveryApi {
  const DiscoveryApi({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<DiscoveryPage<FeedReel>> getReels(
    FeedQuery filters, {
    int page = 1,
    int perPage = 20,
  }) async {
    final response = await _apiClient.get(
      AppEndPoints.reelsEndPoint,
      queryParameters: filters.toDiscoveryParameters(
        page: page,
        perPage: perPage,
      ),
      options: Options(headers: filters.locationHeaders),
    );
    return _page(response, FeedReel.fromJson);
  }

  Future<DiscoveryPage<BusinessSummary>> getBusinesses(
    FeedQuery filters, {
    int page = 1,
    int perPage = 12,
  }) async {
    final response = await _apiClient.get(
      AppEndPoints.businessesEndPoint,
      queryParameters: filters.toDiscoveryParameters(
        page: page,
        perPage: perPage,
      ),
      options: Options(headers: filters.locationHeaders),
    );
    return _page(response, BusinessSummary.fromJson);
  }

  Future<List<DiscoveryCategory>> getCategories({
    required String locale,
  }) async {
    final response = await _apiClient.get(
      AppEndPoints.categoriesEndPoint,
      queryParameters: {'locale': locale},
    );
    final body = _body(response);
    final data = body['data'];
    final items = data is List
        ? data
        : data is Map
        ? data['categories']
        : null;
    return items is List
        ? items
              .whereType<Map>()
              .map(
                (item) =>
                    DiscoveryCategory.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList()
        : const [];
  }

  Future<List<VehicleMakeItem>> getVehicleMakes({String? locale}) async {
    final response = await _apiClient.get(
      AppEndPoints.vehicleMakesEndPoint,
      queryParameters: {
        if (locale != null) 'locale': locale,
      },
    );
    final body = _body(response);
    final data = body['data'];
    final items = data is Map ? data['items'] : (data is List ? data : null);
    return items is List
        ? items
            .whereType<Map>()
            .map((item) => VehicleMakeItem.fromJson(Map<String, dynamic>.from(item)))
            .toList()
        : const [];
  }

  Future<List<VehicleModelItem>> getVehicleModels({
    required String make,
    String? locale,
  }) async {
    final response = await _apiClient.get(
      AppEndPoints.vehicleModelsEndPoint,
      queryParameters: {
        'make': make,
        if (locale != null) 'locale': locale,
      },
    );
    final body = _body(response);
    final data = body['data'];
    final items = data is Map ? data['items'] : (data is List ? data : null);
    return items is List
        ? items
            .whereType<Map>()
            .map((item) => VehicleModelItem.fromJson(Map<String, dynamic>.from(item)))
            .toList()
        : const [];
  }

  Future<List<VehicleYearItem>> getVehicleYears({
    required String make,
    required String model,
  }) async {
    final response = await _apiClient.get(
      AppEndPoints.vehicleYearsEndPoint,
      queryParameters: {
        'make': make,
        'model': model,
      },
    );
    final body = _body(response);
    final data = body['data'];
    final items = data is Map ? data['items'] : (data is List ? data : null);
    return items is List
        ? items
            .whereType<Map>()
            .map((item) => VehicleYearItem.fromJson(Map<String, dynamic>.from(item)))
            .toList()
        : const [];
  }

  Future<List<VehicleLookupItem>> getVehicleGenerations({
    required String make,
    required String model,
    required int year,
  }) async {
    final response = await _apiClient.get(
      AppEndPoints.vehicleGenerationsEndPoint,
      queryParameters: {
        'make': make,
        'model': model,
        'year': year,
      },
    );
    final body = _body(response);
    final data = body['data'];
    final items = data is Map ? data['items'] : (data is List ? data : null);
    return items is List
        ? items
            .whereType<Map>()
            .map((item) => VehicleLookupItem.fromJson(Map<String, dynamic>.from(item)))
            .toList()
        : const [];
  }

  Future<List<VehicleLookupItem>> getVehicleTrims({
    required String make,
    required String model,
    required int year,
  }) async {
    final response = await _apiClient.get(
      AppEndPoints.vehicleTrimsEndPoint,
      queryParameters: {
        'make': make,
        'model': model,
        'year': year,
      },
    );
    final body = _body(response);
    final data = body['data'];
    final items = data is Map ? data['items'] : (data is List ? data : null);
    return items is List
        ? items
            .whereType<Map>()
            .map((item) => VehicleLookupItem.fromJson(Map<String, dynamic>.from(item)))
            .toList()
        : const [];
  }

  static DiscoveryPage<T> _page<T>(
    Response response,
    T Function(Map<String, dynamic>) parser,
  ) {
    final body = _body(response);
    final data = body['data'];
    final meta = body['meta'] is Map
        ? Map<String, dynamic>.from(body['meta'] as Map)
        : <String, dynamic>{};
    return DiscoveryPage(
      items: data is List
          ? data
                .whereType<Map>()
                .map((item) => parser(Map<String, dynamic>.from(item)))
                .toList()
          : const [],
      currentPage: _int(meta['current_page']) ?? 1,
      lastPage: _int(meta['last_page']) ?? 1,
      total: _int(meta['total']) ?? (data is List ? data.length : 0),
    );
  }

  static Map<String, dynamic> _body(Response response) {
    final raw = response.data;
    final body = raw is Map
        ? Map<String, dynamic>.from(raw)
        : <String, dynamic>{};
    if (body['status'] != true) {
      throw ApiException(
        statusCode: response.statusCode,
        message: body['message']?.toString() ?? 'Discovery request failed',
        errors: body['errors'],
      );
    }
    return body;
  }

  static int? _int(dynamic value) =>
      value is int ? value : int.tryParse(value?.toString() ?? '');
}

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
        reviewsCount: DiscoveryApi._int(json['reviews_count']) ?? 0,
        followersCount: DiscoveryApi._int(json['followers_count']) ?? 0,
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
    this.requiresPrice = false,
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
  final bool requiresPrice;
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
      requiresPrice: json['requires_price'] == true,
      depth: DiscoveryApi._int(json['depth']) ?? 0,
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
  });

  final int id;
  final String slug;
  final String name;

  factory VehicleMakeItem.fromJson(Map<String, dynamic> json) => VehicleMakeItem(
        id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
        slug: json['slug']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
      );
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

  factory VehicleModelItem.fromJson(Map<String, dynamic> json) => VehicleModelItem(
        id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
        slug: json['slug']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        bodyType: json['body_type']?.toString(),
      );
}

class VehicleYearItem {
  const VehicleYearItem({
    required this.value,
    required this.label,
  });

  final int value;
  final String label;

  factory VehicleYearItem.fromJson(Map<String, dynamic> json) => VehicleYearItem(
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
  });

  final String slug;
  final String name;

  factory VehicleLookupItem.fromJson(Map<String, dynamic> json) =>
      VehicleLookupItem(
        slug: json['slug']?.toString() ?? json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? json['label']?.toString() ?? '',
      );
}
