import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/chat/domain/entities/lead_chat_models.dart';
import '../../domain/entities/shared_map_link.dart';
import 'chat_attachment_widgets.dart';
import 'chat_location_card.dart';

class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    super.key,
    required this.message,
    required this.chat,
    required this.isDark,
    required this.timeLabel,
    this.onRefreshAttachment,
    this.onReportAttachment,
  });

  final LeadChatMessage message;
  final LeadChatSession chat;
  final bool isDark;
  final String timeLabel;
  final RefreshAttachmentCallback? onRefreshAttachment;
  final ReportAttachmentCallback? onReportAttachment;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isMine = chat.role == 'buyer'
        ? message.sender == 'buyer'
        : message.sender == 'owner';
    final isSystem = message.sender == 'system';
    final location = isSystem ? null : SharedMapLink.parse(message.message);
    final caption = location == null
        ? message.message
        : message.message.replaceFirst(location.message, '').trim();

    if (isSystem) {
      return Container(
        margin: EdgeInsets.symmetric(vertical: 7.h, horizontal: 24.w),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF161922)
              : Colors.black.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isDark ? const Color(0xFF262C3A) : Colors.black12,
          ),
        ),
        child: Text(
          message.message,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11.sp, color: colors.textSecondary),
        ),
      );
    }

    final bubbleBg = isMine
        ? (isDark ? const Color(0xFF27272A) : AppColors.roadikRed)
        : (isDark ? const Color(0xFF18181B) : Colors.white);

    final bubbleText = isMine
        ? Colors.white
        : (isDark ? Colors.white : const Color(0xFF18181B));

    final timeColor = isMine
        ? Colors.white70
        : (isDark ? Colors.white54 : Colors.black45);

    final bubbleBorder = isMine
        ? (isDark ? const Color(0xFF3F3F46) : Colors.transparent)
        : (isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7));

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: 0.80.sw),
        margin: EdgeInsets.symmetric(vertical: 4.h),
        padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 8.h),
        decoration: BoxDecoration(
          color: bubbleBg,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16.r),
            topRight: Radius.circular(16.r),
            bottomLeft: Radius.circular(isMine ? 16.r : 4.r),
            bottomRight: Radius.circular(isMine ? 4.r : 16.r),
          ),
          border: Border.all(color: bubbleBorder, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.attachments.isNotEmpty)
              ChatMessageAttachmentsView(
                attachments: message.attachments,
                isMine: isMine,
                isDark: isDark,
                foreground: bubbleText,
                onRefreshAttachment: onRefreshAttachment,
                onReportAttachment: onReportAttachment,
              ),
            if (location != null)
              ChatLocationCard(link: location, foreground: bubbleText),
            if (caption.isNotEmpty)
              Text(
                caption,
                style: TextStyle(
                  fontSize: 13.5.sp,
                  height: 1.4,
                  color: bubbleText,
                ),
              ),
            SizedBox(height: 4.h),
            Align(
              alignment: AlignmentDirectional.bottomEnd,
              child: Text(
                timeLabel,
                style: TextStyle(fontSize: 9.5.sp, color: timeColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
