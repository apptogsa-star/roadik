import 'package:roadik/core/constants/end_points.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_envelope.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import '../domain/entities/support_ticket.dart';

class SupportApi {
  const SupportApi({required ApiClient apiClient}) : _client = apiClient;

  final ApiClient _client;

  Future<List<String>> getCategories() async {
    final response = await _client.get(AppEndPoints.supportCategoriesEndPoint);
    final envelope = ApiResponseParser.envelope(response);
    _ensureSuccess(
      envelope,
      response.statusCode,
      'Failed to load support categories',
    );

    final data = _asMap(envelope.data);
    final raw = envelope.data is List
        ? envelope.data
        : (data['categories'] ?? data['topics'] ?? data['data']);
    const allowed = {'billing', 'account', 'verification', 'report', 'other'};
    if (raw is Map) {
      return raw.keys
          .map((key) => key.toString())
          .where(allowed.contains)
          .toList();
    }
    if (raw is! List) return const [];

    return raw
        .map(_categoryCode)
        .whereType<String>()
        .where(allowed.contains)
        .toSet()
        .toList();
  }

  Future<SupportTicketList> getTickets({
    String? status,
    String? category,
    int perPage = 20,
  }) async {
    final query = <String, dynamic>{
      'per_page': perPage.clamp(1, 50),
      if (status != null && status.isNotEmpty) 'status': status,
      if (category != null && category.isNotEmpty) 'category': category,
    };

    final response = await _client.get(
      AppEndPoints.supportTicketsEndPoint,
      queryParameters: query,
    );
    final envelope = ApiResponseParser.envelope(response);
    _ensureSuccess(
      envelope,
      response.statusCode,
      'Failed to load support tickets',
    );

    final data = _asMap(envelope.data);
    final rawItems = envelope.data is List
        ? envelope.data
        : (data['tickets'] ?? data['data'] ?? data['items']);
    final tickets = rawItems is List
        ? rawItems
              .whereType<Map>()
              .map(
                (item) =>
                    SupportTicket.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList(growable: false)
        : const <SupportTicket>[];

    final meta = envelope.meta ?? _asMap(data['meta']);
    final summary = _asMap(meta['summary']);
    final rawFilters = meta['filters'];
    return SupportTicketList(
      tickets: tickets,
      openCount: _intValue(summary['open']),
      awaitingUserCount: _intValue(summary['awaiting_user']),
      statusFilters: rawFilters is List
          ? rawFilters.map(_categoryCode).whereType<String>().toList()
          : const [],
    );
  }

  Future<SupportTicket> getTicket(String reference) async {
    final response = await _client.get(
      '${AppEndPoints.supportTicketsEndPoint}/${Uri.encodeComponent(reference)}',
    );
    final envelope = ApiResponseParser.envelope(response);
    _ensureSuccess(
      envelope,
      response.statusCode,
      'Failed to load support ticket',
    );
    final data = _asMap(envelope.data);
    final ticket = data['ticket'] ?? envelope.data;
    if (ticket is! Map) {
      throw const FormatException('Invalid support ticket response');
    }
    return SupportTicket.fromJson(Map<String, dynamic>.from(ticket));
  }

  Future<SupportTicket> createTicket({
    required String category,
    required String subject,
    required String body,
  }) async {
    final normalizedSubject = subject.trim();
    final normalizedBody = body.trim();
    final response = await _client.post(
      AppEndPoints.supportTicketsEndPoint,
      data: {
        'category': category.trim(),
        'subject': normalizedSubject,
        'body': normalizedBody,
      },
    );
    final envelope = ApiResponseParser.envelope(response);
    _ensureSuccess(
      envelope,
      response.statusCode,
      'Failed to create support ticket',
    );
    final data = _asMap(envelope.data);
    final ticket = data['ticket'] ?? envelope.data;
    if (ticket is! Map) {
      throw const FormatException('Invalid support ticket response');
    }
    return SupportTicket.fromJson(Map<String, dynamic>.from(ticket));
  }

  Future<SupportTicket> replyToTicket({
    required String reference,
    required String body,
  }) async {
    // support.md documents the reply route but not its JSON schema. This uses
    // the same `body` field as ticket creation and should be confirmed by the API owner.
    final response = await _client.post(
      '${AppEndPoints.supportTicketsEndPoint}/${Uri.encodeComponent(reference)}/replies',
      data: {'body': body.trim()},
    );
    final envelope = ApiResponseParser.envelope(response);
    _ensureSuccess(
      envelope,
      response.statusCode,
      'Failed to reply to support ticket',
    );
    final data = _asMap(envelope.data);
    final ticket = data['ticket'] ?? data['data'] ?? envelope.data;
    if (ticket is Map &&
        (ticket.containsKey('reference') || ticket.containsKey('messages'))) {
      return SupportTicket.fromJson(Map<String, dynamic>.from(ticket));
    }
    return getTicket(reference);
  }

  void _ensureSuccess(
    ApiEnvelope<dynamic> envelope,
    int? statusCode,
    String fallback,
  ) {
    if (envelope.status) return;
    throw ApiException(
      statusCode: statusCode,
      message: envelope.message.isNotEmpty ? envelope.message : fallback,
      errors: envelope.errors,
      meta: envelope.meta,
    );
  }

  static String? _categoryCode(dynamic raw) {
    if (raw is Map) {
      raw =
          raw['value'] ??
          raw['slug'] ??
          raw['code'] ??
          raw['key'] ??
          raw['category'] ??
          raw['id'];
    }
    final value = raw?.toString();
    if (value == null || value.isEmpty) return null;
    return value;
  }

  static Map<String, dynamic> _asMap(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

  static int _intValue(dynamic value) =>
      value is int ? value : int.tryParse(value?.toString() ?? '') ?? 0;
}
