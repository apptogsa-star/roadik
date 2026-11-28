import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/widgets/roadik_guest_placeholder.dart';
import 'package:roadik/features/chat/data/lead_chat_api.dart';
import 'package:roadik/features/chat/domain/entities/lead_chat_models.dart';
import 'package:roadik/features/chat/presentation/widgets/chats_list_empty_view.dart';
import 'package:roadik/features/chat/presentation/widgets/chats_list_shimmer.dart';
import 'package:roadik/features/chat/presentation/widgets/chats_list_tile.dart';
import 'package:roadik/features/chat/presentation/chat_badge_coordinator.dart';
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
      ChatBadgeCoordinator.instance.updateCount(
        chats.fold(0, (sum, chat) => sum + chat.unreadCount),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _errorMessage(error);
        _loading = false;
      });
    }
  }

  void _openChat(String reference) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ChatScreen(reference: reference)),
    );
    _loadInbox();
  }

  String _errorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
      return AppStringsCatalog07.failedToLoadChatsWithInternet.tr(context);
    }
    return AppStringsCatalog07.failedToLoadChatsTryAgain.tr(context);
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
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    if (month >= 1 && month <= 12) return months[month - 1];
    return '';
  }

  Widget _buildContent(bool isDark) {
    if (!AppPreferences().isLoggedIn) {
      return RoadikGuestPlaceholder(
        icon: Icons.chat_bubble_outline_rounded,
        title: AppStringsCatalog07.loginToViewChatsTitle.tr(context),
        message: AppStringsCatalog07.loginToViewChatsSubtitle.tr(context),
        onLoggedIn: _loadInbox,
      );
    }
    if (_loading) return ChatsListShimmer(isDark: isDark);
    if (_error != null) {
      return ChatsListEmptyView(
        icon: Icons.wifi_off_rounded,
        title: AppStringsCatalog07.couldNotLoadChats.tr(context),
        subtitle: _error!,
        action: OutlinedButton.icon(
          onPressed: _loadInbox,
          icon: const Icon(Icons.refresh_rounded),
          label: Text(AppStringsCatalog04.retry.tr(context)),
        ),
        isDark: isDark,
      );
    }
    final chats = _filteredChats;
    if (chats.isEmpty) {
      return ChatsListEmptyView(
        icon: Icons.chat_bubble_outline_rounded,
        title: _searchQuery.isEmpty
            ? AppStringsCatalog07.noChatsYet.tr(context)
            : AppStringsCatalog07.noMatchingResults.tr(context),
        subtitle: _searchQuery.isEmpty
            ? AppStringsCatalog07.startChatFromReelSubtitle.tr(context)
            : AppStringsCatalog07.trySearchingBusinessName.tr(context),
        isDark: isDark,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadInbox,
      child: ListView.builder(
        padding: EdgeInsets.fromLTRB(0, 4.h, 0, 24.h),
        itemCount: chats.length,
        itemBuilder: (context, index) => ChatsListTile(
          chat: chats[index],
          isDark: isDark,
          timeLabel: _timeLabel(chats[index].lastActivityAt),
          onTap: () => _openChat(chats[index].reference),
        ),
      ),
    );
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
              AppStringsCatalog01.messagesAndChats.tr(context),
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
              ),
            ),
            if (AppPreferences().isLoggedIn) ...[
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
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
                    color: isDark ? AppColors.roadikYellow : Colors.black87,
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
                  color: isDark
                      ? const Color(0xFF161922)
                      : const Color(0xFFF4F5F7),
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF262C3A)
                        : const Color(0xFFE5E7EB),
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
                    hintText: AppStringsCatalog07.searchChatsHint.tr(context),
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
}
