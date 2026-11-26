import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/explore/data/discovery_api.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  test('discovery query shares Feed filters without Feed-only fields', () {
    const query = FeedQuery(
      locale: 'ar',
      tab: 'following',
      search: 'تلميع',
      category: 'detailing',
      near: true,
      cursor: 'next',
      cycle: 2,
    );
    expect(query.toDiscoveryParameters(page: 3, perPage: 40), {
      'locale': 'ar',
      'search': 'تلميع',
      'category': 'detailing',
      'near': 1,
      'page': 3,
      'per_page': 40,
    });
  });

  test('GET businesses reads list data and pagination meta', () async {
    final dio = Dio();
    final api = DiscoveryApi(apiClient: ApiClient(dio: dio));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.path, 'businesses');
          expect(options.queryParameters['category'], 'detailing');
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'data': [
                  {
                    'id': 18,
                    'slug': 'polish-center',
                    'name': 'مركز تلميع',
                    'business_type': 'تلميع',
                    'city': 'القاهرة',
                    'verified': true,
                    'reviews_avg': 4.5,
                    'reviews_count': 2,
                  },
                ],
                'meta': {'current_page': 1, 'last_page': 4, 'total': 7},
              },
            ),
          );
        },
      ),
    );

    final page = await api.getBusinesses(
      const FeedQuery(category: 'detailing'),
    );
    expect(page.items.single.slug, 'polish-center');
    expect(page.items.single.verified, isTrue);
    expect(page.hasMore, isTrue);
    expect(page.total, 7);
  });

  test('near businesses sends GPS as a synchronized header pair', () async {
    final dio = Dio();
    final api = DiscoveryApi(apiClient: ApiClient(dio: dio));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.path, 'businesses');
          expect(options.queryParameters['near'], 1);
          expect(options.headers['X-Device-Lat'], '30.0444');
          expect(options.headers['X-Device-Lng'], '31.2357');
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'data': [],
                'meta': {'current_page': 1, 'last_page': 1, 'total': 0},
              },
            ),
          );
        },
      ),
    );
    await api.getBusinesses(
      const FeedQuery(near: true, latitude: 30.0444, longitude: 31.2357),
    );
  });

  test('GET reels uses the same filters and parses photo media', () async {
    final dio = Dio();
    final api = DiscoveryApi(apiClient: ApiClient(dio: dio));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.path, 'reels');
          expect(options.queryParameters['make'], 'toyota');
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'data': [
                  {
                    'slug': 'photo-reel',
                    'photos': ['https://example.com/reel.webp'],
                    'caption': 'صورة',
                  },
                ],
                'meta': {'current_page': 1, 'last_page': 1, 'total': 1},
              },
            ),
          );
        },
      ),
    );

    final page = await api.getReels(const FeedQuery(make: 'toyota'));
    expect(page.items.single.posterUrl, 'https://example.com/reel.webp');
    expect(page.hasMore, isFalse);
  });

  test('GET categories keeps server slugs and nested children', () async {
    final dio = Dio();
    final api = DiscoveryApi(apiClient: ApiClient(dio: dio));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.path, 'categories');
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'data': {
                  'categories': [
                    {
                      'slug': 'vehicles',
                      'name': 'سيارات',
                      'children': [
                        {'slug': 'buy-used-vehicle', 'name': 'مستعملة'},
                      ],
                    },
                  ],
                },
              },
            ),
          );
        },
      ),
    );

    final categories = await api.getCategories(locale: 'ar');
    expect(categories.single.slug, 'vehicles');
    expect(categories.single.children.single.slug, 'buy-used-vehicle');
  });
}
