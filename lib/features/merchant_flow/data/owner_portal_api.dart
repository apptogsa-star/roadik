import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/constants/end_points.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';

/// Reads the owner's live portal. The portal is chosen from the current user,
/// never from a plan name or a locally selected merchant type.
class OwnerPortalApi {
  OwnerPortalApi({required ApiClient apiClient}) : _client = apiClient;

  final ApiClient _client;
  Future<String> get portalPrefix => _resolvePrefix();

  Future<String> _resolvePrefix() async {
    try {
      final response = await _client.get(AppEndPoints.meEndPoint);
      final data = ApiResponseParser.requireData(
        response,
        parser: (value) => _requiredMap(value),
      );
      final user = data['user'] is Map ? _requiredMap(data['user']) : data;
      return user['has_business_profile'] == true ||
              user['has_business_profile'] == 1 ||
              user['has_business_profile']?.toString() == 'true'
          ? 'business-portal'
          : 'seller-portal';
    } catch (_) {
      return AppPreferences().hasBusinessProfile
          ? 'business-portal'
          : 'seller-portal';
    }
  }

  Future<PortalPage<PortalReel>> getReels({
    int page = 1,
    String? status,
    String? type,
  }) async {
    final response = await _client.get(
      '${await portalPrefix}/reels',
      queryParameters: {
        'page': page,
        if (status != null && status.isNotEmpty && status != 'all')
          'status': status,
        if (type != null && type.isNotEmpty && type != 'all')
          'type': type,
      },
    );
    final meta = ApiResponseParser.envelope(response).meta;
    return ApiResponseParser.requireData(
      response,
      parser: (data) =>
          PortalPage.fromData(data, PortalReel.fromJson, meta: meta),
    );
  }

  Future<PortalPage<PortalLead>> getLeads({
    int page = 1,
    String? status,
    String? source,
    String? channel,
  }) async {
    final response = await _client.get(
      '${await portalPrefix}/leads',
      queryParameters: {
        'page': page,
        if (status != null && status.isNotEmpty && status != 'all') 'status': status,
        if (source != null && source.isNotEmpty && source != 'all') 'source': source,
        if (channel != null && channel.isNotEmpty && channel != 'all') 'channel': channel,
      },
    );
    final meta = ApiResponseParser.envelope(response).meta;
    return ApiResponseParser.requireData(
      response,
      parser: (data) =>
          PortalPage.fromData(data, PortalLead.fromJson, meta: meta),
    );
  }

  Future<PortalLead> getLead(String id) async {
    final response = await _client.get(
      '${await portalPrefix}/leads/${Uri.encodeComponent(id)}',
    );
    return ApiResponseParser.requireData(
      response,
      parser: (data) {
        final map = _requiredMap(data);
        return PortalLead.fromJson(
          _requiredMap(map['lead'] is Map ? map['lead'] : map),
        );
      },
    );
  }

  Future<Map<String, dynamic>> getDashboard() async {
    final response = await _client.get('${await portalPrefix}/dashboard');
    return ApiResponseParser.requireData(
      response,
      parser: (data) => _requiredMap(data),
    );
  }

  Future<PortalAnalytics?> getAnalytics() async {
    if (await portalPrefix != 'business-portal') return null;
    final response = await _client.get('business-portal/analytics');
    return ApiResponseParser.requireData(
      response,
      parser: (data) => PortalAnalytics.fromJson(_requiredMap(data)),
    );
  }

  Future<void> publishReel(PortalReel reel) async {
    if (!reel.canPublish) throw ArgumentError('Publishing is not allowed');
    await _postAction('reels/${Uri.encodeComponent(reel.id)}/publish');
  }

  Future<void> publishCreatedReel(
    String reelId, {
    required bool canPublish,
  }) async {
    if (reelId.trim().isEmpty || !canPublish) {
      throw ArgumentError('Publishing is not allowed');
    }
    await _postAction('reels/${Uri.encodeComponent(reelId)}/publish');
  }

  Future<void> markReelSold(PortalReel reel) async {
    if (!reel.canMarkSold) throw ArgumentError('Marking sold is not allowed');
    await _postAction('reels/${Uri.encodeComponent(reel.id)}/sold');
  }

  Future<void> deleteReel(PortalReel reel) async {
    if (!reel.canDelete) throw ArgumentError('Deleting is not allowed');
    final response = await _client.delete(
      'reels/${Uri.encodeComponent(reel.id)}',
    );
    _requireSuccess(response);
  }

  Future<void> updateLeadStatus(PortalLead lead, String status) async {
    if (!lead.canSetStatus(status)) {
      throw ArgumentError('Lead status is not allowed');
    }
    final response = await _client.patch(
      '${await portalPrefix}/leads/${Uri.encodeComponent(lead.id)}',
      data: {'status': status},
    );
    _requireSuccess(response);
  }

  Future<void> replyToLead(PortalLead lead, String message) async {
    final text = message.trim();
    if (!lead.canReplyChat || text.isEmpty || text.length > 2000) {
      throw ArgumentError('Chat reply is not allowed');
    }
    final response = await _client.post(
      '${await portalPrefix}/leads/${Uri.encodeComponent(lead.id)}/messages',
      data: {'message': text},
    );
    _requireSuccess(response);
  }

  Future<void> markLeadRead(String id) =>
      _postAction('leads/${Uri.encodeComponent(id)}/read');

  Future<void> _postAction(String suffix) async {
    final response = await _client.post('${await portalPrefix}/$suffix');
    _requireSuccess(response);
  }

  void _requireSuccess(dynamic response) {
    final envelope = ApiResponseParser.envelope(response);
    if (!envelope.status) {
      throw ApiException(
        statusCode: response.statusCode,
        message: envelope.message.isEmpty ? 'Request failed' : envelope.message,
        errors: envelope.errors,
        meta: envelope.meta,
      );
    }
  }
}

class PortalPage<T> {
  const PortalPage({
    required this.items,
    required this.hasMore,
    required this.page,
  });

  final List<T> items;
  final bool hasMore;
  final int page;

  factory PortalPage.fromData(
    dynamic data,
    T Function(Map<String, dynamic>) parse, {
    Map<String, dynamic>? meta,
  }) {
    final wrapper = data is List
        ? <String, dynamic>{'data': data}
        : _requiredMap(data);
    final raw =
        wrapper['items'] ??
        wrapper['data'] ??
        wrapper['reels'] ??
        wrapper['leads'] ??
        wrapper['conversations'] ??
        wrapper['chats'] ??
        wrapper['messages'] ??
        wrapper['inquiries'];
    if (raw is! List) {
      if (wrapper.isEmpty) {
        return PortalPage(items: const [], hasMore: false, page: 1);
      }
      throw const FormatException('Expected list in response data');
    }
    final list = raw;
    final page = _number(wrapper['current_page'] ?? meta?['current_page']) ?? 1;
    final lastPage = _number(wrapper['last_page'] ?? meta?['last_page']);
    final hasMore =
        wrapper['has_more'] == true ||
        (lastPage != null && page < lastPage) ||
        wrapper['next_page_url'] != null ||
        meta?['next_page_url'] != null;
    return PortalPage(
      items: list
          .whereType<Map>()
          .map((item) => parse(Map<String, dynamic>.from(item)))
          .toList(),
      hasMore: hasMore,
      page: page,
    );
  }
}

class PortalReel {
  const PortalReel({
    required this.id,
    required this.title,
    required this.status,
    required this.canPublish,
    required this.canMarkSold,
    this.canEdit = false,
    this.canDelete = false,
    this.views,
    this.likes,
    this.saves,
    this.inquiries,
    this.publishKind,
    this.posterUrl,
    this.createdAt,
    this.slug,
  });

  final String id;
  final String title;
  final String status;
  final bool canPublish;
  final bool canMarkSold;
  final bool canEdit;
  final bool canDelete;
  final int? views;
  final int? likes;
  final int? saves;
  final int? inquiries;
  final String? publishKind;
  final String? posterUrl;
  final String? createdAt;
  final String? slug;

  factory PortalReel.fromJson(Map<String, dynamic> json) {
    final id = _string(json['id']) ?? _string(json['slug']);
    if (id == null) throw const FormatException('Portal reel ID is missing');
    final actions = _optionalMap(json['actions']);
    return PortalReel(
      id: id,
      title: _string(json['title']) ?? _string(json['caption']) ?? id,
      status: _string(json['status']) ?? '',
      canPublish: actions['can_publish'] == true,
      canMarkSold: actions['can_mark_sold'] == true,
      canEdit: actions['can_edit'] == true,
      canDelete: actions['can_delete'] == true,
      views: _number(json['views_count'] ?? json['views']),
      likes: _number(json['likes_count'] ?? json['likes']),
      saves: _number(json['saves_count'] ?? json['saves']),
      inquiries: _number(json['inquiries_count'] ?? json['leads_count'] ?? json['messages_count']),
      publishKind: _string(json['publish_kind']),
      posterUrl: _string(json['poster_url'] ?? json['thumbnail_url'] ?? json['cover_url']),
      createdAt: _string(json['created_at'] ?? json['published_at']),
      slug: _string(json['slug']),
    );
  }
}

class PortalLead {
  const PortalLead({
    required this.id,
    required this.channel,
    required this.status,
    this.reference,
    this.customerName,
    this.contextLabel,
    this.message,
    this.phoneUrl,
    this.canReplyChat = false,
    this.terminalActions = const [],
    this.createdAt,
    this.isVerified = false,
    this.source,
  });

  final String id;
  final String channel;
  final String status;
  final String? reference;
  final String? customerName;
  final String? contextLabel;
  final String? message;
  final String? phoneUrl;
  final bool canReplyChat;
  final List<String> terminalActions;
  final DateTime? createdAt;
  final bool isVerified;
  final String? source;

  bool canSetStatus(String value) {
    if (channel == 'chat' && !const {'won', 'lost', 'spam'}.contains(value)) {
      return false;
    }
    return terminalActions.contains(value);
  }

  factory PortalLead.fromJson(Map<String, dynamic> json) {
    final id = _string(json['id']) ??
        _string(json['reference']) ??
        _string(json['lead_id']) ??
        _string(json['code']) ??
        _string(json['uuid']);
    if (id == null) throw const FormatException('Portal lead ID is missing');
    final actions = _optionalMap(json['actions']);
    final buyer = _optionalMap(
      json['buyer'] ??
      json['customer'] ??
      json['counterparty'] ??
      json['sender'] ??
      json['user'] ??
      json['client'] ??
      json['from_user'] ??
      json['contact'],
    );
    final reel = _optionalMap(json['reel'] ?? json['listing']);
    final chat = _optionalMap(json['chat'] ?? json['conversation']);
    final contact = _optionalMap(json['contact']);
    final terminal = actions['terminal_actions'] ?? json['terminal_actions'];

    final String? fullName = () {
      final first = _string(buyer['first_name']);
      final last = _string(buyer['last_name']);
      if (first != null || last != null) {
        final combined = '${first ?? ''} ${last ?? ''}'.trim();
        if (combined.isNotEmpty) return combined;
      }
      return null;
    }();

    final customerName = _string(
      buyer['name'] ??
      buyer['display_name'] ??
      fullName ??
      buyer['username'] ??
      buyer['user_name'] ??
      json['customer_name'] ??
      json['buyer_name'] ??
      json['sender_name'] ??
      json['counterparty_name'] ??
      json['user_name'] ??
      json['client_name'] ??
      json['name'],
    );

    final rawCreatedAt = json['created_at'] ?? json['updated_at'] ?? chat['created_at'];
    final createdAt = rawCreatedAt != null ? DateTime.tryParse(rawCreatedAt.toString()) : null;

    final isVerified = buyer['is_verified'] == true ||
        buyer['verified'] == true ||
        json['is_verified'] == true ||
        json['is_authenticated'] == true;

    return PortalLead(
      id: id,
      channel: _string(json['channel'] ?? json['type'] ?? json['contact_type']) ?? 'chat',
      status: _string(json['status'] ?? json['state']) ?? 'new',
      reference: _string(
        json['reference'] ?? json['chat_reference'] ?? chat['reference'] ?? id,
      ),
      customerName: customerName,
      contextLabel: _string(reel['title'] ?? reel['name'] ?? json['context_label'] ?? json['reel_title']),
      message: _string(json['message'] ?? json['last_message'] ?? json['snippet'] ?? chat['last_message']),
      phoneUrl: _string(contact['phone_url'] ?? json['phone_url'] ?? buyer['phone']),
      canReplyChat: actions['can_reply_chat'] == true || json['can_reply_chat'] == true,
      terminalActions: terminal is List
          ? terminal.map((item) => item.toString()).toList()
          : const [],
      createdAt: createdAt,
      isVerified: isVerified,
      source: _string(json['source'] ?? json['from'] ?? (reel.isNotEmpty ? 'reel' : null)),
    );
  }
}

class PortalAnalytics {
  const PortalAnalytics({
    required this.summary,
    required this.advanced,
    required this.gates,
    required this.usage,
  });

  final Map<String, dynamic> summary;
  final Map<String, dynamic>? advanced;
  final Map<String, dynamic> gates;
  final Map<String, dynamic> usage;

  bool get canSuggestUpgrade =>
      advanced == null &&
      gates['has_live_presence'] == true &&
      gates['has_advanced_dashboard'] == false;

  factory PortalAnalytics.fromJson(Map<String, dynamic> json) =>
      PortalAnalytics(
        summary: _optionalMap(json['summary']),
        advanced: json['advanced_available'] == true && json['advanced'] is Map
            ? _optionalMap(json['advanced'])
            : null,
        gates: _optionalMap(json['gates']),
        usage: _optionalMap(json['usage']),
      );
}

Map<String, dynamic> _requiredMap(dynamic data) {
  if (data is Map) return Map<String, dynamic>.from(data);
  throw const FormatException('Invalid portal response');
}

Map<String, dynamic> _optionalMap(dynamic data) =>
    data is Map ? Map<String, dynamic>.from(data) : const {};

String? _string(dynamic value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

int? _number(dynamic value) =>
    value is int ? value : int.tryParse(value?.toString() ?? '');
