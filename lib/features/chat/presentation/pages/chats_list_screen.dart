import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/utils/app_colors.dart';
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
      return 'تعذر تحميل المحادثات. تحقق من اتصالك وحاول مرة أخرى.';
    }
    return 'تعذر تحميل المحادثات. حاول مرة أخرى.';
  }

  String _timeLabel(DateTime? dateTime) {
    if (dateTime == null) return '';
    final now = DateTime.now();
    if (now.difference(dateTime).inDays >= 1) {
      return '${dateTime.day}/${dateTime.month}';
    }
    final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${dateTime.hour >= 12 ? 'م' : 'ص'}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark ? const Color(0xFF0C0E12) : Colors.white;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(18.w, 14.h, 18.w, 10.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'المحادثات',
                      style: TextStyle(
                        fontSize: 21.sp,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                  if (AppPreferences().isLoggedIn)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF1C212B)
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Text(
                        '${_chats.length}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppColors.roadikYellow
                              : Colors.black54,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (AppPreferences().isLoggedIn) ...[
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 2.h, 16.w, 12.h),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: 'ابحث في المحادثات',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                    filled: true,
                    fillColor: isDark
                        ? const Color(0xFF161922)
                        : const Color(0xFFF2F4F7),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14.r),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                  ),
                ),
              ),
            ],
            Expanded(child: _buildContent(isDark)),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(bool isDark) {
    if (!AppPreferences().isLoggedIn) {
      return _emptyState(
        icon: Icons.lock_outline_rounded,
        title: 'سجّل دخولك لعرض محادثاتك',
        subtitle: 'تظهر هنا المحادثات التي بدأت من الريلز أو ملفات الأنشطة.',
        action: FilledButton(
          onPressed: () => Navigator.pushNamed(context, '/login'),
          child: const Text('تسجيل الدخول'),
        ),
        isDark: isDark,
      );
    }
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return _emptyState(
        icon: Icons.wifi_off_rounded,
        title: 'لم نتمكن من تحميل المحادثات',
        subtitle: _error!,
        action: OutlinedButton.icon(
          onPressed: _loadInbox,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('إعادة المحاولة'),
        ),
        isDark: isDark,
      );
    }
    final chats = _filteredChats;
    if (chats.isEmpty) {
      return _emptyState(
        icon: Icons.chat_bubble_outline_rounded,
        title: _searchQuery.isEmpty
            ? 'لا توجد محادثات بعد'
            : 'لا توجد نتائج مطابقة',
        subtitle: _searchQuery.isEmpty
            ? 'ابدأ محادثة من ريل أو ملف نشاط تجاري للمتابعة هنا.'
            : 'جرّب البحث باسم النشاط أو بموضوع المحادثة.',
        isDark: isDark,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadInbox,
      child: ListView.separated(
        padding: EdgeInsets.only(bottom: 24.h),
        itemCount: chats.length,
        separatorBuilder: (_, _) => Divider(
          indent: 78.w,
          endIndent: 16.w,
          height: 1,
          color: isDark ? const Color(0xFF1E232E) : Colors.grey.shade200,
        ),
        itemBuilder: (context, index) => _buildChatTile(chats[index], isDark),
      ),
    );
  }

  Widget _buildChatTile(LeadChatSession chat, bool isDark) {
    final hasUnread = chat.unreadCount > 0;
    final avatar = chat.counterpartyAvatar;
    return InkWell(
      onTap: () => _openChat(chat.reference),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 13.h),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25.r,
              backgroundColor: isDark
                  ? const Color(0xFF1A1F29)
                  : const Color(0xFFECEFF3),
              backgroundImage: avatar != null && avatar.isNotEmpty
                  ? NetworkImage(avatar)
                  : null,
              child: avatar == null || avatar.isEmpty
                  ? Icon(
                      Icons.storefront_rounded,
                      color: isDark ? Colors.white70 : Colors.black54,
                    )
                  : null,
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
                            fontSize: 14.sp,
                            fontWeight: hasUnread
                                ? FontWeight.bold
                                : FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        _timeLabel(chat.lastActivityAt),
                        style: TextStyle(
                          fontSize: 10.5.sp,
                          color: hasUnread ? AppColors.roadikRed : Colors.grey,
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
                              : chat.contextLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: isDark ? Colors.white60 : Colors.black54,
                          ),
                        ),
                      ),
                      if (hasUnread) ...[
                        SizedBox(width: 8.w),
                        Container(
                          constraints: BoxConstraints(
                            minWidth: 20.r,
                            minHeight: 20.r,
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 6.w,
                            vertical: 2.h,
                          ),
                          decoration: const BoxDecoration(
                            color: AppColors.roadikRed,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${chat.unreadCount}',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10.sp,
                                fontWeight: FontWeight.bold,
                              ),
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
                color: isDark ? const Color(0xFF161922) : Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 30.r, color: AppColors.roadikRed),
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
