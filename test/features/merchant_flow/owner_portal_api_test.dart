import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/merchant_flow/data/owner_portal_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  test(
    'uses business portal from current user and reads reel actions',
    () async {
      final requests = <String>[];
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add('${options.method} ${options.path}');
            final data = options.path == 'auth/me'
                ? {
                    'user': {'type': 'client', 'has_business_profile': true},
                  }
                : {
                    'data': [
                      {
                        'id': 7,
                        'title': 'Service',
                        'status': 'draft',
                        'actions': {
                          'can_publish': true,
                          'can_mark_sold': false,
                        },
                      },
                    ],
                    'current_page': 1,
                    'last_page': 1,
                  };
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {'status': true, 'data': data},
              ),
            );
          },
        ),
      );
      final api = OwnerPortalApi(apiClient: ApiClient(dio: dio));

      final page = await api.getReels();
      expect(requests, ['GET auth/me', 'GET business-portal/reels']);
      expect(page.items.single.canPublish, isTrue);
      expect(page.items.single.canMarkSold, isFalse);
    },
  );

  test('PortalReel.fromJson parses comments_count, comments fallback, and normalizes posterUrl', () {
    final withCommentsCount = PortalReel.fromJson({
      'id': 42,
      'slug': 'my-civic-42',
      'title': 'Honda Civic',
      'status': 'published',
      'publish_kind': 'vehicle',
      'views_count': 120,
      'likes_count': 14,
      'comments_count': 9,
      'poster_url': '/storage/reels/civic.jpg',
    });
    expect(withCommentsCount.comments, 9);
    expect(withCommentsCount.views, 120);
    expect(withCommentsCount.likes, 14);
    expect(
      withCommentsCount.posterUrl,
      'https://www.goroadik.com/storage/reels/civic.jpg',
    );

    final withCommentsFallback = PortalReel.fromJson({
      'id': 43,
      'title': 'General update',
      'status': 'published',
      'publish_kind': 'general',
      'comments': 4,
      'thumbnail_url': 'user/thumb.png',
    });
    expect(withCommentsFallback.comments, 4);
    expect(
      withCommentsFallback.posterUrl,
      'https://www.goroadik.com/storage/user/thumb.png',
    );
  });

  test('seller portal is used when current user has no business', () async {
    final requests = <String>[];
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options.path);
          final data = options.path == 'auth/me'
              ? {
                  'user': {'type': 'client', 'has_business_profile': false},
                }
              : {'items': <Map<String, dynamic>>[]};
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {'status': true, 'data': data},
            ),
          );
        },
      ),
    );
    final api = OwnerPortalApi(apiClient: ApiClient(dio: dio));
    await api.getLeads();
    expect(requests, ['auth/me', 'seller-portal/leads']);
  });

  test('unexpected list wrapper is an error, not an empty list', () async {
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final data = options.path == 'auth/me'
              ? {
                  'user': {'has_business_profile': false},
                }
              : {'unrelated': 1};
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {'status': true, 'data': data},
            ),
          );
        },
      ),
    );
    final api = OwnerPortalApi(apiClient: ApiClient(dio: dio));
    expect(api.getLeads(), throwsFormatException);
  });

  test('root pagination meta is preserved for portal lists', () async {
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final data = options.path == 'auth/me'
              ? {
                  'user': {'has_business_profile': true},
                }
              : [
                  {'id': 1, 'title': 'First', 'status': 'draft'},
                ];
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'data': data,
                if (options.path != 'auth/me')
                  'meta': {'current_page': 1, 'last_page': 3},
              },
            ),
          );
        },
      ),
    );
    final api = OwnerPortalApi(apiClient: ApiClient(dio: dio));
    final page = await api.getReels();
    expect(page.page, 1);
    expect(page.hasMore, isTrue);
  });

  test(
    'chat lead rejects automated states and sends allowed terminal action',
    () async {
      final paths = <String>[];
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            paths.add('${options.method} ${options.path}');
            final data = options.path == 'auth/me'
                ? {
                    'user': {'has_business_profile': false},
                  }
                : {
                    'lead': {'id': 9, 'status': 'won', 'channel': 'chat'},
                  };
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {'status': true, 'data': data},
              ),
            );
          },
        ),
      );
      final api = OwnerPortalApi(apiClient: ApiClient(dio: dio));
      const lead = PortalLead(
        id: '9',
        channel: 'chat',
        status: 'new',
        terminalActions: ['won', 'lost'],
      );
      expect(
        () => api.updateLeadStatus(lead, 'contacted'),
        throwsArgumentError,
      );
      await api.updateLeadStatus(lead, 'won');
      expect(paths, ['GET auth/me', 'PATCH seller-portal/leads/9']);
    },
  );

  test('analytics hides advanced data when unavailable', () {
    final analytics = PortalAnalytics.fromJson({
      'advanced_available': false,
      'advanced': {'revenue': 100},
      'summary': {'views': 10},
    });
    expect(analytics.advanced, isNull);
    expect(analytics.summary['views'], 10);
  });

  test(
    'publish and sold use portal endpoints only when actions allow them',
    () async {
      final requests = <String>[];
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add('${options.method} ${options.path}');
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'status': true,
                  'data': options.path == 'auth/me'
                      ? {
                          'user': {'has_business_profile': true},
                        }
                      : <String, dynamic>{},
                },
              ),
            );
          },
        ),
      );
      final api = OwnerPortalApi(apiClient: ApiClient(dio: dio));
      const draft = PortalReel(
        id: '7',
        title: 'Draft',
        status: 'draft',
        canPublish: true,
        canMarkSold: false,
      );
      const published = PortalReel(
        id: '8',
        title: 'Published',
        status: 'published',
        canPublish: false,
        canMarkSold: true,
      );
      expect(() => api.markReelSold(draft), throwsArgumentError);
      await api.publishReel(draft);
      await api.markReelSold(published);
      expect(requests, [
        'GET auth/me',
        'POST business-portal/reels/7/publish',
        'GET auth/me',
        'POST business-portal/reels/8/sold',
      ]);
    },
  );

  test('lead reply respects can_reply_chat and message limit', () async {
    final requests = <String>[];
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add('${options.method} ${options.path}');
          if (options.path.endsWith('/messages')) {
            expect(options.data, {'message': 'Hello'});
          }
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': true,
                'data': options.path == 'auth/me'
                    ? {
                        'user': {'has_business_profile': false},
                      }
                    : <String, dynamic>{},
              },
            ),
          );
        },
      ),
    );
    final api = OwnerPortalApi(apiClient: ApiClient(dio: dio));
    const lead = PortalLead(
      id: '5',
      channel: 'chat',
      status: 'new',
      canReplyChat: true,
    );
    expect(() => api.replyToLead(lead, ' '), throwsArgumentError);
    await api.replyToLead(lead, ' Hello ');
    expect(requests, ['GET auth/me', 'POST seller-portal/leads/5/messages']);
  });
}
