import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/notifications/presentation/notification_permission_prompt.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/features/notifications/domain/entities/notification_models.dart';
import 'package:roadik/features/notifications/domain/repositories/notification_repository.dart';
import 'package:roadik/features/notifications/presentation/notification_badge_coordinator.dart';
import 'package:roadik/features/notifications/presentation/notification_interactions.dart';
import 'package:roadik/features/notifications/presentation/widgets/notifications_page_content.dart';
import 'package:roadik/injection_container.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    this.repository,
    this.openPreferencesInitially = false,
  });

  final NotificationRepository? repository;
  final bool openPreferencesInitially;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with WidgetsBindingObserver {
  String _selectedFilter = 'all';
  bool _isLoading = true;
  bool _isAvailable = true;
  bool _unauthorized = false;
  bool _notificationsDenied = false;
  int _unreadCount = 0;
  List<NotificationEntry> _notifications = [];
  List<String> _filters = const [
    'all',
    'unread',
    'leads',
    'billing',
    'activity',
    'support',
    'marketing',
  ];
  Map<String, String> _filterLabels = const {};

  bool get _isGuest =>
      _unauthorized || (!AppPreferences().isLoggedIn && widget.repository == null);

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
    WidgetsBinding.instance.addObserver(this);
    if (_isGuest) {
      _isLoading = false;
    } else {
      _load(filter: _selectedFilter);
      _checkNotificationPermission();
      if (widget.openPreferencesInitially) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _openPreferences();
        });
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_isGuest) {
      _checkNotificationPermission();
    }
  }

  Future<void> _checkNotificationPermission() async {
    final denied = await NotificationPermissionPrompt.isPermissionDenied();
    if (!mounted || _notificationsDenied == denied) return;
    setState(() => _notificationsDenied = denied);
  }

  Future<void> _onEnableNotificationsTap() async {
    await NotificationPermissionPrompt.ensureOrPrompt(
      context,
      userInitiated: true,
    );
    if (mounted) await _checkNotificationPermission();
  }

  Future<void> _load({String? filter}) async {
    if (_isGuest) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      return;
    }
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
          if (inbox.filters.isNotEmpty) {
            _filters = inbox.filters;
            _filterLabels = inbox.filterLabels;
          }
        }
      });
      if (unread.available) {
        NotificationBadgeCoordinator.instance.updateCount(unread.count);
      }
    } catch (error) {
      if (!mounted) return;
      final is401 =
          (error is DioException && error.response?.statusCode == 401) ||
          (error is ApiException && error.statusCode == 401);
      setState(() {
        _isLoading = false;
        if (is401) {
          _unauthorized = true;
        } else {
          _isAvailable = false;
        }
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
    setState(() {
      _notifications = _notifications
          .map((notification) => notification.copyWith(readAt: DateTime.now()))
          .toList();
      _unreadCount = 0;
    });
    NotificationBadgeCoordinator.instance.markAllRead();
    AppToast.showSuccess(
      context,
      AppStringsCatalog07.allNotificationsMarkedRead.tr(context),
      duration: const Duration(seconds: 2),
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
    if (_isGuest) return;
    final api = _api;
    if (api != null) NotificationInteractions.showPreferences(context, api);
  }

  void _selectFilter(String filter) {
    _load(filter: filter);
  }

  @override
  Widget build(BuildContext context) => NotificationsPageContent(
    isGuest: _isGuest,
    unreadCount: _unreadCount,
    filters: _filters,
    selectedFilter: _selectedFilter,
    isAvailable: _isAvailable,
    isLoading: _isLoading,
    notifications: _notifications,
    filterTitle: (key) => NotificationInteractions.filterTitle(
      key,
      isAr: Localizations.localeOf(context).languageCode == 'ar',
      serverLabels: _filterLabels,
    ),
    timeLabel: (dateTime) => NotificationInteractions.timeLabel(
      dateTime,
      isAr: Localizations.localeOf(context).languageCode == 'ar',
    ),
    onFilterChanged: _selectFilter,
    onPreferences: _openPreferences,
    onMarkAllRead: _markAllAsRead,
    onRefresh: _load,
    onNotificationTap: _onNotificationTap,
    onNotificationLongPress: _onNotificationLongPress,
    showPermissionBanner: _notificationsDenied,
    onEnableNotificationsTap: _onEnableNotificationsTap,
  );
}
