class LeadChatBundle {
  const LeadChatBundle({required this.chat, required this.messages});

  final LeadChatSession? chat;
  final List<LeadChatMessage> messages;
}

class LeadChatSession {
  const LeadChatSession({
    required this.reference,
    required this.status,
    required this.channel,
    required this.role,
    required this.isOpen,
    required this.unreadCount,
    required this.lastActivityAt,
    required this.lastMessage,
    required this.contextLabel,
    required this.counterpartyName,
    required this.counterpartyAvatar,
    this.createdAt,
    this.counterpartyId,
    this.counterpartySlug,
    this.counterpartyType,
    this.counterpartyDeepLink,
    this.deepLink,
    required this.terminalActions,
    required this.broadcastChannel,
    this.reel,
  });

  final String reference;
  final String status;
  final String channel;
  final String role;
  final bool isOpen;
  final int unreadCount;
  final DateTime? lastActivityAt;
  final DateTime? createdAt;
  final String lastMessage;
  final String contextLabel;
  final String counterpartyName;
  final String? counterpartyAvatar;
  final Object? counterpartyId;
  final String? counterpartySlug;
  final String? counterpartyType;
  final String? counterpartyDeepLink;
  final String? deepLink;
  final List<String> terminalActions;
  final String? broadcastChannel;
  final Map<String, dynamic>? reel;

  factory LeadChatSession.fromJson(Map<String, dynamic> json) {
    final counterparty = json['counterparty'] is Map
        ? Map<String, dynamic>.from(json['counterparty'] as Map)
        : <String, dynamic>{};
    final reelValue = json['reel'];
    final rawActions = json['terminal_actions'];
    return LeadChatSession(
      reference: json['reference']?.toString() ?? '',
      status: json['status']?.toString() ?? 'new',
      channel: json['channel']?.toString() ?? 'chat',
      role: json['role']?.toString() ?? 'buyer',
      isOpen: json['is_open'] == true,
      unreadCount: _intValue(json['unread_count']),
      lastActivityAt: DateTime.tryParse(
        json['last_activity_at']?.toString() ?? '',
      ),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      lastMessage: json['last_message']?.toString() ?? '',
      contextLabel: json['context_label']?.toString() ?? '',
      counterpartyName: counterparty['name']?.toString() ?? 'محادثة روديك',
      counterpartyAvatar: counterparty['avatar_url']?.toString(),
      counterpartyId: counterparty['id'],
      counterpartySlug: counterparty['slug']?.toString(),
      counterpartyType: counterparty['type']?.toString(),
      counterpartyDeepLink: counterparty['deep_link']?.toString(),
      deepLink: json['deep_link']?.toString(),
      terminalActions: rawActions is List
          ? rawActions.map((action) => action.toString()).toList()
          : const [],
      broadcastChannel: json['broadcast_channel']?.toString(),
      reel: reelValue is Map ? Map<String, dynamic>.from(reelValue) : null,
    );
  }
}

class LeadChatMessage {
  const LeadChatMessage({
    required this.id,
    required this.sender,
    required this.message,
    required this.createdAt,
    this.senderUserId,
  });

  final String id;
  final String sender;
  final String message;
  final DateTime? createdAt;
  final Object? senderUserId;

  factory LeadChatMessage.fromJson(Map<String, dynamic> json) {
    return LeadChatMessage(
      id: json['id']?.toString() ?? '',
      sender: json['sender']?.toString() ?? 'system',
      message: json['message']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      senderUserId: json['sender_user_id'],
    );
  }
}

class LeadContactResult {
  const LeadContactResult({
    required this.reference,
    required this.created,
    required this.updated,
    required this.duplicate,
    required this.redirectUrl,
    required this.phoneUrl,
    required this.message,
  });

  final String? reference;
  final bool created;
  final bool updated;
  final bool duplicate;
  final String? redirectUrl;
  final String? phoneUrl;
  final String message;

  String? preferredPhoneUrl(String? fallback) {
    final fromServer = phoneUrl?.trim();
    if (fromServer != null && fromServer.isNotEmpty) return fromServer;
    final previous = fallback?.trim();
    return previous == null || previous.isEmpty ? null : previous;
  }

  factory LeadContactResult.fromJson(Map<String, dynamic> root) {
    final data = root['data'] is Map
        ? Map<String, dynamic>.from(root['data'] as Map)
        : <String, dynamic>{};
    final contact = data['contact'] is Map
        ? Map<String, dynamic>.from(data['contact'] as Map)
        : <String, dynamic>{};
    return LeadContactResult(
      reference: data['reference']?.toString(),
      created: data['created'] == true,
      updated: data['updated'] == true,
      duplicate: data['duplicate'] == true,
      redirectUrl: data['redirect_url']?.toString(),
      phoneUrl:
          contact['phone_url']?.toString() ?? data['phone_url']?.toString(),
      message: root['message']?.toString() ?? '',
    );
  }
}

int _intValue(dynamic value) =>
    value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? 0;
