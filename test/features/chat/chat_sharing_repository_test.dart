import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/chat/data/lead_chat_api.dart';
import 'package:roadik/features/chat/data/repositories/chat_sharing_repository_impl.dart';
import 'package:roadik/features/chat/domain/entities/lead_chat_models.dart';

LeadChatSession shareChat(
  String ref, {
  bool open = true,
  String channel = 'chat',
}) => LeadChatSession.fromJson({
  'reference': ref,
  'is_open': open,
  'channel': channel,
});

class _Api extends LeadChatApi {
  _Api(this.pages) : super(apiClient: ApiClient(dio: Dio()));
  final Map<String, List<LeadChatSession>> pages;
  final requested = <String>[];
  @override
  Future<List<LeadChatSession>> getInbox({
    String role = 'buyer',
    int page = 1,
  }) async {
    requested.add('$role:$page');
    return pages['$role:$page'] ?? [];
  }
}

void main() {
  test(
    'combines both roles and pages, excludes closed/phone and deduplicates',
    () async {
      final api = _Api({
        'buyer:1': List.generate(20, (i) => shareChat('b$i')),
        'buyer:2': [shareChat('last')],
        'owner:1': [
          shareChat('b0'),
          shareChat('owner'),
          shareChat('closed', open: false),
          shareChat('phone', channel: 'phone'),
        ],
      });
      final refs = (await ChatSharingRepositoryImpl(
        api,
      ).recipients()).map((chat) => chat.reference).toList();
      expect(refs, hasLength(22));
      expect(refs, containsAll(['last', 'owner']));
      expect(refs, isNot(contains('closed')));
      expect(api.requested, contains('buyer:2'));
    },
  );
  test(
    'a server repeating a full page cannot create an endless fetch',
    () async {
      final batch = List.generate(20, (i) => shareChat('b$i'));
      final api = _Api({'buyer:1': batch, 'buyer:2': batch});
      expect(await ChatSharingRepositoryImpl(api).recipients(), hasLength(20));
      expect(api.requested, isNot(contains('buyer:3')));
    },
  );
}
