import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/chat/domain/entities/lead_chat_models.dart';

class ChatsListTile extends StatelessWidget {
  const ChatsListTile({
    super.key,
    required this.chat,
    required this.isDark,
    required this.timeLabel,
    required this.onTap,
  });

  final LeadChatSession chat;
  final bool isDark;
  final String timeLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
          onTap: onTap,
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
                            timeLabel,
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
                              _previewText(context, chat),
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

  static String _previewText(BuildContext context, LeadChatSession chat) {
    final raw = chat.lastMessage.trim();
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    if (raw == '[image]') {
      return isAr ? '📷 صورة' : '📷 Photo';
    }
    if (raw == '[video]') {
      return isAr ? '🎥 فيديو' : '🎥 Video';
    }
    if (raw.isNotEmpty) return raw;
    if (chat.contextLabel.isNotEmpty) return chat.contextLabel;
    return AppStringsCatalog07.noChatsYet.tr(context);
  }
}
