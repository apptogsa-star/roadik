import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_exception.dart';
import '../domain/entities/map_branch.dart';
import '../domain/entities/map_branch_filters.dart';

class MapBranchesApi {
  const MapBranchesApi({required ApiClient apiClient}) : _client = apiClient;
  final ApiClient _client;

  Future<List<MapBranch>> getBranches({
    required String locale,
    MapBranchFilters filters = const MapBranchFilters(),
  }) async {
    final response = await _client.get(
      'map/branches',
      queryParameters: {'locale': locale, ...filters.toQueryParameters()},
    );
    final raw = response.data;
    if (raw is! Map ||
        raw['type'] != 'FeatureCollection' ||
        raw['features'] is! List) {
      throw ApiException(
        statusCode: response.statusCode,
        message: 'Invalid map response',
      );
    }
    return (raw['features'] as List)
        .whereType<Map>()
        .map(
          (feature) =>
              MapBranch.fromFeature(Map<String, dynamic>.from(feature)),
        )
        .whereType<MapBranch>()
        .toList();
  }
}
