import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/chat/data/seller_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  test('seller detail uses public ID and reads profile, contact and reels', () async {
    final dio = Dio();
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      expect(options.method, 'GET');
      expect(options.path, 'sellers/seller-42');
      handler.resolve(Response(requestOptions: options, data: {
        'status': true,
        'data': {
          'seller': {
            'public_id': 'seller-42',
            'name': 'Mona',
            'avatar_url': 'https://example.test/avatar.jpg',
            'cover_url': 'https://example.test/cover.jpg',
            'city': 'Cairo',
            'contact': {'has_phone': true, 'phone_url': 'tel:+201234567890'},
            'reels': [{'slug': 'reel-1', 'caption': 'Car', 'seller_name': 'Mona'}],
          },
        },
      }));
    }));

    final result = await SellerApi(apiClient: ApiClient(dio: dio))
        .getSeller('seller-42');
    expect(result.redirectBusinessSlug, isNull);
    expect(result.seller?.name, 'Mona');
    expect(result.seller?.phoneUrl, 'tel:+201234567890');
    expect(result.seller?.reels.single.slug, 'reel-1');
  });

  test('business redirect works with no seller JSON', () async {
    final dio = Dio();
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      handler.resolve(Response(requestOptions: options, data: {
        'status': true,
        'data': {'redirect': {'type': 'business', 'slug': 'auto-care'}},
      }));
    }));

    final result = await SellerApi(apiClient: ApiClient(dio: dio))
        .getSeller('seller-42');
    expect(result.redirectBusinessSlug, 'auto-care');
    expect(result.seller, isNull);
  });

  test('unknown seller body is an error rather than a blank profile', () async {
    final dio = Dio();
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
      handler.resolve(Response(requestOptions: options, data: {
        'status': true,
        'data': {'unexpected': 'shape'},
      }));
    }));
    expect(
      () => SellerApi(apiClient: ApiClient(dio: dio)).getSeller('seller-42'),
      throwsFormatException,
    );
  });
}
