import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/config/routes/app_routes.dart';

enum NotificationType {
  emergency,
  order,
  partner,
  reel,
  system,
}

class RoadikNotificationItem {
  final String id;
  final String title;
  final String body;
  final String time;
  final NotificationType type;
  bool isRead;
  final String? route;

  RoadikNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.type,
    this.isRead = false,
    this.route,
  });
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _selectedFilter = 'all';

  final List<RoadikNotificationItem> _notifications = [
    RoadikNotificationItem(
      id: '1',
      title: 'الونش تحرك وفي الطريق إليك',
      body: 'كابتن أحمد (ونش إنقاذ هيدروليك) في طريقه لموقعك بالتجمع الخامس. المسافة المقدرة للوصول 12 دقيقة.',
      time: 'منذ 5 دقائق',
      type: NotificationType.emergency,
      isRead: false,
      route: AppRoutes.chatsList,
    ),
    RoadikNotificationItem(
      id: '2',
      title: 'خصم حصري 20% لدى شريك الجودة',
      body: 'استفد من خصم أعضاء نادي روديك على صيانة وتكييف السيارات لدى مركز الألمانية هذا الأسبوع.',
      time: 'منذ ساعتين',
      type: NotificationType.partner,
      isRead: false,
      route: AppRoutes.ourPartners,
    ),
    RoadikNotificationItem(
      id: '3',
      title: 'تم تأكيد موعد الصيانة بنجاح',
      body: 'تم تأكيد حجز موعدك لفحص الفرامل وتغيير الزيت غداً الأحد الساعة 2 ظهراً بفرع المعادي.',
      time: 'أمس',
      type: NotificationType.order,
      isRead: true,
      route: AppRoutes.myOrders,
    ),
    RoadikNotificationItem(
      id: '4',
      title: 'ريلز جديد من مركز المحترفين',
      body: 'شاهد فيديو جديد: طريقة الفحص السريع لأعطال الفتيس الأوتوماتيك والبطارية في خطوتين.',
      time: 'منذ يومين',
      type: NotificationType.reel,
      isRead: true,
      route: AppRoutes.categoryScreen,
    ),
    RoadikNotificationItem(
      id: '5',
      title: 'تحديث أمان الحساب',
      body: 'تم تسجيل دخول جديد إلى حسابك من جهاز Android. إذا لم تكن أنت، يرجى تغيير كلمة المرور فوراً.',
      time: 'منذ 4 أيام',
      type: NotificationType.system,
      isRead: true,
      route: null,
    ),
  ];

  List<RoadikNotificationItem> get _filteredNotifications {
    if (_selectedFilter == 'all') return _notifications;
    if (_selectedFilter == 'emergency') {
      return _notifications
          .where((n) => n.type == NotificationType.emergency || n.type == NotificationType.order)
          .toList();
    }
    if (_selectedFilter == 'offers') {
      return _notifications.where((n) => n.type == NotificationType.partner).toList();
    }
    if (_selectedFilter == 'reels') {
      return _notifications.where((n) => n.type == NotificationType.reel).toList();
    }
    return _notifications;
  }

  void _markAllAsRead() {
    setState(() {
      for (final n in _notifications) {
        n.isRead = true;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم تحديد جميع الإشعارات كمقروءة'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _clearNotifications() {
    setState(() {
      _notifications.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F1115) : const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF14171F) : Colors.white,
        elevation: 0,
        centerTitle: false,
        title: Text(
          'الإشعارات',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        actions: [
          if (_notifications.any((n) => !n.isRead))
            TextButton.icon(
              onPressed: _markAllAsRead,
              icon: Icon(
                Icons.done_all_rounded,
                size: 16.sp,
                color: AppColors.roadikYellow,
              ),
              label: Text(
                'تحديد كمقروء',
                style: TextStyle(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.roadikYellow,
                ),
              ),
            ),
          if (_notifications.isNotEmpty)
            IconButton(
              tooltip: 'مسح الكل',
              icon: Icon(
                Icons.delete_sweep_outlined,
                size: 20.sp,
                color: Colors.grey,
              ),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: isDark ? const Color(0xFF1A1E27) : Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                    title: const Text('مسح الإشعارات'),
                    content: const Text('هل ترغب في مسح جميع الإشعارات من قائمتك؟'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.roadikRed,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _clearNotifications();
                        },
                        child: const Text('مسح الكل'),
                      ),
                    ],
                  ),
                );
              },
            ),
          SizedBox(width: 4.w),
        ],
      ),
      body: Column(
        children: [
          // Filter Tabs
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            color: isDark ? const Color(0xFF14171F) : Colors.white,
            child: Row(
              children: [
                _buildFilterChip('الكل (${_notifications.length})', 'all', isDark),
                SizedBox(width: 8.w),
                _buildFilterChip('الطلبات والطوارئ', 'emergency', isDark),
                SizedBox(width: 8.w),
                _buildFilterChip('العروض والشركاء', 'offers', isDark),
                SizedBox(width: 8.w),
                _buildFilterChip('الريلز', 'reels', isDark),
              ],
            ),
          ),
          Divider(
            height: 1,
            thickness: 0.5,
            color: isDark ? const Color(0xFF232733) : Colors.grey.withValues(alpha: 0.2),
          ),

          // Notifications List
          Expanded(
            child: _filteredNotifications.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 72.r,
                          height: 72.r,
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1A1E27) : Colors.grey.shade100,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.notifications_none_rounded,
                            size: 36.sp,
                            color: Colors.grey,
                          ),
                        ),
                        SizedBox(height: 14.h),
                        Text(
                          'لا توجد إشعارات حالياً',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          'ستصلك هنا إشعارات فورية عن حالة طلباتك وعروض شركائنا',
                          style: TextStyle(fontSize: 11.5.sp, color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    itemCount: _filteredNotifications.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      thickness: 0.5,
                      indent: 72.w,
                      endIndent: 16.w,
                      color: isDark ? const Color(0xFF1F242F) : Colors.grey.withValues(alpha: 0.18),
                    ),
                    itemBuilder: (context, index) {
                      final item = _filteredNotifications[index];
                      return _buildNotificationTile(context, item, isDark, isRtl);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String key, bool isDark) {
    final isSelected = _selectedFilter == key;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = key),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.roadikYellow
              : (isDark ? const Color(0xFF1E222C) : const Color(0xFFF0F2F5)),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected
                ? AppColors.roadikYellow
                : (isDark ? const Color(0xFF2E3444) : Colors.transparent),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.black87 : (isDark ? Colors.white70 : Colors.black87),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationTile(
    BuildContext context,
    RoadikNotificationItem item,
    bool isDark,
    bool isRtl,
  ) {
    final (icon, iconColor, bgColor) = _getNotificationStyle(item.type);

    return InkWell(
      onTap: () {
        setState(() {
          item.isRead = true;
        });
        if (item.route != null) {
          Navigator.pushNamed(context, item.route!);
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        color: !item.isRead
            ? (isDark
                ? AppColors.roadikYellow.withValues(alpha: 0.04)
                : AppColors.roadikYellow.withValues(alpha: 0.06))
            : Colors.transparent,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thematic Icon Badge
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 46.r,
                  height: 46.r,
                  decoration: BoxDecoration(
                    color: bgColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: iconColor.withValues(alpha: 0.3),
                      width: 1.2,
                    ),
                  ),
                  child: Center(
                    child: Icon(icon, color: iconColor, size: 22.sp),
                  ),
                ),
                if (!item.isRead)
                  Positioned(
                    top: 0,
                    right: isRtl ? null : 0,
                    left: isRtl ? 0 : null,
                    child: Container(
                      width: 10.r,
                      height: 10.r,
                      decoration: BoxDecoration(
                        color: AppColors.roadikRed,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark ? const Color(0xFF0F1115) : Colors.white,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(width: 12.w),

            // Content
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
                            fontSize: 13.sp,
                            fontWeight: !item.isRead ? FontWeight.bold : FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        item.time,
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: !item.isRead ? AppColors.roadikYellow : Colors.grey,
                          fontWeight: !item.isRead ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    item.body,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: isDark ? Colors.white70 : Colors.black54,
                      height: 1.35,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            SizedBox(width: 6.w),
            Icon(
              isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
              color: isDark ? Colors.white24 : Colors.grey.shade400,
              size: 16.sp,
            ),
          ],
        ),
      ),
    );
  }

  (IconData, Color, Color) _getNotificationStyle(NotificationType type) {
    switch (type) {
      case NotificationType.emergency:
        return (
          Icons.emergency_rounded,
          AppColors.roadikRed,
          AppColors.roadikRed.withValues(alpha: 0.14),
        );
      case NotificationType.order:
        return (
          Icons.check_circle_rounded,
          AppColors.success,
          AppColors.success.withValues(alpha: 0.14),
        );
      case NotificationType.partner:
        return (
          Icons.star_rounded,
          AppColors.roadikYellow,
          AppColors.roadikYellow.withValues(alpha: 0.14),
        );
      case NotificationType.reel:
        return (
          Icons.play_circle_fill_rounded,
          Colors.purpleAccent,
          Colors.purpleAccent.withValues(alpha: 0.14),
        );
      case NotificationType.system:
        return (
          Icons.shield_rounded,
          Colors.blueAccent,
          Colors.blueAccent.withValues(alpha: 0.14),
        );
    }
  }
}
