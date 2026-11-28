import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/notifications/domain/entities/notification_models.dart';
import 'package:roadik/features/notifications/domain/repositories/notification_repository.dart';
import 'package:roadik/features/notifications/presentation/notification_badge_coordinator.dart';
import 'package:roadik/features/notifications/presentation/notification_interactions.dart';
import 'package:roadik/features/notifications/presentation/widgets/notifications_page_content.dart';
import 'package:roadik/injection_container.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.repository});

  final NotificationRepository? repository;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _selectedFilter = 'all';
  bool _isLoading = true;
  bool _isAvailable = true;
  int _unreadCount = 0;
  List<NotificationEntry> _notifications = [];
  List<String> _filters = const [
    'all',
    'unread',
    'leads',
    'billing',
    'activity',
    'support',
  ];

  NotificationRepository? get _api {
    if (widget.repository != null) return widget.repository;
    if (sl.isRegistered<NotificationRepository>()) {
      return sl<NotificationRepository>();
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _load(filter: _selectedFilter);
  }

  Future<void> _load({String? filter}) async {
    final api = _api;
    final targetFilter = filter ?? _selectedFilter;
    if (mounted) {
      setState(() {
        _selectedFilter = targetFilter;
        _isLoading = true;
      });
    }

    if (api == null) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isAvailable = true;
        });
      }
      return;
    }

    try {
      final inbox = await api.getNotifications(filter: targetFilter);
      final unread = await api.getUnreadCount();
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isAvailable = inbox.available;
        if (inbox.available) {
          _notifications = List<NotificationEntry>.from(inbox.notifications);
          _unreadCount = unread.available ? unread.count : inbox.unreadCount;
          if (inbox.filters.isNotEmpty) _filters = inbox.filters;
        }
      });
      if (unread.available) {
        NotificationBadgeCoordinator.instance.updateCount(unread.count);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isAvailable = false;
      });
    }
  }

  Future<void> _markRead(NotificationEntry item) async {
    if (item.isRead) return;
    setState(() {
      final index = _notifications.indexWhere((entry) => entry.id == item.id);
      if (index != -1) {
        _notifications[index] = item.copyWith(readAt: DateTime.now());
      }
      if (_unreadCount > 0) _unreadCount--;
    });
    NotificationBadgeCoordinator.instance.decrement();
    try {
      await _api?.markRead(item.id);
    } catch (_) {}
  }

  void _markUnread(NotificationEntry item) {
    setState(() {
      final index = _notifications.indexWhere((entry) => entry.id == item.id);
      if (index != -1) {
        _notifications[index] = NotificationEntry(
          id: item.id,
          notificationType: item.notificationType,
          title: item.title,
          body: item.body,
          createdAt: item.createdAt,
          deepLink: item.deepLink,
          data: item.data,
        );
      }
      _unreadCount++;
    });
    NotificationBadgeCoordinator.instance.updateCount(_unreadCount);
  }

  Future<void> _markAllAsRead() async {
    HapticFeedback.mediumImpact();
    setState(() {
      _notifications = _notifications
          .map((notification) => notification.copyWith(readAt: DateTime.now()))
          .toList();
      _unreadCount = 0;
    });
    NotificationBadgeCoordinator.instance.markAllRead();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.done_all_rounded,
              color: AppColors.roadikYellow,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(AppStringsCatalog07.allNotificationsMarkedRead.tr(context)),
          ],
        ),
        backgroundColor: const Color(0xFF1E222D),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
    try {
      await _api?.markAllRead();
    } catch (_) {}
  }

  void _onNotificationTap(NotificationEntry item) =>
      NotificationInteractions.openNotification(
        context,
        item,
        markRead: _markRead,
      );

  void _onNotificationLongPress(NotificationEntry item) =>
      NotificationInteractions.showItemOptions(
        context,
        item,
        markRead: () => _markRead(item),
        markUnread: () => _markUnread(item),
      );

  void _openPreferences() {
    final api = _api;
    if (api != null) NotificationInteractions.showPreferences(context, api);
  }

  void _selectFilter(String filter) {
    HapticFeedback.selectionClick();
    _load(filter: filter);
  }

  @override
  Widget build(BuildContext context) => NotificationsPageContent(
    isGuest: !AppPreferences().isLoggedIn && widget.repository == null,
    unreadCount: _unreadCount,
    filters: _filters,
    selectedFilter: _selectedFilter,
    isAvailable: _isAvailable,
    isLoading: _isLoading,
    notifications: _notifications,
    filterTitle: NotificationInteractions.filterTitle,
    timeLabel: NotificationInteractions.timeLabel,
    onFilterChanged: _selectFilter,
    onPreferences: _openPreferences,
    onMarkAllRead: _markAllAsRead,
    onRefresh: _load,
    onNotificationTap: _onNotificationTap,
    onNotificationLongPress: _onNotificationLongPress,
  );
}
