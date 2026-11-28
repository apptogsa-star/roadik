import 'package:dio/dio.dart';
import 'package:roadik/core/constants/end_points.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';
import 'package:roadik/features/explore/data/models/discovery_models.dart';

export 'package:roadik/features/explore/data/models/discovery_models.dart';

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
      queryParameters: {if (locale != null) 'locale': locale},
    );
    final body = _body(response);
    final data = body['data'];
    final items = data is Map ? data['items'] : (data is List ? data : null);
    return items is List
        ? items
              .whereType<Map>()
              .map(
                (item) =>
                    VehicleMakeItem.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList()
        : const [];
  }

  Future<List<VehicleModelItem>> getVehicleModels({
    required String make,
    String? locale,
  }) async {
    final response = await _apiClient.get(
      AppEndPoints.vehicleModelsEndPoint,
      queryParameters: {'make': make, if (locale != null) 'locale': locale},
    );
    final body = _body(response);
    final data = body['data'];
    final items = data is Map ? data['items'] : (data is List ? data : null);
    return items is List
        ? items
              .whereType<Map>()
              .map(
                (item) =>
                    VehicleModelItem.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList()
        : const [];
  }

  Future<List<VehicleYearItem>> getVehicleYears({
    required String make,
    required String model,
  }) async {
    final response = await _apiClient.get(
      AppEndPoints.vehicleYearsEndPoint,
      queryParameters: {'make': make, 'model': model},
    );
    final body = _body(response);
    final data = body['data'];
    final items = data is Map ? data['items'] : (data is List ? data : null);
    return items is List
        ? items
              .whereType<Map>()
              .map(
                (item) =>
                    VehicleYearItem.fromJson(Map<String, dynamic>.from(item)),
              )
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
      queryParameters: {'make': make, 'model': model, 'year': year},
    );
    final body = _body(response);
    final data = body['data'];
    final items = data is Map ? data['items'] : (data is List ? data : null);
    return items is List
        ? items
              .whereType<Map>()
              .map(
                (item) =>
                    VehicleLookupItem.fromJson(Map<String, dynamic>.from(item)),
              )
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
      queryParameters: {'make': make, 'model': model, 'year': year},
    );
    final body = _body(response);
    final data = body['data'];
    final items = data is Map ? data['items'] : (data is List ? data : null);
    return items is List
        ? items
              .whereType<Map>()
              .map(
                (item) =>
                    VehicleLookupItem.fromJson(Map<String, dynamic>.from(item)),
              )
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
