import 'package:roadik/core/constants/end_points.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'models/discovery_models.dart';

/// Vehicle lookups use numeric parent IDs. Discovery filters also accept slugs.
class VehicleCatalogApi {
  const VehicleCatalogApi(this.client);

  final ApiClient client;

  Future<List<VehicleMakeItem>> makes({String? locale}) => _items(
    AppEndPoints.vehicleMakesEndPoint,
    {if (locale != null) 'locale': locale},
    VehicleMakeItem.fromJson,
  );

  Future<List<VehicleModelItem>> models(String make, {String? locale}) =>
      _items(AppEndPoints.vehicleModelsEndPoint, {
        'make': make,
        if (locale != null) 'locale': locale,
      }, VehicleModelItem.fromJson);

  Future<int> _modelId(String make, String model, int? id) async {
    final numericId = id ?? int.tryParse(model);
    if (numericId != null && numericId > 0) return numericId;
    final options = await models(make);
    for (final option in options) {
      if (option.slug == model && option.id > 0) return option.id;
    }
    throw ArgumentError.value(model, 'model', 'Unknown vehicle model');
  }

  Future<List<VehicleYearItem>> years({
    required String make,
    required String model,
    int? modelId,
    int? generationId,
  }) async => _items(
    AppEndPoints.vehicleYearsEndPoint,
    generationId != null
        ? {'generation_id': generationId}
        : {'model_id': await _modelId(make, model, modelId)},
    VehicleYearItem.fromJson,
  );

  Future<List<VehicleLookupItem>> generations({
    required String make,
    required String model,
    int? modelId,
  }) async => _items(AppEndPoints.vehicleGenerationsEndPoint, {
    'model_id': await _modelId(make, model, modelId),
  }, VehicleLookupItem.fromJson);

  Future<List<VehicleLookupItem>> trims({
    String? generation,
    int? generationId,
  }) {
    final id = generationId ?? int.tryParse(generation ?? '');
    if (id == null || id <= 0) {
      throw ArgumentError.value(
        generation,
        'generation',
        'A generation ID is required',
      );
    }
    return _items(AppEndPoints.vehicleTrimsEndPoint, {
      'generation_id': id,
    }, VehicleLookupItem.fromJson);
  }

  Future<List<T>> _items<T>(
    String path,
    Map<String, dynamic> query,
    T Function(Map<String, dynamic>) parser,
  ) async {
    final response = await client.get(path, queryParameters: query);
    final body = response.data;
    if (body is! Map || body['status'] != true) {
      throw ApiException(
        statusCode: response.statusCode,
        message: body is Map
            ? body['message']?.toString() ?? 'Vehicle lookup failed'
            : 'Vehicle lookup failed',
        errors: body is Map ? body['errors'] : null,
      );
    }
    final data = body['data'];
    final items = data is Map ? data['items'] : data;
    return items is List
        ? items
              .whereType<Map>()
              .map((item) => parser(Map<String, dynamic>.from(item)))
              .toList()
        : const [];
  }
}
