import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/widgets/roadik_guest_placeholder.dart';
import 'package:roadik/core/widgets/custom_shimmer.dart';
import 'package:roadik/features/chat/data/lead_chat_api.dart';
import 'package:roadik/injection_container.dart';
import 'chat_screen.dart';

class ChatsListScreen extends StatefulWidget {
  const ChatsListScreen({super.key});

  @override
  State<ChatsListScreen> createState() => _ChatsListScreenState();
}

class _ChatsListScreenState extends State<ChatsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final LeadChatApi _chatApi = sl<LeadChatApi>();
  List<LeadChatSession> _chats = const [];
  String _searchQuery = '';
  String? _error;
  bool _loading = true;

  List<LeadChatSession> get _filteredChats {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return _chats;
    return _chats.where((chat) {
      return chat.counterpartyName.toLowerCase().contains(query) ||
          chat.contextLabel.toLowerCase().contains(query) ||
          chat.lastMessage.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInbox();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInbox() async {
    if (!AppPreferences().isLoggedIn) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final chats = await _chatApi.getInbox(role: 'buyer');
      if (!mounted) return;
      setState(() {
        _chats = chats;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _errorMessage(error);
        _loading = false;
      });
    }
  }

  void _openChat(String reference) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ChatScreen(reference: reference)),
    );
  }

  String _errorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
      return AppStrings.failedToLoadChatsWithInternet.tr(context);
    }
    return AppStrings.failedToLoadChatsTryAgain.tr(context);
  }

  String _timeLabel(DateTime? dateTime) {
    if (dateTime == null) return '';
    final local = dateTime.toLocal();
    final now = DateTime.now();
    final diff = now.difference(local);

    if (diff.inDays == 0 && now.day == local.day) {
      final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
      final minute = local.minute.toString().padLeft(2, '0');
      return '$hour:$minute ${local.hour >= 12 ? 'م' : 'ص'}';
    }
    if (diff.inDays == 1 || (diff.inDays == 0 && now.day != local.day)) {
      return 'أمس';
    }
    if (diff.inDays < 7) {
      return _dayNameAr(local.weekday);
    }
    return '${local.day} ${_monthNameAr(local.month)}';
  }

  static String _dayNameAr(int weekday) {
    return switch (weekday) {
      DateTime.saturday => 'السبت',
      DateTime.sunday => 'الأحد',
      DateTime.monday => 'الإثنين',
      DateTime.tuesday => 'الثلاثاء',
      DateTime.wednesday => 'الأربعاء',
      DateTime.thursday => 'الخميس',
      DateTime.friday => 'الجمعة',
      _ => '',
    };
  }

  static String _monthNameAr(int month) {
    const months = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    if (month >= 1 && month <= 12) return months[month - 1];
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = AppColors.of(context);
    final background = colors.surface;

    return Scaffold(
      backgroundColor: background,
      appBar: MainAppbar(
        showBottomBorder: true,
        mainWidget: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppStrings.messagesAndChats.tr(context),
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
              ),
            ),
            if (AppPreferences().isLoggedIn) ...[
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 8.w,
                  vertical: 3.h,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1C212B)
                      : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  '${_chats.length}',
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.roadikYellow
                        : Colors.black87,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      body: Column(
        children: [
          if (AppPreferences().isLoggedIn) ...[
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 4.h),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF161922) : const Color(0xFFF4F5F7),
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(
                    color: isDark ? const Color(0xFF262C3A) : const Color(0xFFE5E7EB),
                    width: 1,
                  ),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  decoration: InputDecoration(
                    hintText: AppStrings.searchChatsHint.tr(context),
                    hintStyle: TextStyle(
                      fontSize: 13.sp,
                      color: isDark ? Colors.white38 : Colors.black38,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 20.sp,
                      color: isDark ? Colors.white54 : Colors.black45,
                    ),
                    suffixIcon: _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            icon: Icon(
                              Icons.close_rounded,
                              size: 18.sp,
                              color: isDark ? Colors.white54 : Colors.black45,
                            ),
                          ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 9.h,
                      horizontal: 12.w,
                    ),
                  ),
                ),
              ),
            ),
          ],
          Expanded(child: _buildContent(isDark)),
        ],
      ),
    );
  }

  Widget _buildChatsShimmer(bool isDark) {
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 7,
      itemBuilder: (context, index) => Container(
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF161922) : Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isDark ? const Color(0xFF262C3A) : const Color(0xFFE5E7EB),
          ),
        ),
        child: Row(
          children: [
            CustomShimmer.circular(radius: 25.r),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomShimmer.rectangular(
                        height: 14.h,
                        width: 120.w,
                        shapeBorder: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                      CustomShimmer.rectangular(
                        height: 10.h,
                        width: 45.w,
                        shapeBorder: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  CustomShimmer.rectangular(
                    height: 11.h,
                    width: 180.w,
                    shapeBorder: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(bool isDark) {
    if (!AppPreferences().isLoggedIn) {
      return RoadikGuestPlaceholder(
        icon: Icons.chat_bubble_outline_rounded,
        title: AppStrings.loginToViewChatsTitle.tr(context),
        message: AppStrings.loginToViewChatsSubtitle.tr(context),
        onLoggedIn: _loadInbox,
      );
    }
    if (_loading) return _buildChatsShimmer(isDark);
    if (_error != null) {
      return _emptyState(
        icon: Icons.wifi_off_rounded,
        title: AppStrings.couldNotLoadChats.tr(context),
        subtitle: _error!,
        action: OutlinedButton.icon(
          onPressed: _loadInbox,
          icon: const Icon(Icons.refresh_rounded),
          label: Text(AppStrings.retry.tr(context)),
        ),
        isDark: isDark,
      );
    }
    final chats = _filteredChats;
    if (chats.isEmpty) {
      return _emptyState(
        icon: Icons.chat_bubble_outline_rounded,
        title: _searchQuery.isEmpty
            ? AppStrings.noChatsYet.tr(context)
            : AppStrings.noMatchingResults.tr(context),
        subtitle: _searchQuery.isEmpty
            ? AppStrings.startChatFromReelSubtitle.tr(context)
            : AppStrings.trySearchingBusinessName.tr(context),
        isDark: isDark,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadInbox,
      child: ListView.builder(
        padding: EdgeInsets.fromLTRB(0, 4.h, 0, 24.h),
        itemCount: chats.length,
        itemBuilder: (context, index) => _buildChatTile(chats[index], isDark),
      ),
    );
  }

  Widget _buildChatTile(LeadChatSession chat, bool isDark) {
    final hasUnread = chat.unreadCount > 0;
    final avatar = chat.counterpartyAvatar;
    final colors = AppColors.of(context);

    final initial = chat.counterpartyName.trim().isNotEmpty
        ? chat.counterpartyName.trim().characters.first.toUpperCase()
        : '؟';

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF161922) : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: hasUnread
              ? (isDark
                  ? AppColors.roadikYellow.withValues(alpha: 0.3)
                  : AppColors.roadikRed.withValues(alpha: 0.3))
              : (isDark ? const Color(0xFF262C3A) : const Color(0xFFE5E7EB)),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16.r),
          onTap: () => _openChat(chat.reference),
          child: Padding(
            padding: EdgeInsets.all(12.r),
            child: Row(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 24.r,
                      backgroundColor: isDark
                          ? const Color(0xFF262C3A)
                          : const Color(0xFFEFF1F5),
                      backgroundImage: (avatar != null && avatar.isNotEmpty)
                          ? NetworkImage(avatar)
                          : null,
                      child: (avatar == null || avatar.isEmpty)
                          ? Center(
                              child: Text(
                                initial,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? AppColors.roadikYellow
                                      : AppColors.roadikRed,
                                ),
                              ),
                            )
                          : null,
                    ),
                    if (chat.isOpen)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 10.r,
                          height: 10.r,
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isDark
                                  ? const Color(0xFF161922)
                                  : Colors.white,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              chat.counterpartyName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14.5.sp,
                                fontWeight: hasUnread
                                    ? FontWeight.bold
                                    : FontWeight.w600,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            _timeLabel(chat.lastActivityAt),
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: hasUnread
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: hasUnread
                                  ? (isDark
                                      ? AppColors.roadikYellow
                                      : AppColors.roadikRed)
                                  : colors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 5.h),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              chat.lastMessage.isNotEmpty
                                  ? chat.lastMessage
                                  : (chat.contextLabel.isNotEmpty
                                      ? chat.contextLabel
                                      : AppStrings.noChatsYet.tr(context)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5.sp,
                                fontWeight: hasUnread
                                    ? FontWeight.w500
                                    : FontWeight.normal,
                                color: hasUnread
                                    ? colors.textPrimary
                                    : colors.textSecondary,
                              ),
                            ),
                          ),
                          if (hasUnread) ...[
                            SizedBox(width: 8.w),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 7.w,
                                vertical: 2.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.roadikRed,
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Text(
                                '${chat.unreadCount}',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? action,
    required bool isDark,
  }) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(28.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68.r,
              height: 68.r,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF141720) : const Color(0xFFF1F5F9),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? const Color(0xFF262C3A) : const Color(0xFFE2E8F0),
                  width: 1.5,
                ),
              ),
              child: Icon(icon, size: 30.r, color: AppColors.roadikYellow),
            ),
            SizedBox(height: 14.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 6.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5.sp,
                height: 1.45,
                color: isDark ? Colors.white60 : Colors.black54,
              ),
            ),
            if (action != null) ...[SizedBox(height: 16.h), action],
          ],
        ),
      ),
    );
  }
}
