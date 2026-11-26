import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/custom_shimmer.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/widgets/roadik_guest_placeholder.dart';
import 'package:roadik/features/notifications/data/models/notification_models.dart';
import 'package:roadik/features/notifications/data/notification_api.dart';
import 'package:roadik/features/notifications/presentation/notification_badge_coordinator.dart';
import 'package:roadik/features/reels/presentation/pages/reels_screen.dart';
import 'package:roadik/injection_container.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.api});

  final NotificationApi? api;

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

  NotificationApi? get _api {
    if (widget.api != null) return widget.api;
    if (sl.isRegistered<NotificationApi>()) return sl<NotificationApi>();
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
          if (inbox.filters.isNotEmpty) {
            _filters = inbox.filters;
          }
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
      final index = _notifications.indexWhere((n) => n.id == item.id);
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

  Future<void> _markAllAsRead() async {
    HapticFeedback.mediumImpact();
    setState(() {
      _notifications = _notifications
          .map((n) => n.copyWith(readAt: DateTime.now()))
          .toList();
      _unreadCount = 0;
    });
    NotificationBadgeCoordinator.instance.markAllRead();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.done_all_rounded, color: AppColors.roadikYellow, size: 20),
            const SizedBox(width: 8),
            Text(AppStrings.allNotificationsMarkedRead.tr(context)),
          ],
        ),
        backgroundColor: const Color(0xFF1E222D),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
        duration: const Duration(seconds: 2),
      ),
    );
    try {
      await _api?.markAllRead();
    } catch (_) {}
  }

  void _handleNotificationTap(NotificationEntry item) {
    _markRead(item);

    final deepLink = item.deepLink;
    final screen = deepLink?['screen']?.toString();
    final params = deepLink?['params'];

    if (screen != null) {
      switch (screen) {
        case 'leads':
        case 'lead_detail':
          Navigator.pushNamed(context, AppRoutes.leads);
          return;
        case 'billing':
        case 'plans':
          Navigator.pushNamed(context, AppRoutes.plansAndPricing);
          return;
        case 'chat':
        case 'chat_detail':
          final ref = params is Map ? params['reference']?.toString() ?? '' : '';
          Navigator.pushNamed(context, AppRoutes.chatDetail, arguments: {'reference': ref});
          return;
        case 'support':
        case 'support_ticket':
          Navigator.pushNamed(context, AppRoutes.supportCenter);
          return;
        case 'reel':
          Navigator.push(context, MaterialPageRoute(builder: (_) => const ReelsScreen()));
          return;
        case 'merchant_reports':
          Navigator.pushNamed(context, AppRoutes.merchantReports);
          return;
      }
    }

    final type = item.notificationType;
    if (type.contains('lead')) {
      Navigator.pushNamed(context, AppRoutes.leads);
    } else if (type.contains('billing') || type.contains('invoice') || type.contains('subscription')) {
      Navigator.pushNamed(context, AppRoutes.plansAndPricing);
    } else if (type.contains('support')) {
      Navigator.pushNamed(context, AppRoutes.supportCenter);
    } else if (type.contains('reel')) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ReelsScreen()));
    }
  }

  void _showItemOptions(BuildContext context, NotificationEntry item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF161A24) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.w,
                height: 4.h,
                margin: EdgeInsets.only(bottom: 16.h),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              ListTile(
                leading: Icon(
                  item.isRead ? Icons.mark_email_unread_rounded : Icons.mark_email_read_rounded,
                  color: AppColors.roadikYellow,
                ),
                title: Text(
                  item.isRead ? 'تحديد كغير مقروء' : 'تحديد كمقروء',
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  if (item.isRead) {
                    setState(() {
                      final idx = _notifications.indexWhere((n) => n.id == item.id);
                      if (idx != -1) {
                        _notifications[idx] = item.copyWith(readAt: null);
                        _unreadCount++;
                      }
                    });
                  } else {
                    _markRead(item);
                  }
                },
              ),
              ListTile(
                leading: Icon(Icons.copy_rounded, color: isDark ? Colors.white70 : Colors.black54),
                title: Text(
                  AppStrings.copyNotificationText.tr(context),
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  Clipboard.setData(ClipboardData(text: '${item.title}\n${item.body}'));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(AppStrings.notificationTextCopied.tr(context)),
                      backgroundColor: const Color(0xFF1E222D),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openPreferencesSheet(BuildContext context) {
    final api = _api;
    if (api == null) return;
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _NotificationPreferencesSheet(api: api),
    );
  }

  String _filterTitle(String key) {
    switch (key) {
      case 'all':
        return 'الكل';
      case 'unread':
        return 'غير مقروءة';
      case 'leads':
        return 'العملاء المحتملون';
      case 'billing':
        return 'الفوترة';
      case 'activity':
        return 'النشاطات';
      case 'support':
        return 'الدعم الفني';
      case 'emergency':
        return 'الطوارئ';
      default:
        return key;
    }
  }

  (IconData, Color, Color) _getNotificationTheme(String notificationType) {
    if (notificationType.contains('lead')) {
      return (
        Icons.group_outlined,
        const Color(0xFF29B6F6),
        const Color(0xFF29B6F6).withValues(alpha: 0.15),
      );
    }
    if (notificationType.contains('billing') ||
        notificationType.contains('invoice') ||
        notificationType.contains('subscription')) {
      return (
        Icons.receipt_long_rounded,
        AppColors.roadikYellow,
        AppColors.roadikYellow.withValues(alpha: 0.15),
      );
    }
    if (notificationType.contains('support')) {
      return (
        Icons.support_agent_rounded,
        const Color(0xFFAB47BC),
        const Color(0xFFAB47BC).withValues(alpha: 0.15),
      );
    }
    if (notificationType.contains('emergency')) {
      return (
        Icons.local_shipping_rounded,
        AppColors.roadikRed,
        AppColors.roadikRed.withValues(alpha: 0.15),
      );
    }
    if (notificationType.contains('reel')) {
      return (
        Icons.play_circle_fill_rounded,
        const Color(0xFFE040FB),
        const Color(0xFFE040FB).withValues(alpha: 0.15),
      );
    }
    return (
      Icons.notifications_rounded,
      const Color(0xFF2979FF),
      const Color(0xFF2979FF).withValues(alpha: 0.15),
    );
  }

  String _formatTime(DateTime? dt) {
    if (dt == null) return '';
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    if (diff.inDays == 1) return 'أمس';
    if (diff.inDays < 7) return 'منذ ${diff.inDays} أيام';
    return '${dt.year}/${dt.month}/${dt.day}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!AppPreferences().isLoggedIn && widget.api == null) {
      return Scaffold(
        backgroundColor: isDark ? const Color(0xFF090A0E) : const Color(0xFFF8F9FA),
        appBar: MainAppbar(
          title: AppStrings.notifications.tr(context),
          backBtn: true,
          showBottomBorder: true,
        ),
        body: RoadikGuestPlaceholder(
          icon: Icons.notifications_none_rounded,
          title: AppStrings.notifications.tr(context),
          message: AppStrings.guestNotificationsNotice.tr(context),
        ),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0C0E12) : const Color(0xFFF6F7F9),
      appBar: MainAppbar(
        backBtn: true,
        showBottomBorder: true,
        mainWidget: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                AppStrings.notifications.tr(context),
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ),
            if (_unreadCount > 0) ...[
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: AppColors.roadikRed,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  '$_unreadCount جديدة',
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          IconButton(
            key: const Key('notification_preferences_btn'),
            icon: Container(
              padding: EdgeInsets.all(7.r),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E222D) : const Color(0xFFEFF1F4),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.tune_rounded,
                color: isDark ? Colors.white70 : Colors.black87,
                size: 18.sp,
              ),
            ),
            tooltip: 'تفضيلات الإشعارات',
            onPressed: () => _openPreferencesSheet(context),
          ),
          PopupMenuButton<String>(
            icon: Container(
              padding: EdgeInsets.all(7.r),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E222D) : const Color(0xFFEFF1F4),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.more_vert_rounded,
                color: isDark ? Colors.white70 : Colors.black87,
                size: 18.sp,
              ),
            ),
            color: isDark ? const Color(0xFF181C26) : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14.r),
              side: BorderSide(
                color: isDark ? const Color(0xFF282E3E) : Colors.grey.withValues(alpha: 0.15),
              ),
            ),
            onSelected: (value) {
              if (value == 'read_all') {
                _markAllAsRead();
              } else if (value == 'refresh') {
                _load();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'read_all',
                child: Row(
                  children: [
                    const Icon(Icons.done_all_rounded, size: 18, color: AppColors.roadikYellow),
                    SizedBox(width: 10.w),
                    Text(AppStrings.markAllAsReadTooltip.tr(context)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'refresh',
                child: Row(
                  children: [
                    Icon(
                      Icons.refresh_rounded,
                      size: 18,
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                    SizedBox(width: 10.w),
                    const Text('تحديث القائمة'),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(width: 8.w),
        ],
      ),
      body: Column(
        children: [
          // Filter pills bar
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 10.h),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF141720) : Colors.white,
              border: Border(
                bottom: BorderSide(
                  color: isDark ? const Color(0xFF222632) : Colors.grey.withValues(alpha: 0.15),
                  width: 0.8,
                ),
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  for (final key in _filters) ...[
                    _buildFilterPill(key, isDark),
                    SizedBox(width: 8.w),
                  ],
                ],
              ),
            ),
          ),

          // Notification Body
          Expanded(
            child: !_isAvailable
                ? _buildUnavailableState(context, isDark)
                : _isLoading
                    ? _buildShimmerLoading(isDark)
                    : _notifications.isEmpty
                        ? _buildEmptyState(isDark)
                        : RefreshIndicator(
                            color: AppColors.roadikYellow,
                            backgroundColor: isDark ? const Color(0xFF1E222D) : Colors.white,
                            onRefresh: () => _load(),
                            child: ListView.builder(
                              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 20.h),
                              physics: const BouncingScrollPhysics(
                                parent: AlwaysScrollableScrollPhysics(),
                              ),
                              itemCount: _notifications.length,
                              itemBuilder: (context, index) {
                                final item = _notifications[index];
                                return _buildNotificationCard(context, item, isDark);
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPill(String key, bool isDark) {
    final isSelected = _selectedFilter == key;
    final label = _filterTitle(key);

    return GestureDetector(
      key: Key('notification_filter_$key'),
      onTap: () {
        HapticFeedback.selectionClick();
        _load(filter: key);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.roadikYellow
              : (isDark ? const Color(0xFF1E222D) : const Color(0xFFF0F2F5)),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected
                ? AppColors.roadikYellow
                : (isDark ? const Color(0xFF2C3242) : Colors.transparent),
            width: 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.roadikYellow.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5.sp,
            fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
            color: isSelected ? Colors.black : (isDark ? Colors.white70 : Colors.black87),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationCard(
    BuildContext context,
    NotificationEntry item,
    bool isDark,
  ) {
    final (icon, iconColor, bgGlow) = _getNotificationTheme(item.notificationType);

    return InkWell(
      onTap: () => _handleNotificationTap(item),
      onLongPress: () => _showItemOptions(context, item),
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        decoration: BoxDecoration(
          color: isDark
              ? (item.isRead ? const Color(0xFF141720) : const Color(0xFF191D28))
              : (item.isRead ? Colors.white : const Color(0xFFFFFDF5)),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: !item.isRead
                ? AppColors.roadikYellow.withValues(alpha: 0.4)
                : (isDark ? const Color(0xFF202532) : Colors.grey.withValues(alpha: 0.15)),
            width: !item.isRead ? 1.2 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!item.isRead)
                  Container(
                    width: 4.5.w,
                    decoration: const BoxDecoration(
                      color: AppColors.roadikYellow,
                    ),
                  ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 38.r,
                          height: 38.r,
                          decoration: BoxDecoration(
                            color: bgGlow,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: iconColor.withValues(alpha: 0.35),
                              width: 1.2,
                            ),
                          ),
                          child: Center(
                            child: Icon(icon, color: iconColor, size: 19.sp),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: TextStyle(
                                        fontSize: 13.5.sp,
                                        fontWeight: !item.isRead
                                            ? FontWeight.w900
                                            : FontWeight.w700,
                                        color: isDark ? Colors.white : Colors.black87,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    _formatTime(item.createdAt),
                                    style: TextStyle(
                                      fontSize: 10.sp,
                                      color: !item.isRead
                                          ? AppColors.roadikYellow
                                          : Colors.grey,
                                      fontWeight: !item.isRead
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                item.body,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.75)
                                      : const Color(0xFF555B68),
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerLoading(bool isDark) {
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 20.h),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Container(
          margin: EdgeInsets.only(bottom: 8.h),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF141720) : Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: isDark ? const Color(0xFF202532) : Colors.grey.withValues(alpha: 0.15),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomShimmer.circular(radius: 20.r),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomShimmer.rectangular(height: 14.h, width: 140.w),
                        CustomShimmer.rectangular(height: 10.h, width: 50.w),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    CustomShimmer.rectangular(height: 12.h, width: double.infinity),
                    SizedBox(height: 6.h),
                    CustomShimmer.rectangular(height: 12.h, width: 200.w),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUnavailableState(BuildContext context, bool isDark) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(28.r),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80.r,
              height: 80.r,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF161A24) : Colors.grey.shade100,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? const Color(0xFF272D3D) : Colors.grey.shade300,
                ),
              ),
              child: Center(
                child: Icon(
                  Icons.cloud_off_rounded,
                  size: 34.sp,
                  color: AppColors.roadikRed,
                ),
              ),
            ),
            SizedBox(height: 18.h),
            Text(
              AppStrings.notificationsUnavailable.tr(context),
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              'تعذر الاتصال بخدمة الإشعارات مؤقتاً، يرجى المحاولة لاحقاً',
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.roadikYellow,
                side: const BorderSide(color: AppColors.roadikYellow),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
              ),
              onPressed: () => _load(),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(28.r),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80.r,
              height: 80.r,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF161A24) : Colors.grey.shade100,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? const Color(0xFF272D3D) : Colors.grey.shade300,
                ),
              ),
              child: Center(
                child: FaIcon(
                  FontAwesomeIcons.bellSlash,
                  size: 32.sp,
                  color: Colors.grey,
                ),
              ),
            ),
            SizedBox(height: 18.h),
            Text(
              AppStrings.noNotificationsCurrently.tr(context),
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              AppStrings.noNotificationsSubtitle.tr(context),
              style: TextStyle(
                fontSize: 11.5.sp,
                color: Colors.grey,
                height: 1.3,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationPreferencesSheet extends StatefulWidget {
  const _NotificationPreferencesSheet({required this.api});

  final NotificationApi api;

  @override
  State<_NotificationPreferencesSheet> createState() =>
      _NotificationPreferencesSheetState();
}

class _NotificationPreferencesSheetState
    extends State<_NotificationPreferencesSheet> {
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;
  Map<String, bool> _values = {
    'notify_leads_in_app': true,
    'notify_leads_email': true,
    'notify_leads_whatsapp': true,
    'notify_leads_live_alert': true,
    'notify_leads_push': true,
    'notify_billing_in_app': true,
    'notify_billing_email': true,
    'notify_billing_whatsapp': true,
  };
  Map<String, dynamic> _capabilities = {};
  Map<String, dynamic> _categories = {};

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final prefs = await widget.api.getPreferences();
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _values = Map<String, bool>.from(prefs.values);
        _capabilities = Map<String, dynamic>.from(prefs.capabilities);
        _categories = Map<String, dynamic>.from(prefs.categories);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _savePreferences() async {
    setState(() => _isSaving = true);
    try {
      final updated = NotificationPreferences(
        values: _values,
        capabilities: _capabilities,
        categories: _categories,
      );
      await widget.api.updatePreferences(updated);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: AppColors.roadikYellow, size: 20),
              SizedBox(width: 8),
              Text('تم حفظ تفضيلات قنوات الإشعارات بنجاح'),
            ],
          ),
          backgroundColor: const Color(0xFF1E222D),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('فشل حفظ التفضيلات: $e'),
          backgroundColor: AppColors.roadikRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141720) : Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        border: Border.all(
          color: isDark ? const Color(0xFF262C3A) : Colors.grey.withValues(alpha: 0.15),
        ),
      ),
      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 24.h + MediaQuery.of(context).padding.bottom),
      child: _isLoading
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44.w,
                  height: 4.h,
                  margin: EdgeInsets.only(bottom: 20.h),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
                SizedBox(height: 20.h),
                const CircularProgressIndicator(color: AppColors.roadikYellow),
                SizedBox(height: 20.h),
                Text(
                  'جاري تحميل تفضيلات القنوات...',
                  style: TextStyle(color: Colors.grey, fontSize: 13.sp),
                ),
                SizedBox(height: 20.h),
              ],
            )
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44.w,
                      height: 4.h,
                      margin: EdgeInsets.only(bottom: 16.h),
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          color: AppColors.roadikYellow.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: const Icon(
                          Icons.tune_rounded,
                          color: AppColors.roadikYellow,
                          size: 20,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Text(
                          'تفضيلات قنوات الإشعارات',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),
                  if (_errorMessage != null) ...[
                    Container(
                      padding: EdgeInsets.all(12.r),
                      margin: EdgeInsets.only(bottom: 14.h),
                      decoration: BoxDecoration(
                        color: AppColors.roadikRed.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: AppColors.roadikRed.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline_rounded, color: AppColors.roadikRed, size: 20),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                color: AppColors.roadikRed,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Section 1: Leads Channels
                  _buildSectionCard(
                    title: 'تنبيهات العملاء المحتملين (Leads & CRM)',
                    icon: Icons.groups_rounded,
                    iconColor: const Color(0xFF29B6F6),
                    isDark: isDark,
                    children: [
                      _buildSwitchTile(
                        title: 'إشعارات داخل التطبيق',
                        keyName: 'notify_leads_in_app',
                        isDark: isDark,
                      ),
                      _buildSwitchTile(
                        title: 'تنبيه مباشر فوري (Live Alert)',
                        keyName: 'notify_leads_live_alert',
                        isDark: isDark,
                      ),
                      _buildSwitchTile(
                        title: 'إشعارات الهاتف (Push)',
                        keyName: 'notify_leads_push',
                        isDark: isDark,
                      ),
                      _buildSwitchTile(
                        title: 'رسائل البريد الإلكتروني',
                        keyName: 'notify_leads_email',
                        isDark: isDark,
                      ),
                      _buildSwitchTile(
                        title: 'رسائل واتساب',
                        keyName: 'notify_leads_whatsapp',
                        isDark: isDark,
                      ),
                    ],
                  ),

                  SizedBox(height: 16.h),

                  // Section 2: Billing Channels
                  _buildSectionCard(
                    title: 'تنبيهات الفوترة والاشتراكات (Billing)',
                    icon: Icons.receipt_long_rounded,
                    iconColor: AppColors.roadikYellow,
                    isDark: isDark,
                    children: [
                      _buildSwitchTile(
                        title: 'إشعارات داخل التطبيق',
                        keyName: 'notify_billing_in_app',
                        isDark: isDark,
                      ),
                      _buildSwitchTile(
                        title: 'فواتير بالبريد الإلكتروني',
                        keyName: 'notify_billing_email',
                        isDark: isDark,
                      ),
                      _buildSwitchTile(
                        title: 'تنبيهات واتساب للفوترة',
                        keyName: 'notify_billing_whatsapp',
                        isDark: isDark,
                      ),
                    ],
                  ),

                  SizedBox(height: 24.h),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 48.h,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.roadikYellow,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        elevation: 0,
                      ),
                      onPressed: _isSaving ? null : _savePreferences,
                      child: _isSaving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.black,
                              ),
                            )
                          : Text(
                              'حفظ التفضيلات',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required bool isDark,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B1F2A) : const Color(0xFFF9FAFC),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isDark ? const Color(0xFF2B3242) : Colors.grey.withValues(alpha: 0.15),
        ),
      ),
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 14.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 18.sp),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          Divider(
            color: isDark ? const Color(0xFF2A3140) : Colors.grey.withValues(alpha: 0.15),
            height: 18.h,
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String keyName,
    required bool isDark,
  }) {
    final value = _values[keyName] ?? false;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
          Switch.adaptive(
            value: value,
            activeThumbColor: AppColors.roadikYellow,
            activeTrackColor: AppColors.roadikYellow.withValues(alpha: 0.4),
            onChanged: (val) {
              setState(() {
                _values[keyName] = val;
              });
            },
          ),
        ],
      ),
    );
  }
}
