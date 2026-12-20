import '../entities/lead_chat_models.dart';

abstract interface class ChatSharingRepository {
  Future<List<LeadChatSession>> recipients();
}
