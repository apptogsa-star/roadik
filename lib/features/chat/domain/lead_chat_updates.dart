import 'entities/lead_chat_models.dart';

class ChatThreadUpdates {
  static List<LeadChatMessage> merge(
    List<LeadChatMessage> current,
    List<LeadChatMessage> incoming,
  ) {
    final merged = <String, LeadChatMessage>{};
    for (final message in [...current, ...incoming]) {
      final key = message.id.isNotEmpty
          ? message.id
          : '${message.sender}:${message.createdAt}:${message.message}';
      merged[key] = message;
    }
    final values = merged.values.toList();
    values.sort(
      (a, b) => (a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
          .compareTo(b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0)),
    );
    return values;
  }

  static List<LeadChatMessage> replaceAttachment(
    List<LeadChatMessage> current,
    ChatAttachment updated,
  ) {
    return current
        .map((msg) {
          if (msg.attachments.isEmpty) return msg;
          final idx = msg.attachments.indexWhere((a) => a.id == updated.id);
          if (idx == -1) return msg;
          final next = List<ChatAttachment>.from(msg.attachments);
          next[idx] = updated;
          return msg.copyWith(attachments: next);
        })
        .toList(growable: false);
  }

  static LeadChatSession copy(LeadChatSession chat, {int? unreadCount}) {
    return LeadChatSession(
      reference: chat.reference,
      status: chat.status,
      channel: chat.channel,
      role: chat.role,
      isOpen: chat.isOpen,
      unreadCount: unreadCount ?? chat.unreadCount,
      lastActivityAt: chat.lastActivityAt,
      createdAt: chat.createdAt,
      lastMessage: chat.lastMessage,
      contextLabel: chat.contextLabel,
      counterpartyName: chat.counterpartyName,
      counterpartyAvatar: chat.counterpartyAvatar,
      counterpartyId: chat.counterpartyId,
      counterpartyPublicId: chat.counterpartyPublicId,
      counterpartySlug: chat.counterpartySlug,
      counterpartyType: chat.counterpartyType,
      counterpartyDeepLink: chat.counterpartyDeepLink,
      counterpartyDeepLinkMap: chat.counterpartyDeepLinkMap,
      deepLink: chat.deepLink,
      terminalActions: chat.terminalActions,
      broadcastChannel: chat.broadcastChannel,
      reel: chat.reel,
    );
  }
}
