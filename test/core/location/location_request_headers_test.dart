import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/location/data/location_request_headers.dart';
import 'package:roadik/core/location/domain/device_location.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/explore/data/discovery_api.dart';
import 'package:roadik/features/home/data/datasources/home_remote_data_source.dart';
import 'package:roadik/features/reels/data/feed_api.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';
import 'location_test_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeLocationRepository repository;
  late LocationRequestHeaders headers;
  setUp(() {
    repository = FakeLocationRepository()
      ..result = LocationAccess.available(locationFix());
    headers = LocationRequestHeaders(repository: repository);
  });

  test(
    'reuses the paired fix with original measurement time, without asking',
    () async {
      final result = await headers.load();
      expect(result['X-Device-Lat'], '30.0444');
      expect(result['X-Device-Lng'], '31.2357');
      expect(
        result['X-Device-Location-At'],
        repository.result.location!.measuredAt.toUtc().toIso8601String(),
      );
      expect(repository.requests, isEmpty);
      expect(repository.cachedReads, 1);
    },
  );

  test(
    'no coordinates sent for denied, blocked or disabled location',
    () async {
      for (final status in [
        LocationAccessStatus.denied,
        LocationAccessStatus.settingsRequired,
        LocationAccessStatus.serviceDisabled,
      ]) {
        repository.result = LocationAccess(status);
        expect(
          await headers.load(
            explicit: {'X-Device-Lat': '30', 'X-Device-Lng': '31'},
          ),
          isEmpty,
        );
      }
    },
  );

  test(
    'explicit complete pair wins; partial or invalid pair never mixes with cache',
    () async {
      expect(
        await headers.load(
          explicit: {'X-Device-Lat': '29', 'X-Device-Lng': '32'},
        ),
        {'X-Device-Lat': '29', 'X-Device-Lng': '32'},
      );
      expect(await headers.load(explicit: {'X-Device-Lat': '29'}), isEmpty);
      expect(
        await headers.load(
          explicit: {'X-Device-Lat': 'NaN', 'X-Device-Lng': '32'},
        ),
        isEmpty,
      );
    },
  );

  test(
    'Home, feed, reels and businesses reuse location on real API request options',
    () async {
      final captured = <RequestOptions>[];
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            captured.add(options);
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'status': true,
                  'data': {'items': [], 'sections': []},
                },
              ),
            );
          },
        ),
      );
      final client = ApiClient(dio: dio);
      await HomeRemoteDataSourceImpl(
        apiClient: client,
        locationHeaders: headers,
      ).getHomeData();
      await FeedApi(
        apiClient: client,
        locationHeaders: headers,
      ).getFeed(const FeedQuery());
      final discovery = DiscoveryApi(
        apiClient: client,
        locationHeaders: headers,
      );
      await discovery.getReels(const FeedQuery());
      await discovery.getBusinesses(const FeedQuery());
      expect(captured.map((r) => r.path), [
        'home',
        'feed',
        'reels',
        'businesses',
      ]);
      for (final options in captured) {
        expect(options.headers['X-Device-Lat'], '30.0444');
        expect(options.headers['X-Device-Lng'], '31.2357');
        expect(options.queryParameters['near'], isNull);
      }
      expect(repository.requests, isEmpty);
    },
  );
}
