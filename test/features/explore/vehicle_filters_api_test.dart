import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/explore/data/discovery_api.dart';

class _MockDioAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    if (path.contains('vehicle/makes')) {
      return ResponseBody.fromString(
        '''
        {
          "status": true,
          "data": {
            "items": [
              {"id": 1, "slug": "toyota", "name": "Toyota"},
              {"id": 17, "slug": "bmw", "name": "BMW"}
            ]
          }
        }
        ''',
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    if (path.contains('vehicle/models')) {
      return ResponseBody.fromString(
        '''
        {
          "status": true,
          "data": {
            "items": [
              {"id": 72, "slug": "3-series", "name": "3 Series", "body_type": "sedan"}
            ]
          }
        }
        ''',
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    if (path.contains('vehicle/years')) {
      return ResponseBody.fromString(
        '''
        {
          "status": true,
          "data": {
            "items": [
              {"value": 2024, "label": "2024"},
              {"value": 2023, "label": "2023"}
            ]
          }
        }
        ''',
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    if (path.contains('vehicle/generations') || path.contains('vehicle/trims')) {
      return ResponseBody.fromString(
        '''
        {
          "status": true,
          "data": {
            "items": [
              {"slug": "gen1", "name": "Generation 1"}
            ]
          }
        }
        ''',
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString('{"status": false}', 404);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('DiscoveryApi fetches vehicle makes, models, years, and generations dynamically', () async {
    final dio = Dio()..httpClientAdapter = _MockDioAdapter();
    final api = DiscoveryApi(apiClient: ApiClient(dio: dio));

    final makes = await api.getVehicleMakes();
    expect(makes.length, 2);
    expect(makes.first.slug, 'toyota');
    expect(makes.first.name, 'Toyota');

    final models = await api.getVehicleModels(make: 'bmw');
    expect(models.length, 1);
    expect(models.first.slug, '3-series');

    final years = await api.getVehicleYears(make: 'bmw', model: '3-series');
    expect(years.length, 2);
    expect(years.first.value, 2024);

    final gens = await api.getVehicleGenerations(make: 'bmw', model: '3-series', year: 2024);
    expect(gens.length, 1);
    expect(gens.first.slug, 'gen1');
  });
}
