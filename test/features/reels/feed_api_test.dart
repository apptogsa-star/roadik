import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/reels/data/feed_api.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';
import 'package:roadik/features/reels/domain/reel_report.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  test('GET feed uses its documented cursor and parses the page', () async {
    final dio = Dio();
    final api = FeedApi(apiClient: ApiClient(dio: dio));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.method, 'GET');
          expect(options.path, 'feed');
          expect(options.queryParameters['tab'], 'following');
          expect(options.queryParameters['cursor'], 'next-reel');
          expect(options.queryParameters['cycle'], 2);
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'data': {
                  'items': [
                    {
                      'slug': 'roadik-reel',
                      'caption': 'Hello',
                      'seller_name': 'Roadik',
                    },
                  ],
                  'tab': 'following',
                  'tabs': ['for_you', 'following'],
                  'has_more': false,
                },
              },
            ),
          );
        },
      ),
    );

    final page = await api.getFeed(
      const FeedQuery(tab: 'following', cursor: 'next-reel', cycle: 2),
    );
    expect(page.items.single.slug, 'roadik-reel');
    expect(page.tab, 'following');
    expect(page.hasLoadableNextPage, isFalse);
  });

  test(
    'near feed sends both location headers without adding coordinates to query',
    () async {
      final dio = Dio();
      final api = FeedApi(apiClient: ApiClient(dio: dio));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.queryParameters['near'], 1);
            expect(options.queryParameters.containsKey('lat'), isFalse);
            expect(options.headers['X-Device-Lat'], '30.0444');
            expect(options.headers['X-Device-Lng'], '31.2357');
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'status': true,
                  'data': {'items': [], 'has_more': false},
                },
              ),
            );
          },
        ),
      );

      await api.getFeed(
        const FeedQuery(near: true, latitude: 30.0444, longitude: 31.2357),
      );
    },
  );

  test('partial location does not send either header', () {
    expect(const FeedQuery(near: true, latitude: 30).locationHeaders, isEmpty);
  });

  test('POST like reads server toggle state and count', () async {
    final dio = Dio();
    final api = FeedApi(apiClient: ApiClient(dio: dio));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.method, 'POST');
          expect(options.path, 'reels/roadik-reel/like');
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'data': {'is_liked': true, 'likes_count': 13},
              },
            ),
          );
        },
      ),
    );

    final result = await api.toggleLike('roadik-reel');
    expect(result.active, isTrue);
    expect(result.count, 13);
  });

  test('GET comments queries official reels endpoint and parses cursor meta', () async {
    final dio = Dio();
    final api = FeedApi(apiClient: ApiClient(dio: dio));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.method, 'GET');
          expect(options.path, 'reels/roadik-reel/comments');
          expect(options.queryParameters['cursor'], 'cursor_123');
          expect(options.queryParameters['per_page'], 20);
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'data': [
                  {
                    'id': 1,
                    'body': 'Awesome reel!',
                    'user': {'name': 'Ahmed', 'avatar_url': 'https://example.com/a.jpg'},
                    'created_at': '2026-11-24T05:00:00Z',
                  },
                ],
                'meta': {
                  'next_cursor': 'cursor_456',
                  'has_more': true,
                  'comments_count': 5,
                },
              },
            ),
          );
        },
      ),
    );

    final page = await api.getCommentsPage('roadik-reel', cursor: 'cursor_123');
    expect(page.items.length, 1);
    expect(page.items.first.body, 'Awesome reel!');
    expect(page.items.first.userName, 'Ahmed');
    expect(page.nextCursor, 'cursor_456');
    expect(page.hasMore, isTrue);
    expect(page.commentsCount, 5);
  });

  test('POST comments sends body to official reels endpoint', () async {
    final dio = Dio();
    final api = FeedApi(apiClient: ApiClient(dio: dio));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.method, 'POST');
          expect(options.path, 'reels/roadik-reel/comments');
          expect(options.data, {'body': 'Nice video'});
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 201,
              data: {
                'status': true,
                'data': {
                  'id': 99,
                  'body': 'Nice video',
                  'user_name': 'TestUser',
                },
              },
            ),
          );
        },
      ),
    );

    final comment = await api.postComment(reelSlug: 'roadik-reel', body: 'Nice video');
    expect(comment, isNotNull);
    expect(comment!.id, 99);
    expect(comment.body, 'Nice video');
    expect(comment.userName, 'TestUser');
  });

  test('POST view records view on official reels endpoint', () async {
    final dio = Dio();
    final api = FeedApi(apiClient: ApiClient(dio: dio));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.method, 'POST');
          expect(options.path, 'reels/roadik-reel/view');
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'data': {'views_count': 42},
              },
            ),
          );
        },
      ),
    );

    final viewsCount = await api.recordView('roadik-reel');
    expect(viewsCount, 42);
  });

  test('GET report-reasons fetches dynamic reasons list', () async {
    final dio = Dio();
    final api = FeedApi(apiClient: ApiClient(dio: dio));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.method, 'GET');
          expect(options.path, 'report-reasons');
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'data': [
                  {'value': 'offensive', 'label': 'محتوى مسيء'},
                  {'value': 'fraud', 'label': 'احتيال'},
                ],
              },
            ),
          );
        },
      ),
    );

    final reasons = await api.getReportReasons();
    expect(reasons.length, 2);
    expect(reasons.first.key, 'offensive');
    expect(reasons.first.label, 'محتوى مسيء');
  });

  test('POST report routes correctly for reel, business, and seller', () async {
    final dio = Dio();
    final api = FeedApi(apiClient: ApiClient(dio: dio));
    String? lastPath;
    dynamic lastData;

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          lastPath = options.path;
          lastData = options.data;
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {'status': true, 'message': 'تم تسجيل البلاغ'},
            ),
          );
        },
      ),
    );

    // 1. Reel report
    final res1 = await api.submitReport(
      target: ContentReportTarget.reel,
      targetSlugOrId: 'reel-xyz',
      reason: 'offensive',
      note: 'Spam comment',
    );
    expect(lastPath, 'reels/reel-xyz/report');
    expect(lastData, {'reason': 'offensive', 'note': 'Spam comment'});
    expect(res1.success, isTrue);

    // 2. Business report
    final res2 = await api.submitReport(
      target: ContentReportTarget.business,
      targetSlugOrId: 'auto-repair',
      reason: 'fraud',
    );
    expect(lastPath, 'businesses/auto-repair/report');
    expect(lastData, {'reason': 'fraud'});
    expect(res2.success, isTrue);

    // 3. Seller report
    final res3 = await api.submitReport(
      target: ContentReportTarget.seller,
      targetSlugOrId: 'seller-123',
      reason: 'misleading',
    );
    expect(lastPath, 'sellers/seller-123/report');
    expect(lastData, {'reason': 'misleading'});
    expect(res3.success, isTrue);
  });
}
