import 'package:dio/dio.dart';

import '../../../core/constants/end_points.dart';
import '../../../core/network/api_client.dart';

class LeadChatApi {
  LeadChatApi({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<List<LeadChatSession>> getInbox({String role = 'buyer'}) async {
    final response = await _apiClient.get(
      AppEndPoints.chatsEndPoint,
      queryParameters: {'role': role, 'per_page': 20},
    );
    final data = _unwrap(response.data);
    final rawChats = data is List
        ? data
        : data is Map
        ? (data['chats'] ?? data['items'] ?? data['data'])
        : null;
    if (rawChats is! List) return const [];
    return rawChats
        .whereType<Map>()
        .map(
          (chat) => LeadChatSession.fromJson(Map<String, dynamic>.from(chat)),
        )
        .toList();
  }

  Future<LeadChatBundle> getChat(String reference) async {
    final response = await _apiClient.get(_chatPath(reference));
    return _bundle(_unwrap(response.data));
  }

  Future<LeadChatBundle> startReelChat({
    required String reel,
    required String message,
  }) async {
    final response = await _apiClient.post(
      '${AppEndPoints.reelsEndPoint}/${Uri.encodeComponent(reel)}/chat',
      data: {'message': message.trim()},
    );
    return _bundle(_unwrap(response.data));
  }

  Future<LeadChatBundle> startBusinessChat({
    required String business,
    required String message,
  }) async {
    final response = await _apiClient.post(
      '${AppEndPoints.businessesEndPoint}/${Uri.encodeComponent(business)}/chat',
      data: {'message': message.trim()},
    );
    return _bundle(_unwrap(response.data));
  }

  Future<LeadChatBundle> startSellerChat({
    required String publicId,
    required String message,
  }) async {
    final response = await _apiClient.post(
      'sellers/${Uri.encodeComponent(publicId)}/chat',
      data: {'message': message.trim()},
    );
    return _bundle(_unwrap(response.data));
  }

  Future<LeadContactResult> contactReel({
    required String reel,
    String? message,
    String? entrySurface,
  }) async {
    return _contactLead(
      '${AppEndPoints.reelsEndPoint}/${Uri.encodeComponent(reel)}/contact',
      message: message,
      entrySurface: entrySurface,
    );
  }

  Future<LeadContactResult> contactBusiness({
    required String business,
    String? message,
    String? entrySurface,
  }) {
    return _contactLead(
      '${AppEndPoints.businessesEndPoint}/${Uri.encodeComponent(business)}/contact',
      message: message,
      entrySurface: entrySurface,
    );
  }

  Future<LeadContactResult> contactSeller({
    required String publicId,
    String? message,
    String? entrySurface,
  }) {
    return _contactLead(
      'sellers/${Uri.encodeComponent(publicId)}/contact',
      message: message,
      entrySurface: entrySurface,
    );
  }

  Future<LeadContactResult> _contactLead(
    String path, {
    String? message,
    String? entrySurface,
  }) async {
    try {
      final response = await _apiClient.post(
        path,
        data: {
          'channel': 'phone',
          if (message != null && message.trim().isNotEmpty)
            'message': message.trim(),
          if (entrySurface != null) 'entry_surface': entrySurface,
        },
      );
      return LeadContactResult.fromJson(_asMap(response.data));
    } on DioException catch (error) {
      if (error.response?.statusCode == 409 && error.response?.data is Map) {
        return LeadContactResult.fromJson(_asMap(error.response!.data));
      }
      rethrow;
    }
  }

  Future<LeadChatBundle> sendMessage({
    required String reference,
    required String message,
  }) async {
    final response = await _apiClient.post(
      '${_chatPath(reference)}/messages',
      data: {'message': message.trim()},
    );
    final data = _asMap(_unwrap(response.data));
    final rawChat = data['chat'];
    final rawMessage = data['message'];
    return LeadChatBundle(
      chat: rawChat is Map
          ? LeadChatSession.fromJson(Map<String, dynamic>.from(rawChat))
          : null,
      messages: rawMessage is Map
          ? [LeadChatMessage.fromJson(Map<String, dynamic>.from(rawMessage))]
          : const [],
    );
  }

  Future<List<LeadChatMessage>> getMessages({
    required String reference,
    int page = 1,
    int perPage = 30,
  }) async {
    final response = await _apiClient.get(
      '${_chatPath(reference)}/messages',
      queryParameters: {'page': page, 'per_page': perPage},
    );
    final data = _unwrap(response.data);
    final rawMessages = data is List
        ? data
        : data is Map
        ? (data['messages'] ?? data['data'])
        : null;
    if (rawMessages is! List) return const [];
    return rawMessages
        .whereType<Map>()
        .map(
          (message) =>
              LeadChatMessage.fromJson(Map<String, dynamic>.from(message)),
        )
        .toList();
  }

  Future<void> markRead(String reference) async {
    await _apiClient.post('${_chatPath(reference)}/read');
  }

  Future<LeadChatSession?> updateStatus({
    required String reference,
    required String status,
  }) async {
    final response = await _apiClient.patch(
      '${_chatPath(reference)}/status',
      data: {'status': status},
    );
    final data = _asMap(_unwrap(response.data));
    final rawChat = data['chat'] ?? data;
    return rawChat is Map
        ? LeadChatSession.fromJson(Map<String, dynamic>.from(rawChat))
        : null;
  }

  LeadChatBundle _bundle(dynamic raw) {
    final data = _asMap(raw);
    final chatValue = data['chat'] ?? data;
    final rawMessages = data['messages'];
    return LeadChatBundle(
      chat: chatValue is Map
          ? LeadChatSession.fromJson(Map<String, dynamic>.from(chatValue))
          : null,
      messages: rawMessages is List
          ? rawMessages
                .whereType<Map>()
                .map(
                  (message) => LeadChatMessage.fromJson(
                    Map<String, dynamic>.from(message),
                  ),
                )
                .toList()
          : const [],
    );
  }

  String _chatPath(String reference) =>
      '${AppEndPoints.chatsEndPoint}/${Uri.encodeComponent(reference)}';

  dynamic _unwrap(dynamic raw) {
    final root = _asMap(raw);
    return root.containsKey('data') ? root['data'] : raw;
  }

  Map<String, dynamic> _asMap(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return <String, dynamic>{};
  }
}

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
