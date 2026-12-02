import 'package:flutter/foundation.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/features/chat/data/lead_chat_api.dart';
import 'package:roadik/injection_container.dart';

class ChatBadgeCoordinator {
  ChatBadgeCoordinator._();
  static final ChatBadgeCoordinator instance = ChatBadgeCoordinator._();

  final ValueNotifier<int> unreadCount = ValueNotifier<int>(0);
  Future<void>? _refreshInFlight;

  bool get hasUnread => unreadCount.value > 0;

  void updateCount(int count) {
    final sanitized = count < 0 ? 0 : count;
    if (unreadCount.value != sanitized) {
      unreadCount.value = sanitized;
    }
  }

  void increment() {
    unreadCount.value++;
  }

  void decrement() {
    if (unreadCount.value > 0) {
      unreadCount.value--;
    }
  }

  void markAllRead() {
    unreadCount.value = 0;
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
      if (sl.isRegistered<LeadChatApi>()) {
        final api = sl<LeadChatApi>();
        final inbox = await api.getInbox(role: 'buyer');
        final totalUnread =
            inbox.fold<int>(0, (sum, chat) => sum + chat.unreadCount);
        updateCount(totalUnread);
      }
    } catch (_) {
      // Ignored if offline or endpoint unavailable.
    }
  }
}
