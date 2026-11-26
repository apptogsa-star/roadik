import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/reels/data/saved_reels_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  test('saved page reads feed-shaped cards and pagination metadata', () async {
    final dio = Dio();
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      expect(options.method, 'GET');
      expect(options.path, 'saved-reels');
      expect(options.queryParameters, {'page': 2, 'per_page': 12});
      handler.resolve(Response(requestOptions: options, data: {
        'status': true,
        'data': [
          {'slug': 'reel-2', 'caption': 'Saved car', 'seller_name': 'Mona', 'is_saved': true},
        ],
        'meta': {'current_page': 2, 'last_page': 3},
      }));
    }));
    final page = await SavedReelsApi(apiClient: ApiClient(dio: dio))
        .getSavedReels(page: 2);
    expect(page.items.single.slug, 'reel-2');
    expect(page.items.single.caption, 'Saved car');
    expect(page.page, 2);
    expect(page.hasMore, isTrue);
  });

  test('malformed saved page throws rather than appearing empty', () async {
    final dio = Dio();
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      handler.resolve(Response(requestOptions: options, data: {
        'status': true,
        'data': {'unexpected': []},
      }));
    }));
    expect(
      () => SavedReelsApi(apiClient: ApiClient(dio: dio)).getSavedReels(),
      throwsFormatException,
    );
  });

  test('unsave returns server state and rejects an absent state', () async {
    final dio = Dio();
    var responseSaved = false;
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      expect(options.method, 'POST');
      expect(options.path, 'reels/reel-2/save');
      handler.resolve(Response(requestOptions: options, data: {
        'status': true,
        'data': responseSaved ? <String, dynamic>{} : {'saved': false},
      }));
    }));
    final api = SavedReelsApi(apiClient: ApiClient(dio: dio));
    expect(await api.toggleSave('reel-2'), isFalse);
    responseSaved = true;
    expect(() => api.toggleSave('reel-2'), throwsFormatException);
  });
}
