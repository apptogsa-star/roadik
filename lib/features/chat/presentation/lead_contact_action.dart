import '../domain/entities/lead_chat_models.dart';

enum LeadActionType { chat, phone }

enum LeadTargetType { reel, business, seller }

class PendingLeadAction {
  const PendingLeadAction({
    required this.type,
    required this.targetType,
    required this.targetReference,
    required this.phoneUrl,
    required this.counterpartyName,
    required this.contextLabel,
  });

  final LeadActionType type;
  final LeadTargetType targetType;
  final String? targetReference;
  final String? phoneUrl;
  final String counterpartyName;
  final String contextLabel;
}

class ChatComposerResult {
  const ChatComposerResult.api(this.bundle)
    : demoMessage = null,
      isDemo = false;
  const ChatComposerResult.demo(this.demoMessage)
    : bundle = null,
      isDemo = true;

  final LeadChatBundle? bundle;
  final String? demoMessage;
  final bool isDemo;
}
