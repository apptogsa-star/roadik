import '../../domain/entities/notification_models.dart';
import '../../domain/repositories/notification_repository.dart';
import '../notification_api.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  const NotificationRepositoryImpl({required NotificationApi api}) : _api = api;

  final NotificationApi _api;

  @override
  Future<NotificationInbox> getNotifications({
    String filter = 'all',
    int perPage = 50,
  }) => _api.getNotifications(filter: filter, perPage: perPage);

  @override
  Future<NotificationUnreadCount> getUnreadCount() => _api.getUnreadCount();

  @override
  Future<void> markRead(String id) => _api.markRead(id);

  @override
  Future<void> markAllRead() => _api.markAllRead();

  @override
  Future<NotificationPreferences> getPreferences() => _api.getPreferences();

  @override
  Future<NotificationPreferences> updatePreferences(
    NotificationPreferences preferences,
  ) => _api.updatePreferences(preferences);
}
