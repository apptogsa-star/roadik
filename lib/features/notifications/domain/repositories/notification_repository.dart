import '../entities/notification_models.dart';

abstract class NotificationRepository {
  Future<NotificationInbox> getNotifications({
    String filter = 'all',
    int perPage = 50,
  });

  Future<NotificationUnreadCount> getUnreadCount();
  Future<void> markRead(String id);
  Future<void> markAllRead();
  Future<NotificationPreferences> getPreferences();
  Future<NotificationPreferences> updatePreferences(
    NotificationPreferences preferences,
  );
}
