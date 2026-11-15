import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import '../../../reels/presentation/pages/reels_screen.dart';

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
  final String? actionLabel;

  RoadikNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.type,
    this.isRead = false,
    this.route,
    this.actionLabel,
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
      actionLabel: 'تتبع مسار الونش',
    ),
    RoadikNotificationItem(
      id: '2',
      title: 'خصم حصري 20% لدى شريك الجودة',
      body: 'استفد من خصم أعضاء نادي روديك على صيانة وتكييف السيارات لدى مركز الألمانية هذا الأسبوع.',
      time: 'منذ ساعتين',
      type: NotificationType.partner,
      isRead: false,
      route: AppRoutes.ourPartners,
      actionLabel: 'استكشف العرض',
    ),
    RoadikNotificationItem(
      id: '3',
      title: 'تم تأكيد موعد الصيانة بنجاح',
      body: 'تم تأكيد حجز موعدك لفحص الفرامل وتغيير الزيت غداً الأحد الساعة 2 ظهراً بفرع المعادي.',
      time: 'أمس',
      type: NotificationType.order,
      isRead: true,
      route: AppRoutes.myOrders,
      actionLabel: 'عرض تفاصيل الحجز',
    ),
    RoadikNotificationItem(
      id: '4',
      title: 'ريلز جديد من مركز المحترفين',
      body: 'شاهد فيديو جديد: طريقة الفحص السريع لأعطال الفتيس الأوتوماتيك والبطارية في خطوتين.',
      time: 'منذ يومين',
      type: NotificationType.reel,
      isRead: true,
      route: null,
      actionLabel: 'مشاهدة الريل',
    ),
    RoadikNotificationItem(
      id: '5',
      title: 'تحديث أمان الحساب',
      body: 'تم تسجيل دخول جديد إلى حسابك من جهاز Android. إذا لم تكن أنت، يرجى تغيير كلمة المرور فوراً.',
      time: 'منذ 4 أيام',
      type: NotificationType.system,
      isRead: true,
      route: AppRoutes.settings,
      actionLabel: 'إعدادات الأمان',
    ),
  ];

  List<RoadikNotificationItem> get _filteredNotifications {
    if (_selectedFilter == 'all') return _notifications;
    if (_selectedFilter == 'unread') {
      return _notifications.where((n) => !n.isRead).toList();
    }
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

  int get _unreadCount => _notifications.where((n) => !n.isRead).length;

  void _markAllAsRead() {
    HapticFeedback.mediumImpact();
    setState(() {
      for (final n in _notifications) {
        n.isRead = true;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.done_all_rounded, color: AppColors.roadikYellow, size: 20),
            SizedBox(width: 8),
            Text('تم تحديد جميع الإشعارات كمقروءة'),
          ],
        ),
        backgroundColor: const Color(0xFF1E222D),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _deleteNotification(RoadikNotificationItem item) {
    final actualIndex = _notifications.indexWhere((n) => n.id == item.id);
    if (actualIndex == -1) return;
    final deletedItem = item;
    final deletedIndex = actualIndex;

    setState(() {
      _notifications.removeAt(actualIndex);
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم حذف الإشعار: "${deletedItem.title}"'),
        backgroundColor: const Color(0xFF1E222D),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
        action: SnackBarAction(
          label: 'تراجع',
          textColor: AppColors.roadikYellow,
          onPressed: () {
            setState(() {
              _notifications.insert(deletedIndex.clamp(0, _notifications.length), deletedItem);
            });
          },
        ),
      ),
    );
  }

  void _showItemOptions(BuildContext context, RoadikNotificationItem item) {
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
                  setState(() => item.isRead = !item.isRead);
                },
              ),
              ListTile(
                leading: Icon(Icons.copy_rounded, color: isDark ? Colors.white70 : Colors.black54),
                title: Text(
                  'نسخ نص الإشعار',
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
                      content: const Text('تم نسخ نص الإشعار'),
                      backgroundColor: const Color(0xFF1E222D),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded, color: AppColors.roadikRed),
                title: const Text(
                  'حذف هذا الإشعار',
                  style: TextStyle(
                    color: AppColors.roadikRed,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _deleteNotification(item);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _clearAllNotifications() {
    if (_notifications.isEmpty) return;
    final backup = List<RoadikNotificationItem>.from(_notifications);

    setState(() {
      _notifications.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('تم مسح جميع الإشعارات'),
        backgroundColor: const Color(0xFF1E222D),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
        action: SnackBarAction(
          label: 'تراجع',
          textColor: AppColors.roadikYellow,
          onPressed: () {
            setState(() {
              _notifications.addAll(backup);
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0C0E12) : const Color(0xFFF6F7F9),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF141720) : Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: Container(
            padding: EdgeInsets.all(7.r),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E222D) : const Color(0xFFEFF1F4),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? Icons.chevron_right_rounded
                  : Icons.chevron_left_rounded,
              color: isDark ? Colors.white : Colors.black87,
              size: 20.sp,
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Text(
              'الإشعارات',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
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
              } else if (value == 'clear_all') {
                _confirmClearAllDialog();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'read_all',
                child: Row(
                  children: [
                    const Icon(Icons.done_all_rounded, size: 18, color: AppColors.roadikYellow),
                    SizedBox(width: 10.w),
                    const Text('تحديد الكل كمقروء'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'clear_all',
                child: Row(
                  children: [
                    const Icon(Icons.delete_sweep_rounded, size: 18, color: AppColors.roadikRed),
                    SizedBox(width: 10.w),
                    const Text('مسح كل الإشعارات'),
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
          // 1. Smooth Horizontal Filter Bar (No Overflow Possible!)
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
                  _buildFilterPill('الكل (${_notifications.length})', 'all', isDark),
                  if (_unreadCount > 0) ...[
                    SizedBox(width: 8.w),
                    _buildFilterPill('🔔 غير مقروءة ($_unreadCount)', 'unread', isDark),
                  ],
                  SizedBox(width: 8.w),
                  _buildFilterPill('🚨 الطوارئ والطلبات', 'emergency', isDark),
                  SizedBox(width: 8.w),
                  _buildFilterPill('🏷️ العروض والشركاء', 'offers', isDark),
                  SizedBox(width: 8.w),
                  _buildFilterPill('🎬 ريلز السيارات', 'reels', isDark),
                ],
              ),
            ),
          ),

          // 2. Notifications List
          Expanded(
            child: _filteredNotifications.isEmpty
                ? _buildEmptyState(isDark)
                : ListView.builder(
                    padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 24.h),
                    physics: const BouncingScrollPhysics(),
                    itemCount: _filteredNotifications.length,
                    itemBuilder: (context, index) {
                      final item = _filteredNotifications[index];
                      return Dismissible(
                        key: ValueKey(item.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          margin: EdgeInsets.only(bottom: 12.h),
                          alignment: AlignmentDirectional.centerEnd,
                          padding: EdgeInsets.symmetric(horizontal: 20.w),
                          decoration: BoxDecoration(
                            color: AppColors.roadikRed,
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'حذف',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.sp,
                                ),
                              ),
                              SizedBox(width: 6.w),
                              const Icon(Icons.delete_outline_rounded, color: Colors.white),
                            ],
                          ),
                        ),
                        onDismissed: (_) {
                          _deleteNotification(item);
                        },
                        child: _buildNotificationCard(context, item, isDark),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPill(String label, String key, bool isDark) {
    final isSelected = _selectedFilter == key;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedFilter = key);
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
    RoadikNotificationItem item,
    bool isDark,
  ) {
    final (icon, iconColor, bgGlow) = _getNotificationTheme(item.type);

    return InkWell(
      onTap: () {
        setState(() {
          item.isRead = true;
        });
        _handleNotificationAction(context, item);
      },
      onLongPress: () => _showItemOptions(context, item),
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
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
                // Glowing Indicator Strip on the Edge for Unread
                if (!item.isRead)
                  Container(
                    width: 4.5.w,
                    decoration: const BoxDecoration(
                      color: AppColors.roadikYellow,
                    ),
                  ),

                // Main Content
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(14.r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Row: Icon, Title & Time
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Thematic Circular Badge
                            Container(
                              width: 40.r,
                              height: 40.r,
                              decoration: BoxDecoration(
                                color: bgGlow,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: iconColor.withValues(alpha: 0.35),
                                  width: 1.2,
                                ),
                              ),
                              child: Center(
                                child: FaIcon(icon, color: iconColor, size: 17.sp),
                              ),
                            ),
                            SizedBox(width: 12.w),

                            // Title & Time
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
                                        item.time,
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
                                  SizedBox(height: 5.h),

                                  // Body Text
                                  Text(
                                    item.body,
                                    style: TextStyle(
                                      fontSize: 11.5.sp,
                                      color: isDark
                                          ? Colors.white.withValues(alpha: 0.75)
                                          : const Color(0xFF555B68),
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        // Action Button Pill if available
                        if (item.actionLabel != null) ...[
                          SizedBox(height: 10.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 5.h,
                                ),
                                decoration: BoxDecoration(
                                  color: iconColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(
                                    color: iconColor.withValues(alpha: 0.35),
                                    width: 0.8,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      item.actionLabel!,
                                      style: TextStyle(
                                        fontSize: 10.5.sp,
                                        fontWeight: FontWeight.bold,
                                        color: iconColor,
                                      ),
                                    ),
                                    SizedBox(width: 4.w),
                                    Icon(
                                      Directionality.of(context) == TextDirection.rtl
                                          ? Icons.chevron_left_rounded
                                          : Icons.chevron_right_rounded,
                                      color: iconColor,
                                      size: 14.sp,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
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

  void _handleNotificationAction(BuildContext context, RoadikNotificationItem item) {
    if (item.type == NotificationType.reel) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ReelsScreen()),
      );
      return;
    }
    if (item.route != null) {
      Navigator.pushNamed(context, item.route!);
    }
  }

  (FaIconData, Color, Color) _getNotificationTheme(NotificationType type) {
    switch (type) {
      case NotificationType.emergency:
        return (
          FontAwesomeIcons.truckPickup,
          AppColors.roadikRed,
          AppColors.roadikRed.withValues(alpha: 0.15),
        );
      case NotificationType.order:
        return (
          FontAwesomeIcons.calendarCheck,
          const Color(0xFF00C853),
          const Color(0xFF00C853).withValues(alpha: 0.15),
        );
      case NotificationType.partner:
        return (
          FontAwesomeIcons.tag,
          AppColors.roadikYellow,
          AppColors.roadikYellow.withValues(alpha: 0.15),
        );
      case NotificationType.reel:
        return (
          FontAwesomeIcons.circlePlay,
          const Color(0xFFE040FB),
          const Color(0xFFE040FB).withValues(alpha: 0.15),
        );
      case NotificationType.system:
        return (
          FontAwesomeIcons.shieldHalved,
          const Color(0xFF2979FF),
          const Color(0xFF2979FF).withValues(alpha: 0.15),
        );
    }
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
              'لا توجد إشعارات حالياً',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'ستصلك هنا إشعارات فورية عن حالة طلباتك وعروض وتحديثات المنصة',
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

  void _confirmClearAllDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1E27) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.r)),
        title: Row(
          children: [
            const Icon(Icons.delete_sweep_rounded, color: AppColors.roadikRed),
            SizedBox(width: 8.w),
            const Text('مسح الإشعارات'),
          ],
        ),
        content: const Text('هل ترغب في مسح جميع الإشعارات من قائمتك؟ يمكنك التراجع فوراً بعد الحذف.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.roadikRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _clearAllNotifications();
            },
            child: const Text('مسح الكل'),
          ),
        ],
      ),
    );
  }
}
