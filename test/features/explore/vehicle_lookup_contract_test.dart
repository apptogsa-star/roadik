import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/features/explore/data/discovery_api.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';
import 'package:shared_preferences/shared_preferences.dart';

DiscoveryApi _api(List<RequestOptions> requests, {bool fail = false}) {
  final dio = Dio();
  final api = DiscoveryApi(apiClient: ApiClient(dio: dio));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        requests.add(options);
        handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: {
              'status': !fail,
              'message': fail ? 'Lookup unavailable' : 'OK',
              'data': {
                'items': switch (options.path) {
                  'vehicle/models' => [
                    {'id': 72, 'slug': '3-series', 'name': '3 Series'},
                  ],
                  'vehicle/years' => [
                    {'value': 2018, 'label': '2018'},
                  ],
                  'vehicle/generations' => [
                    {
                      'id': 79,
                      'slug': 'f30',
                      'name': 'F30',
                      'year_range': '2012 – 2018',
                    },
                  ],
                  'vehicle/trims' => [
                    {'id': 121, 'slug': '320i', 'name': '320i'},
                  ],
                  _ => [],
                },
              },
            },
          ),
        );
      },
    ),
  );
  return api;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  test(
    'captured live catalog payloads preserve the real model, generation, and trim IDs',
    () {
      final fixture =
          jsonDecode(
                File(
                  'docs/roadik_api_contract/vehicle_filters_live_2026-11-30.json',
                ).readAsStringSync(),
              )
              as Map;
      final responses = fixture['responses'] as List;
      List<Map<String, dynamic>> items(String path) {
        final entry = responses.cast<Map>().firstWhere(
          (response) => response['path'] == path,
        );
        return ((entry['body'] as Map)['data']['items'] as List)
            .cast<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }

      final models = items(
        '/vehicle/models?make=bmw&locale=en',
      ).map(VehicleModelItem.fromJson);
      final generations = items(
        '/vehicle/generations?model_id=72',
      ).map(VehicleLookupItem.fromJson).toList();
      final trims = items(
        '/vehicle/trims?generation_id=79',
      ).map(VehicleLookupItem.fromJson);
      expect(models.singleWhere((model) => model.slug == '3-series').id, 72);
      expect(
        generations.singleWhere((generation) => generation.slug == 'f30').id,
        79,
      );
      expect(
        generations.map((generation) => generation.id).toSet(),
        hasLength(generations.length),
      );
      expect(trims.single.id, 121);
      expect(
        items(
          '/vehicle/years?generation_id=79',
        ).map(VehicleYearItem.fromJson).map((year) => year.value),
        [2018, 2017, 2016, 2015, 2014, 2013, 2012],
      );
    },
  );

  test(
    'generations use the selected numeric model ID and only the mobile API',
    () async {
      final requests = <RequestOptions>[];
      final options = await _api(requests).getVehicleGenerations(
        make: 'bmw',
        model: '3-series',
        modelId: 72,
        year: 0,
      );
      expect(requests.single.uri.path, '/api/v1/vehicle/generations');
      expect(requests.single.queryParameters, {'model_id': 72});
      expect(options.single.id, 79);
      expect(options.single.name, 'F30 (2012 – 2018)');
    },
  );

  test(
    'a slug-only caller resolves the model ID before requesting generations',
    () async {
      final requests = <RequestOptions>[];
      await _api(
        requests,
      ).getVehicleGenerations(make: 'bmw', model: '3-series', year: 2024);
      expect(requests.map((request) => request.path), [
        'vehicle/models',
        'vehicle/generations',
      ]);
      expect(requests.last.queryParameters, {'model_id': 72});
    },
  );

  test(
    'model years and generation years use the appropriate parent ID',
    () async {
      final requests = <RequestOptions>[];
      final api = _api(requests);
      await api.getVehicleYears(make: 'bmw', model: '3-series', modelId: 72);
      await api.getVehicleYears(
        make: 'bmw',
        model: '3-series',
        modelId: 72,
        generationId: 79,
      );
      expect(requests[0].queryParameters, {'model_id': 72});
      expect(requests[1].queryParameters, {'generation_id': 79});
      expect(
        requests.every(
          (request) => request.uri.path == '/api/v1/vehicle/years',
        ),
        isTrue,
      );
    },
  );

  test('trims use generation_id and preserve the returned ID', () async {
    final requests = <RequestOptions>[];
    final options = await _api(
      requests,
    ).getVehicleTrimsByGeneration(generation: 'f30', generationId: 79);
    expect(requests.single.uri.path, '/api/v1/vehicle/trims');
    expect(requests.single.queryParameters, {'generation_id': 79});
    expect(options.single.id, 121);
  });

  test(
    'a numeric generation key is supported without a slug fallback',
    () async {
      final requests = <RequestOptions>[];
      await _api(requests).getVehicleTrimsByGeneration(generation: '79');
      expect(requests.single.queryParameters, {'generation_id': 79});
    },
  );

  test(
    'an unresolved generation cannot silently request the wrong catalog',
    () async {
      final requests = <RequestOptions>[];
      expect(
        () => _api(requests).getVehicleTrimsByGeneration(generation: 'f30'),
        throwsArgumentError,
      );
      expect(requests, isEmpty);
    },
  );

  test(
    'server errors propagate for retry instead of becoming an empty success',
    () async {
      final requests = <RequestOptions>[];
      await expectLater(
        _api(requests, fail: true).getVehicleGenerations(
          make: 'bmw',
          model: '3-series',
          modelId: 72,
          year: 0,
        ),
        throwsA(isA<ApiException>()),
      );
      expect(requests, hasLength(1));
      expect(requests.single.uri.path, '/api/v1/vehicle/generations');
    },
  );

  test(
    'discovery and Feed prefer exact IDs while keeping slug callers working',
    () {
      const query = FeedQuery(
        make: 'bmw',
        model: '3-series',
        modelId: 72,
        generation: '2012-2018',
        generationId: 79,
        trim: '320i',
        trimId: 121,
      );
      for (final params in [
        query.toParameters(),
        query.toDiscoveryParameters(),
      ]) {
        expect(params['model_id'], 72);
        expect(params['generation_id'], 79);
        expect(params['trim_id'], 121);
        expect(params.containsKey('model'), isFalse);
        expect(params.containsKey('generation'), isFalse);
      }
      expect(
        const FeedQuery(model: '3-series').toParameters()['model'],
        '3-series',
      );
    },
  );
}
