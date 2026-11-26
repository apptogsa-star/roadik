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

  const NotificationInbox({
    required this.available,
    this.notifications = const [],
    this.unreadCount = 0,
    this.filters = const [],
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

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    final rawValues = json['preferences'];
    final rawCapabilities = json['capabilities'];
    final rawCategories = json['categories'];
    return NotificationPreferences(
      values: rawValues is Map
          ? rawValues.map(
              (key, value) => MapEntry(key.toString(), value == true),
            )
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
