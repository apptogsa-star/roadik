class NotificationModel {
  final String id;
  final String toUserId;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;

  const NotificationModel({
    required this.id,
    required this.toUserId,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.isRead,
  });

  // factory NotificationModel.fromSnapshot...
  // Map<String, dynamic> toJson()...
}
