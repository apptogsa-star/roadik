import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/features/notifications/domain/entities/notification_models.dart';
import 'package:roadik/features/notifications/domain/repositories/notification_repository.dart';
import 'package:roadik/features/notifications/presentation/notification_badge_coordinator.dart';
import 'package:roadik/injection_container.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeNotificationRepository implements NotificationRepository {
  int unreadCalls = 0;
  final Completer<NotificationUnreadCount> completer =
      Completer<NotificationUnreadCount>();

  @override
  Future<NotificationUnreadCount> getUnreadCount() {
    unreadCalls++;
    return completer.future;
  }

  @override
  Future<NotificationInbox> getNotifications({
    String filter = 'all',
    int perPage = 50,
  }) async =>
      const NotificationInbox(available: true);

  @override
  Future<NotificationPreferences> getPreferences() async =>
      const NotificationPreferences(values: {});

  @override
  Future<void> markAllRead() async {}

  @override
  Future<void> markRead(String id) async {}

  @override
  Future<NotificationPreferences> updatePreferences(
    NotificationPreferences preferences,
  ) async =>
      preferences;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
  });

  tearDown(() async {
    await AppPreferences().clearAuthSession();
    NotificationBadgeCoordinator.instance.updateCount(0);
    if (sl.isRegistered<NotificationRepository>()) {
      sl.unregister<NotificationRepository>();
    }
  });

  test('NotificationBadgeCoordinator coalesces concurrent refreshes', () async {
    final fakeRepo = _FakeNotificationRepository();
    sl.registerSingleton<NotificationRepository>(fakeRepo);
    await AppPreferences().setLoggedIn(true);

    final f1 = NotificationBadgeCoordinator.instance.refresh();
    final f2 = NotificationBadgeCoordinator.instance.refresh();
    expect(fakeRepo.unreadCalls, 1);

    fakeRepo.completer.complete(
      const NotificationUnreadCount(available: true, count: 7),
    );
    await Future.wait([f1, f2]);

    expect(NotificationBadgeCoordinator.instance.unreadCount.value, 7);
    expect(fakeRepo.unreadCalls, 1);
  });
}
