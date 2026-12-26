import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/notifications/data/notification_api.dart';
import 'package:roadik/features/notifications/data/models/notification_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  NotificationApi apiFor(
    Map<String, dynamic> Function(RequestOptions options) respond,
    List<RequestOptions> requests,
  ) {
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: respond(options),
            ),
          );
        },
      ),
    );
    return NotificationApi(apiClient: ApiClient(dio: dio));
  }

  test(
    'inbox uses server filter and reads UUID, deep link, and unread metadata',
    () async {
      final requests = <RequestOptions>[];
      final api = apiFor(
        (_) => {
          'status': true,
          'data': {
            'data': [
              {
                'id': 'd7bd2bfa-3f76-41d7-a1d3-cbc5d0db58b8',
                'notification_type': 'support_ticket_admin_reply',
                'title': 'Support replied',
                'body': 'Please check the information.',
                'read_at': null,
                'created_at': '2026-11-22T10:30:00Z',
                'deep_link': {
                  'screen': 'support_ticket',
                  'params': {'reference': 'SUP-208'},
                },
                'data': {'ticket_reference': 'SUP-208'},
              },
            ],
          },
          'meta': {
            'unread_count': 4,
            'filters': ['all', 'unread', 'support'],
          },
        },
        requests,
      );

      final inbox = await api.getNotifications(filter: 'support', perPage: 24);
      expect(requests.single.path, 'notifications');
      expect(requests.single.queryParameters, {
        'filter': 'support',
        'per_page': 24,
      });
      expect(inbox.available, isTrue);
      expect(inbox.unreadCount, 4);
      expect(inbox.notifications.single.isRead, isFalse);
      expect(
        inbox.notifications.single.deepLink?['params']?['reference'],
        'SUP-208',
      );
    },
  );

  test(
    'inbox parses meta.filters map including marketing filter and labels',
    () async {
      final requests = <RequestOptions>[];
      final api = apiFor(
        (_) => {
          'status': true,
          'data': <dynamic>[],
          'meta': {
            'unread_count': 0,
            'filters': {
              'all': 'All',
              'unread': 'Unread',
              'leads': 'Messages',
              'billing': 'Billing',
              'activity': 'Activity',
              'support': 'Support',
              'marketing': 'Tips & updates',
            },
          },
        },
        requests,
      );

      final inbox = await api.getNotifications(filter: 'marketing');
      expect(requests.single.queryParameters['filter'], 'marketing');
      expect(inbox.filters, [
        'all',
        'unread',
        'leads',
        'billing',
        'activity',
        'support',
        'marketing',
      ]);
      expect(inbox.filterLabels['marketing'], 'Tips & updates');
    },
  );

  test('read actions call the documented POST routes', () async {
    final requests = <RequestOptions>[];
    final api = apiFor(
      (_) => {'status': true, 'data': <String, dynamic>{}},
      requests,
    );

    await api.markRead('d7bd2bfa-3f76-41d7-a1d3-cbc5d0db58b8');
    await api.markAllRead();
    expect(requests.map((request) => request.method), ['POST', 'POST']);
    expect(requests.map((request) => request.path), [
      'notifications/d7bd2bfa-3f76-41d7-a1d3-cbc5d0db58b8/read',
      'notifications/read-all',
    ]);
  });

  test('unread count preserves available false from the server', () async {
    final requests = <RequestOptions>[];
    final api = apiFor(
      (_) => {
        'status': true,
        'data': {'available': false, 'unread_count': 0},
      },
      requests,
    );

    final count = await api.getUnreadCount();
    expect(requests.single.path, 'notifications/unread-count');
    expect(count.available, isFalse);
    expect(count.count, 0);
  });

  test(
    '503 inbox response becomes unavailable instead of fake demo rows',
    () async {
      final requests = <RequestOptions>[];
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 503,
                  data: {
                    'status': false,
                    'message': 'Notifications unavailable',
                  },
                ),
              ),
            );
          },
        ),
      );
      final api = NotificationApi(apiClient: ApiClient(dio: dio));

      final inbox = await api.getNotifications();
      final unread = await api.getUnreadCount();
      expect(inbox.available, isFalse);
      expect(inbox.notifications, isEmpty);
      expect(unread.available, isFalse);
      expect(requests.map((request) => request.path), [
        'notifications',
        'notifications/unread-count',
      ]);
    },
  );

  test(
    'preferences read capability flags and PUT all supplied values',
    () async {
      final requests = <RequestOptions>[];
      final api = apiFor(
        (options) => options.method == 'GET'
            ? {
                'status': true,
                'data': {
                  'preferences': {'notify_leads_push': true},
                  'capabilities': {
                    'has_email': true,
                    'has_phone': false,
                    'fcm_enabled': true,
                  },
                  'categories': {'leads': 'Customer requests'},
                },
              }
            : {
                'status': true,
                'data': {
                  'preferences': options.data,
                  'capabilities': {'has_email': true, 'has_phone': false},
                  'categories': {},
                },
              },
        requests,
      );

      final current = await api.getPreferences();
      expect(current.values['notify_leads_push'], isTrue);
      expect(current.hasEmail, isTrue);
      expect(current.hasPhone, isFalse);
      expect(current.capabilities['fcm_enabled'], isTrue);

      const values = NotificationPreferences(
        values: {
          'notify_leads_in_app': true,
          'notify_leads_email': true,
          'notify_leads_whatsapp': false,
          'notify_leads_live_alert': true,
          'notify_leads_push': true,
          'notify_billing_in_app': true,
          'notify_billing_email': true,
          'notify_billing_whatsapp': true,
          'notification_sound_enabled': false,
        },
      );
      await api.updatePreferences(values);
      expect(requests.last.path, 'notification-preferences');
      expect(requests.last.method, 'PUT');
      expect(requests.last.data, values.values);
      expect(
        (await api.getPreferences()).values['notification_sound_enabled'],
        isFalse,
      );
    },
  );
}
