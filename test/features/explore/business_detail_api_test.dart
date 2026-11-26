import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/explore/data/business_detail_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  test('business detail honors contact, follow and review flags', () async {
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.path, 'businesses/auto-care');
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'data': {
                  'business': {
                    'slug': 'auto-care',
                    'name': 'Auto Care',
                    'verified': false,
                    'contact': {'phone_url': null, 'has_phone': false},
                    'follow': {
                      'show_button': false,
                      'can_follow': false,
                      'is_following': false,
                    },
                    'review_state': {
                      'can_submit': false,
                      'requires_lead': true,
                      'has_qualifying_lead': false,
                    },
                    'reels': [
                      {'slug': 'first-reel', 'caption': 'A reel'},
                    ],
                    'reviews': [],
                  },
                },
              },
            ),
          );
        },
      ),
    );
    final detail = await BusinessDetailApi(
      apiClient: ApiClient(dio: dio),
    ).getBusiness('auto-care', locale: 'ar');
    expect(detail.canCall, isFalse);
    expect(detail.showFollow, isFalse);
    expect(detail.canReview, isFalse);
    expect(detail.reels.single.slug, 'first-reel');
    expect(detail.verified, isFalse);
  });

  test('submitting a review sends only rating and optional comment', () async {
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.method, 'POST');
          expect(options.path, 'businesses/auto-care/reviews');
          expect(options.data, {'rating': 4, 'comment': 'Good'});
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 201,
              data: {
                'status': true,
                'data': {'id': 1},
              },
            ),
          );
        },
      ),
    );
    await BusinessDetailApi(
      apiClient: ApiClient(dio: dio),
    ).submitReview('auto-care', rating: 4, comment: 'Good');
  });

  test(
    'GET reviews reads the next page using root pagination metadata',
    () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.method, 'GET');
            expect(options.path, 'businesses/auto-care/reviews');
            expect(options.queryParameters['page'], 2);
            expect(options.queryParameters['per_page'], 12);
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'status': true,
                  'data': [
                    {'rating': 5, 'author_name': 'Sam', 'comment': 'Great'},
                  ],
                  'meta': {'current_page': 2, 'last_page': 3},
                },
              ),
            );
          },
        ),
      );
      final page = await BusinessDetailApi(
        apiClient: ApiClient(dio: dio),
      ).getReviews('auto-care', page: 2);
      expect(page.items.single.authorName, 'Sam');
      expect(page.hasMore, isTrue);
    },
  );

  test('GET following reads business cards and pagination', () async {
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.method, 'GET');
          expect(options.path, 'following');
          expect(options.queryParameters, {'per_page': 12, 'page': 1});
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'data': [
                  {'slug': 'auto-care', 'name': 'Auto Care', 'city': 'Cairo'},
                ],
                'meta': {'current_page': 1, 'last_page': 2},
              },
            ),
          );
        },
      ),
    );
    final page = await BusinessDetailApi(
      apiClient: ApiClient(dio: dio),
    ).getFollowing();
    expect(page.items.single.slug, 'auto-care');
    expect(page.hasMore, isTrue);
  });
}
