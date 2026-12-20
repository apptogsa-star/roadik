import 'package:roadik/core/utils/media_url_resolver.dart';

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

class PortalReel {
  const PortalReel({
    required this.id,
    required this.title,
    required this.status,
    required this.canPublish,
    required this.canMarkSold,
    this.canEdit = false,
    this.canDelete = false,
    this.canViewStats,
    this.views,
    this.likes,
    this.comments,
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
  final bool? canViewStats;
  final int? views;

  /// Views are locked when the server explicitly denies `view_stats`
  /// (`can_view_stats == false`) or returns `views_count: null`.
  bool get isViewsLocked => canViewStats == false || views == null;
  final int? likes;
  final int? comments;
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
      canViewStats: json['can_view_stats'] is bool
          ? json['can_view_stats'] as bool
          : (actions['can_view_stats'] is bool
                ? actions['can_view_stats'] as bool
                : null),
      views: _number(json['views_count'] ?? json['views']),
      likes: _number(json['likes_count'] ?? json['likes']),
      comments: _number(json['comments_count'] ?? json['comments']),
      saves: _number(json['saves_count'] ?? json['saves']),
      inquiries: _number(
        json['inquiries_count'] ??
            json['leads_count'] ??
            json['messages_count'],
      ),
      publishKind: _string(json['publish_kind']),
      posterUrl: MediaUrlResolver.resolve(
        _string(
          json['poster_url'] ?? json['thumbnail_url'] ?? json['cover_url'],
        ),
      ),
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
    final id =
        _string(json['id']) ??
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

    final rawCreatedAt =
        json['created_at'] ?? json['updated_at'] ?? chat['created_at'];
    final createdAt = rawCreatedAt != null
        ? DateTime.tryParse(rawCreatedAt.toString())
        : null;

    final isVerified =
        buyer['is_verified'] == true ||
        buyer['verified'] == true ||
        json['is_verified'] == true ||
        json['is_authenticated'] == true;

    return PortalLead(
      id: id,
      channel:
          _string(json['channel'] ?? json['type'] ?? json['contact_type']) ??
          'chat',
      status: _string(json['status'] ?? json['state']) ?? 'new',
      reference: _string(
        json['reference'] ?? json['chat_reference'] ?? chat['reference'] ?? id,
      ),
      customerName: customerName,
      contextLabel: _string(
        reel['title'] ??
            reel['name'] ??
            json['context_label'] ??
            json['reel_title'],
      ),
      message: _string(
        json['message'] ??
            json['last_message'] ??
            json['snippet'] ??
            chat['last_message'],
      ),
      phoneUrl: _string(
        contact['phone_url'] ?? json['phone_url'] ?? buyer['phone'],
      ),
      canReplyChat:
          actions['can_reply_chat'] == true || json['can_reply_chat'] == true,
      terminalActions: terminal is List
          ? terminal.map((item) => item.toString()).toList()
          : const [],
      createdAt: createdAt,
      isVerified: isVerified,
      source: _string(
        json['source'] ?? json['from'] ?? (reel.isNotEmpty ? 'reel' : null),
      ),
    );
  }
}
