import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/widgets/roadik_guest_placeholder.dart';
import 'package:roadik/features/notifications/domain/entities/notification_models.dart';
import 'package:roadik/features/notifications/presentation/widgets/notification_filter_pill.dart';
import 'package:roadik/features/notifications/presentation/widgets/notification_list_item_card.dart';
import 'package:roadik/features/notifications/presentation/widgets/notification_list_states.dart';

class NotificationsPageContent extends StatelessWidget {
  const NotificationsPageContent({
    required this.isGuest,
    required this.unreadCount,
    required this.filters,
    required this.selectedFilter,
    required this.isAvailable,
    required this.isLoading,
    required this.notifications,
    required this.filterTitle,
    required this.timeLabel,
    required this.onFilterChanged,
    required this.onPreferences,
    required this.onMarkAllRead,
    required this.onRefresh,
    required this.onNotificationTap,
    required this.onNotificationLongPress,
    super.key,
  });

  final bool isGuest;
  final int unreadCount;
  final List<String> filters;
  final String selectedFilter;
  final bool isAvailable;
  final bool isLoading;
  final List<NotificationEntry> notifications;
  final String Function(String) filterTitle;
  final String Function(DateTime?) timeLabel;
  final ValueChanged<String> onFilterChanged;
  final VoidCallback onPreferences;
  final VoidCallback onMarkAllRead;
  final Future<void> Function() onRefresh;
  final ValueChanged<NotificationEntry> onNotificationTap;
  final ValueChanged<NotificationEntry> onNotificationLongPress;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isGuest) {
      return Scaffold(
        backgroundColor: isDark
            ? const Color(0xFF090A0E)
            : const Color(0xFFF8F9FA),
        appBar: MainAppbar(
          title: AppStringsCatalog07.notifications.tr(context),
          backBtn: true,
          showBottomBorder: true,
        ),
        body: RoadikGuestPlaceholder(
          icon: Icons.notifications_none_rounded,
          title: AppStringsCatalog07.notifications.tr(context),
          message: AppStringsCatalog10.guestNotificationsNotice.tr(context),
        ),
      );
    }

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0C0E12)
          : const Color(0xFFF6F7F9),
      appBar: _NotificationsAppBar(
        unreadCount: unreadCount,
        isDark: isDark,
        onPreferences: onPreferences,
        onMarkAllRead: onMarkAllRead,
        onRefresh: onRefresh,
      ),
      body: Column(
        children: [
          _NotificationFilters(
            filters: filters,
            selectedFilter: selectedFilter,
            isDark: isDark,
            filterTitle: filterTitle,
            onSelected: onFilterChanged,
          ),
          Expanded(
            child: !isAvailable
                ? NotificationsUnavailableState(onRetry: onRefresh)
                : isLoading
                ? const NotificationsLoadingState()
                : notifications.isEmpty
                ? const NotificationsEmptyState()
                : RefreshIndicator(
                    color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                    backgroundColor: isDark
                        ? const Color(0xFF1E222D)
                        : Colors.white,
                    onRefresh: onRefresh,
                    child: ListView.builder(
                      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 20.h),
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      itemCount: notifications.length,
                      itemBuilder: (context, index) {
                        final item = notifications[index];
                        return NotificationListItemCard(
                          item: item,
                          timeLabel: timeLabel(item.createdAt),
                          onTap: () => onNotificationTap(item),
                          onLongPress: () => onNotificationLongPress(item),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _NotificationsAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const _NotificationsAppBar({
    required this.unreadCount,
    required this.isDark,
    required this.onPreferences,
    required this.onMarkAllRead,
    required this.onRefresh,
  });

  final int unreadCount;
  final bool isDark;
  final VoidCallback onPreferences;
  final VoidCallback onMarkAllRead;
  final Future<void> Function() onRefresh;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => MainAppbar(
    backBtn: true,
    showBottomBorder: true,
    mainWidget: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            AppStringsCatalog07.notifications.tr(context),
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
        ),
        if (unreadCount > 0) ...[
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
            decoration: BoxDecoration(
              color: AppColors.roadikRed,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              Localizations.localeOf(context).languageCode == 'ar'
                  ? '$unreadCount جديدة'
                  : '$unreadCount new',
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
        icon: _AppBarActionIcon(isDark: isDark, icon: Icons.settings_outlined),
        tooltip: Localizations.localeOf(context).languageCode == 'ar'
            ? 'إعدادات الإشعارات'
            : 'Notification Settings',
        onPressed: onPreferences,
      ),
      PopupMenuButton<String>(
        icon: _AppBarActionIcon(isDark: isDark, icon: Icons.more_vert_rounded),
        color: isDark ? const Color(0xFF181C26) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
          side: BorderSide(
            color: isDark
                ? const Color(0xFF282E3E)
                : Colors.grey.withValues(alpha: 0.15),
          ),
        ),
        onSelected: (value) {
          if (value == 'read_all') onMarkAllRead();
          if (value == 'refresh') onRefresh();
        },
        itemBuilder: (context) => [
          PopupMenuItem(
            value: 'read_all',
            child: Row(
              children: [
                Icon(
                  Icons.done_all_rounded,
                  size: 18,
                  color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                ),
                SizedBox(width: 10.w),
                Flexible(
                  child: Text(
                    AppStringsCatalog07.markAllAsReadTooltip.tr(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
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
                Flexible(
                  child: Text(
                    Localizations.localeOf(context).languageCode == 'ar'
                        ? 'تحديث القائمة'
                        : 'Refresh list',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      SizedBox(width: 8.w),
    ],
  );
}

class _AppBarActionIcon extends StatelessWidget {
  const _AppBarActionIcon({required this.isDark, required this.icon});

  final bool isDark;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(7.r),
    decoration: BoxDecoration(
      color: isDark ? const Color(0xFF1E222D) : const Color(0xFFEFF1F4),
      shape: BoxShape.circle,
    ),
    child: Icon(
      icon,
      color: isDark ? Colors.white70 : Colors.black87,
      size: 18.sp,
    ),
  );
}

class _NotificationFilters extends StatelessWidget {
  const _NotificationFilters({
    required this.filters,
    required this.selectedFilter,
    required this.isDark,
    required this.filterTitle,
    required this.onSelected,
  });

  final List<String> filters;
  final String selectedFilter;
  final bool isDark;
  final String Function(String) filterTitle;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsets.symmetric(vertical: 10.h),
    decoration: BoxDecoration(
      color: isDark ? const Color(0xFF141720) : Colors.white,
      border: Border(
        bottom: BorderSide(
          color: isDark
              ? const Color(0xFF222632)
              : Colors.grey.withValues(alpha: 0.15),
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
          for (final filter in filters) ...[
            NotificationFilterPill(
              filter: filter,
              label: filterTitle(filter),
              isSelected: selectedFilter == filter,
              onTap: () => onSelected(filter),
            ),
            SizedBox(width: 8.w),
          ],
        ],
      ),
    ),
  );
}
