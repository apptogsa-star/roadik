import 'package:dio/dio.dart';

import '../../../core/constants/end_points.dart';
import '../../../core/network/api_client.dart';
import '../domain/entities/lead_chat_models.dart';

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
