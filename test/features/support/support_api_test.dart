import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/support/data/support_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  SupportApi apiFor(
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
    return SupportApi(apiClient: ApiClient(dio: dio));
  }

  test('categories come from the documented categories endpoint', () async {
    final requests = <RequestOptions>[];
    final api = apiFor(
      (_) => {
        'status': true,
        'data': {
          'categories': [
            {'value': 'billing', 'label': 'Billing'},
            {'slug': 'account'},
            {'code': 'unrecognized'},
          ],
        },
      },
      requests,
    );

    expect(await api.getCategories(), ['billing', 'account']);
    expect(requests.single.path, 'support/categories');
  });

  test(
    'ticket list sends server filters and reads needs attention summary',
    () async {
      final requests = <RequestOptions>[];
      final api = apiFor(
        (_) => {
          'status': true,
          'data': {
            'data': [
              {
                'id': 41,
                'reference': 'SUP-41',
                'category': 'account',
                'subject': 'Cannot update account',
                'status': 'awaiting_user',
                'needs_attention': true,
                'preview': 'Please provide the registered email.',
              },
            ],
          },
          'meta': {
            'summary': {'open': 2, 'awaiting_user': 1},
            'filters': ['open', 'awaiting_user'],
          },
        },
        requests,
      );

      final result = await api.getTickets(
        status: 'awaiting_user',
        category: 'account',
        perPage: 35,
      );
      expect(requests.single.path, 'support/tickets');
      expect(requests.single.queryParameters, {
        'per_page': 35,
        'status': 'awaiting_user',
        'category': 'account',
      });
      expect(result.awaitingUserCount, 1);
      expect(result.tickets.single.reference, 'SUP-41');
      expect(result.tickets.single.needsAttention, isTrue);
      expect(
        result.tickets.single.preview,
        'Please provide the registered email.',
      );
    },
  );

  test(
    'create unwraps data.ticket and preserves reference and public messages',
    () async {
      final requests = <RequestOptions>[];
      final api = apiFor(
        (_) => {
          'status': true,
          'data': {
            'ticket': {
              'id': 72,
              'reference': 'SUP-72',
              'category': 'billing',
              'subject': 'Payment status',
              'status': 'open',
              'messages': [
                {'id': 1, 'body': 'Payment is pending.', 'author_role': 'user'},
                {
                  'id': 2,
                  'body': 'Private staff note.',
                  'author_role': 'admin',
                  'is_internal': true,
                },
              ],
            },
          },
        },
        requests,
      );

      final ticket = await api.createTicket(
        category: 'billing',
        subject: ' Payment status ',
        body: ' The payment has not appeared yet. ',
      );
      expect(requests.single.path, 'support/tickets');
      expect(requests.single.data, {
        'category': 'billing',
        'subject': 'Payment status',
        'body': 'The payment has not appeared yet.',
      });
      expect(ticket.reference, 'SUP-72');
      expect(ticket.messages, hasLength(1));
      expect(ticket.messages.single.authorRole, 'user');
    },
  );

  test(
    'ticket detail uses reference and replies send the message body',
    () async {
      final requests = <RequestOptions>[];
      final api = apiFor(
        (options) => {
          'status': true,
          'data': {
            'ticket': {
              'id': 5,
              'reference': 'SUP-5',
              'category': 'report',
              'subject': 'Report content',
              'body': 'Details from the customer.',
              'status': 'awaiting_user',
              'can_reply': true,
              'messages': [
                {
                  'id': 8,
                  'body': options.method == 'POST'
                      ? 'More detail.'
                      : 'Question',
                  'author_role': options.method == 'POST' ? 'user' : 'admin',
                },
              ],
            },
          },
        },
        requests,
      );

      final detail = await api.getTicket('SUP-5');
      final reply = await api.replyToTicket(
        reference: 'SUP-5',
        body: ' More detail. ',
      );
      expect(requests[0].path, 'support/tickets/SUP-5');
      expect(requests[1].path, 'support/tickets/SUP-5/replies');
      expect(requests[1].data, {'body': 'More detail.'});
      expect(detail.messages.single.authorRole, 'admin');
      expect(reply.messages.single.authorRole, 'user');
    },
  );
}
