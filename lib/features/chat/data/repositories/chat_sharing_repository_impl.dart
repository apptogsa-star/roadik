import '../../domain/entities/lead_chat_models.dart';
import '../../domain/repositories/chat_sharing_repository.dart';
import '../lead_chat_api.dart';
import 'package:dio/dio.dart';

class ChatSharingRepositoryImpl implements ChatSharingRepository {
  const ChatSharingRepositoryImpl(this.api);
  final LeadChatApi api;

  @override
  Future<List<LeadChatSession>> recipients() async {
    // Both roles are available to the same user, including personal sellers.
    final lists = await Future.wait([_role('buyer'), _role('owner')]);
    return {
      for (final chat in lists.expand((list) => list))
        if (chat.reference.isNotEmpty && chat.isOpen && chat.channel == 'chat')
          chat.reference: chat,
    }.values.toList();
  }

  Future<List<LeadChatSession>> _role(String role) async {
    final chats = <String, LeadChatSession>{};
    for (var page = 1; ; page++) {
      List<LeadChatSession> batch;
      try {
        batch = await api.getInbox(role: role, page: page);
      } on DioException catch (error) {
        if (role == 'owner' && error.response?.statusCode == 403) return [];
        rethrow;
      }
      final previous = chats.length;
      for (final chat in batch) {
        chats[chat.reference] = chat;
      }
      // Stop if pagination is ignored, so a repeated page cannot loop forever.
      if (batch.length < 20 || chats.length == previous) break;
    }
    return chats.values.toList();
  }
}
