class NotificationEntry {
  final String id;
  final String notificationType;
  final String title;
  final String body;
  final DateTime? readAt;
  final DateTime? createdAt;
  final Map<String, dynamic>? deepLink;
  final Map<String, dynamic> data;

  const NotificationEntry({
    required this.id,
    required this.notificationType,
    required this.title,
    required this.body,
    this.readAt,
    this.createdAt,
    this.deepLink,
    this.data = const {},
  });

  bool get isRead => readAt != null;

  factory NotificationEntry.fromJson(Map<String, dynamic> json) {
    final deepLink = json['deep_link'];
    final extra = json['data'];
    return NotificationEntry(
      id: json['id']?.toString() ?? '',
      notificationType: json['notification_type']?.toString() ?? 'system',
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      readAt: DateTime.tryParse(json['read_at']?.toString() ?? ''),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      deepLink: deepLink is Map ? Map<String, dynamic>.from(deepLink) : null,
      data: extra is Map ? Map<String, dynamic>.from(extra) : const {},
    );
  }

  NotificationEntry copyWith({DateTime? readAt}) => NotificationEntry(
    id: id,
    notificationType: notificationType,
    title: title,
    body: body,
    readAt: readAt ?? this.readAt,
    createdAt: createdAt,
    deepLink: deepLink,
    data: data,
  );
}

class NotificationInbox {
  final bool available;
  final List<NotificationEntry> notifications;
  final int unreadCount;
  final List<String> filters;
  final Map<String, String> filterLabels;

  const NotificationInbox({
    required this.available,
    this.notifications = const [],
    this.unreadCount = 0,
    this.filters = const [],
    this.filterLabels = const {},
  });
}

class NotificationUnreadCount {
  final bool available;
  final int count;

  const NotificationUnreadCount({required this.available, required this.count});
}

class NotificationPreferences {
  final Map<String, bool> values;
  final Map<String, dynamic> capabilities;
  final Map<String, dynamic> categories;

  const NotificationPreferences({
    required this.values,
    this.capabilities = const {},
    this.categories = const {},
  });

  bool get hasEmail => capabilities['has_email'] == true;
  bool get hasPhone => capabilities['has_phone'] == true;

  bool get emailChannelAvailable => capabilities['has_email'] != false;
  bool get phoneChannelAvailable => capabilities['has_phone'] != false;
  bool get fcmEnabled => capabilities['fcm_enabled'] != false;
  bool get notificationSoundEnabled =>
      values['notification_sound_enabled'] ?? true;

  bool get leadsWhatsappGatewayAvailable =>
      capabilities['whatsapp_available'] != false &&
      capabilities['whatsapp_leads_available'] != false;

  bool get billingWhatsappGatewayAvailable =>
      capabilities['whatsapp_available'] != false &&
      capabilities['whatsapp_billing_available'] != false;

  bool get leadsWhatsappAvailable =>
      phoneChannelAvailable && leadsWhatsappGatewayAvailable;

  bool get billingWhatsappAvailable =>
      phoneChannelAvailable && billingWhatsappGatewayAvailable;

  String? categoryTitle(String key) {
    final value = categories[key];
    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }
    if (value is Map) {
      final raw = value['title'] ?? value['label'] ?? value['name'];
      final trimmed = raw?.toString().trim();
      return trimmed == null || trimmed.isEmpty ? null : trimmed;
    }
    return null;
  }

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    final rawValues = json['preferences'];
    final rawCapabilities = json['capabilities'];
    final rawCategories = json['categories'];
    return NotificationPreferences(
      values: rawValues is Map
          ? {
              for (final entry in rawValues.entries)
                if (entry.key != 'notification_sound_enabled' ||
                    entry.value is bool)
                  entry.key.toString(): entry.value == true,
            }
          : const {},
      capabilities: rawCapabilities is Map
          ? Map<String, dynamic>.from(rawCapabilities)
          : const {},
      categories: rawCategories is Map
          ? Map<String, dynamic>.from(rawCategories)
          : const {},
    );
  }
}
