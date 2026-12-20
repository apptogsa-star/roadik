class LeadChatBundle {
  const LeadChatBundle({required this.chat, required this.messages});

  final LeadChatSession? chat;
  final List<LeadChatMessage> messages;
}

class ChatMediaTypeLimits {
  const ChatMediaTypeLimits({
    required this.enabled,
    this.mimetypes = const [],
    this.extensions = const [],
    this.maxKilobytes = 0,
    this.maxPerMessage = 0,
    this.maxEdgePx,
    this.maxDurationSeconds,
  });

  final bool enabled;
  final List<String> mimetypes;
  final List<String> extensions;
  final int maxKilobytes;
  final int maxPerMessage;
  final int? maxEdgePx;
  final int? maxDurationSeconds;

  int get maxBytes => maxKilobytes * 1024;

  factory ChatMediaTypeLimits.fromJson(Map<String, dynamic> json) {
    final rawMimes = json['mimetypes'];
    final rawExts = json['extensions'];
    return ChatMediaTypeLimits(
      enabled: json['enabled'] == true,
      mimetypes: rawMimes is List
          ? rawMimes.map((e) => e.toString().toLowerCase()).toList()
          : const [],
      extensions: rawExts is List
          ? rawExts.map((e) => e.toString().toLowerCase()).toList()
          : const [],
      maxKilobytes: _intValue(json['max_kilobytes']),
      maxPerMessage: _intValue(json['max_per_message']),
      maxEdgePx: _nullableInt(json['max_edge_px']),
      maxDurationSeconds: _nullableInt(json['max_duration_seconds']),
    );
  }
}

class ChatMediaUsage {
  const ChatMediaUsage({
    this.userToday = 0,
    this.userRemaining,
    this.leadToday,
    this.leadRemaining,
  });

  final int userToday;
  final int? userRemaining;
  final int? leadToday;
  final int? leadRemaining;

  bool get isExhausted =>
      (userRemaining != null && userRemaining! <= 0) ||
      (leadRemaining != null && leadRemaining! <= 0);

  factory ChatMediaUsage.fromJson(Map<String, dynamic> json) => ChatMediaUsage(
    userToday: _intValue(json['user_today']),
    userRemaining: _nullableInt(json['user_remaining']),
    leadToday: _nullableInt(json['lead_today']),
    leadRemaining: _nullableInt(json['lead_remaining']),
  );
}

class ChatMediaLimits {
  const ChatMediaLimits({
    required this.enabled,
    required this.images,
    required this.videos,
    this.maxFilesTotal = 3,
    this.perUserPerDay = 20,
    this.perLeadPerDay = 40,
    this.signedUrlTtlSeconds = 300,
    this.usage = const ChatMediaUsage(),
  });

  final bool enabled;
  final ChatMediaTypeLimits images;
  final ChatMediaTypeLimits videos;
  final int maxFilesTotal;
  final int perUserPerDay;
  final int perLeadPerDay;
  final int signedUrlTtlSeconds;
  final ChatMediaUsage usage;

  bool get canAttachAnything =>
      enabled && (images.enabled || videos.enabled) && !usage.isExhausted;

  bool get showAttachButton => enabled && (images.enabled || videos.enabled);

  factory ChatMediaLimits.fromJson(Map<String, dynamic> raw) {
    final limits = raw['limits'] is Map
        ? Map<String, dynamic>.from(raw['limits'] as Map)
        : raw;
    final imagesMap = limits['images'] is Map
        ? Map<String, dynamic>.from(limits['images'] as Map)
        : <String, dynamic>{};
    final videosMap = limits['videos'] is Map
        ? Map<String, dynamic>.from(limits['videos'] as Map)
        : <String, dynamic>{};
    final messageMap = limits['message'] is Map
        ? Map<String, dynamic>.from(limits['message'] as Map)
        : <String, dynamic>{};
    final quotasMap = limits['quotas'] is Map
        ? Map<String, dynamic>.from(limits['quotas'] as Map)
        : <String, dynamic>{};
    final usageMap = limits['usage'] is Map
        ? Map<String, dynamic>.from(limits['usage'] as Map)
        : <String, dynamic>{};
    return ChatMediaLimits(
      enabled: limits['enabled'] == true,
      images: ChatMediaTypeLimits.fromJson(imagesMap),
      videos: ChatMediaTypeLimits.fromJson(videosMap),
      maxFilesTotal: _intValue(messageMap['max_files_total']) == 0
          ? 3
          : _intValue(messageMap['max_files_total']),
      perUserPerDay: _intValue(quotasMap['per_user_per_day']) == 0
          ? 20
          : _intValue(quotasMap['per_user_per_day']),
      perLeadPerDay: _intValue(quotasMap['per_lead_per_day']) == 0
          ? 40
          : _intValue(quotasMap['per_lead_per_day']),
      signedUrlTtlSeconds: _intValue(limits['signed_url_ttl_seconds']) == 0
          ? 300
          : _intValue(limits['signed_url_ttl_seconds']),
      usage: ChatMediaUsage.fromJson(usageMap),
    );
  }
}

class ChatAttachment {
  const ChatAttachment({
    required this.id,
    required this.kind,
    this.mime,
    this.size = 0,
    this.width,
    this.height,
    this.durationSeconds,
    this.url,
    this.thumbUrl,
    this.expiresAt,
    this.hidden = false,
  });

  final String id;
  final String kind; // 'image' | 'video'
  final String? mime;
  final int size;
  final int? width;
  final int? height;
  final int? durationSeconds;
  final String? url;
  final String? thumbUrl;
  final DateTime? expiresAt;
  final bool hidden;

  bool get isImage => kind == 'image';
  bool get isVideo => kind == 'video';

  bool get isExpiringSoon {
    if (hidden) return false;
    final exp = expiresAt;
    if (exp == null) return false;
    return DateTime.now().toUtc().isAfter(
      exp.toUtc().subtract(const Duration(seconds: 30)),
    );
  }

  ChatAttachment copyWith({
    String? url,
    String? thumbUrl,
    DateTime? expiresAt,
    bool? hidden,
  }) => ChatAttachment(
    id: id,
    kind: kind,
    mime: mime,
    size: size,
    width: width,
    height: height,
    durationSeconds: durationSeconds,
    url: hidden == true ? null : (url ?? this.url),
    thumbUrl: hidden == true ? null : (thumbUrl ?? this.thumbUrl),
    expiresAt: hidden == true ? null : (expiresAt ?? this.expiresAt),
    hidden: hidden ?? this.hidden,
  );

  factory ChatAttachment.fromJson(Map<String, dynamic> json) {
    final isHidden = json['hidden'] == true;
    return ChatAttachment(
      id: json['id']?.toString() ?? '',
      kind: json['kind']?.toString() ?? 'image',
      mime: json['mime']?.toString(),
      size: _intValue(json['size']),
      width: _nullableInt(json['width']),
      height: _nullableInt(json['height']),
      durationSeconds: _nullableInt(json['duration_seconds']),
      url: isHidden ? null : _nonEmptyStr(json['url']),
      thumbUrl: isHidden ? null : _nonEmptyStr(json['thumb_url']),
      expiresAt: isHidden
          ? null
          : DateTime.tryParse(json['expires_at']?.toString() ?? ''),
      hidden: isHidden,
    );
  }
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
    this.counterpartyPublicId,
    this.counterpartySlug,
    this.counterpartyType,
    this.counterpartyDeepLink,
    this.counterpartyDeepLinkMap,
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
  final String? counterpartyPublicId;
  final String? counterpartySlug;
  final String? counterpartyType;
  final String? counterpartyDeepLink;
  final Map<String, dynamic>? counterpartyDeepLinkMap;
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
    final rawCounterpartyLink = counterparty['deep_link'];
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
      counterpartyPublicId: _nonEmptyStr(counterparty['public_id']),
      counterpartySlug: _nonEmptyStr(
        counterparty['slug'] ?? counterparty['business_slug'],
      ),
      counterpartyType: counterparty['type']?.toString(),
      counterpartyDeepLink: rawCounterpartyLink is String
          ? rawCounterpartyLink
          : null,
      counterpartyDeepLinkMap: rawCounterpartyLink is Map
          ? Map<String, dynamic>.from(rawCounterpartyLink)
          : null,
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
    this.bodyType = 'text',
    this.attachmentsCount = 0,
    this.attachments = const [],
  });

  final String id;
  final String sender;
  final String message;
  final DateTime? createdAt;
  final Object? senderUserId;
  final String bodyType;
  final int attachmentsCount;
  final List<ChatAttachment> attachments;

  LeadChatMessage copyWith({List<ChatAttachment>? attachments}) =>
      LeadChatMessage(
        id: id,
        sender: sender,
        message: message,
        createdAt: createdAt,
        senderUserId: senderUserId,
        bodyType: bodyType,
        attachmentsCount: attachments?.length ?? attachmentsCount,
        attachments: attachments ?? this.attachments,
      );

  factory LeadChatMessage.fromJson(Map<String, dynamic> json) {
    final rawAttachments = json['attachments'];
    final attachments = rawAttachments is List
        ? rawAttachments
              .whereType<Map>()
              .map(
                (item) =>
                    ChatAttachment.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList(growable: false)
        : const <ChatAttachment>[];
    final count = _intValue(json['attachments_count']);
    return LeadChatMessage(
      id: json['id']?.toString() ?? '',
      sender: json['sender']?.toString() ?? 'system',
      message: json['message']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      senderUserId: json['sender_user_id'],
      bodyType: _nonEmptyStr(json['body_type']) ?? 'text',
      attachmentsCount: count > 0 ? count : attachments.length,
      attachments: attachments,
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

int? _nullableInt(dynamic value) =>
    value is num ? value.toInt() : int.tryParse(value?.toString() ?? '');

String? _nonEmptyStr(dynamic value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}
