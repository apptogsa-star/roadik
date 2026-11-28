enum SupportTicketCategory {
  billing('billing'),
  account('account'),
  verification('verification'),
  report('report'),
  other('other');

  final String value;
  const SupportTicketCategory(this.value);

  static SupportTicketCategory fromValue(String? value) {
    return SupportTicketCategory.values.firstWhere(
      (category) => category.value == value,
      orElse: () => SupportTicketCategory.other,
    );
  }
}

enum SupportTicketStatus {
  open('open'),
  awaitingAdmin('awaiting_admin'),
  awaitingUser('awaiting_user'),
  resolved('resolved'),
  closed('closed');

  final String value;
  const SupportTicketStatus(this.value);

  static SupportTicketStatus fromValue(String? value) {
    return SupportTicketStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => SupportTicketStatus.open,
    );
  }
}

class SupportTicketMessage {
  final String id;
  final String body;
  final String authorRole;
  final DateTime? createdAt;

  const SupportTicketMessage({
    required this.id,
    required this.body,
    required this.authorRole,
    this.createdAt,
  });

  factory SupportTicketMessage.fromJson(Map<String, dynamic> json) {
    return SupportTicketMessage(
      id: json['id']?.toString() ?? '',
      body:
          (json['body'] ?? json['message'] ?? json['content'])?.toString() ??
          '',
      authorRole: json['author_role']?.toString() ?? 'user',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
    );
  }
}

class SupportTicket {
  final String id;
  final String reference;
  final String category;
  final String? categoryLabel;
  final String subject;
  final String body;
  final String status;
  final String? statusLabel;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool needsAttention;
  final bool canReply;
  final String? preview;
  final Map<String, dynamic>? deepLink;
  final List<SupportTicketMessage> messages;

  const SupportTicket({
    required this.id,
    required this.reference,
    required this.category,
    this.categoryLabel,
    required this.subject,
    required this.body,
    required this.status,
    this.statusLabel,
    this.createdAt,
    this.updatedAt,
    this.needsAttention = false,
    this.canReply = true,
    this.preview,
    this.deepLink,
    this.messages = const [],
  });

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    final rawMessages = json['messages'];
    final deepLink = json['deep_link'];
    return SupportTicket(
      id: json['id']?.toString() ?? json['reference']?.toString() ?? '',
      reference:
          (json['reference'] ?? json['ticket_reference'] ?? json['id'])
              ?.toString() ??
          '',
      category: json['category']?.toString() ?? 'other',
      categoryLabel: json['category_label']?.toString(),
      subject: json['subject']?.toString() ?? '',
      body: (json['body'] ?? json['message'])?.toString() ?? '',
      status: json['status']?.toString() ?? 'open',
      statusLabel: json['status_label']?.toString(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? ''),
      needsAttention: json['needs_attention'] == true,
      canReply: json['can_reply'] != false,
      preview: json['preview']?.toString(),
      deepLink: deepLink is Map ? Map<String, dynamic>.from(deepLink) : null,
      messages: rawMessages is List
          ? rawMessages
                .whereType<Map>()
                .where(
                  (message) =>
                      message['is_internal'] != true &&
                      message['visibility']?.toString() != 'internal',
                )
                .map(
                  (message) => SupportTicketMessage.fromJson(
                    Map<String, dynamic>.from(message),
                  ),
                )
                .toList(growable: false)
          : const [],
    );
  }

  SupportTicketCategory get parsedCategory =>
      SupportTicketCategory.fromValue(category);
  SupportTicketStatus get parsedStatus => SupportTicketStatus.fromValue(status);
}

class SupportTicketList {
  final List<SupportTicket> tickets;
  final int openCount;
  final int awaitingUserCount;
  final List<String> statusFilters;

  const SupportTicketList({
    required this.tickets,
    this.openCount = 0,
    this.awaitingUserCount = 0,
    this.statusFilters = const [],
  });
}
