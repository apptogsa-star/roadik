import 'package:flutter/foundation.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/features/notifications/domain/repositories/notification_repository.dart';
import 'package:roadik/injection_container.dart';

class NotificationBadgeCoordinator {
  NotificationBadgeCoordinator._();
  static final NotificationBadgeCoordinator instance =
      NotificationBadgeCoordinator._();

  final ValueNotifier<int> unreadCount = ValueNotifier<int>(0);
  Future<void>? _refreshInFlight;

  bool get hasUnread => unreadCount.value > 0;

  void updateCount(int count) {
    final sanitized = count < 0 ? 0 : count;
    if (unreadCount.value != sanitized) {
      unreadCount.value = sanitized;
    }
  }

  void markAllRead() {
    unreadCount.value = 0;
  }

  void decrement() {
    if (unreadCount.value > 0) {
      unreadCount.value--;
    }
  }

  Future<void> refresh() {
    final existing = _refreshInFlight;
    if (existing != null) return existing;

    final future = _refreshInternal();
    _refreshInFlight = future;
    return future.whenComplete(() {
      if (identical(_refreshInFlight, future)) {
        _refreshInFlight = null;
      }
    });
  }

  Future<void> _refreshInternal() async {
    if (!AppPreferences().isLoggedIn) {
      unreadCount.value = 0;
      return;
    }
    try {
      if (sl.isRegistered<NotificationRepository>()) {
        final repository = sl<NotificationRepository>();
        final res = await repository.getUnreadCount();
        if (res.available) {
          updateCount(res.count);
        }
      }
    } catch (_) {
      // Ignored if offline or endpoint unavailable.
    }
  }
}
