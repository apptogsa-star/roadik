import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import '../../domain/entities/lead_chat_models.dart';
import 'chat_attachment_widgets.dart';
import 'chat_composer_bar.dart';
import 'chat_message_bubble.dart';
import 'chat_messages_shimmer.dart';
import 'chat_thread_header.dart';
import '../../domain/entities/shared_map_link.dart';
import 'chat_location_card.dart';

class ChatThreadView extends StatelessWidget {
  const ChatThreadView({
    super.key,
    required this.session,
    required this.messages,
    required this.loading,
    required this.error,
    required this.sending,
    required this.messageController,
    required this.scrollController,
    required this.onReload,
    required this.onRefresh,
    required this.onSend,
    required this.onChanged,
    required this.onLocation,
    required this.onStatus,
    required this.availableActions,
    required this.statusLabel,
    required this.actionTitle,
    required this.timeLabel,
    this.onCounterpartyTap,
    this.onPickMedia,
    this.onRemoveAttachment,
    this.mediaLimits,
    this.stagedAttachments = const [],
    this.onRefreshAttachment,
    this.onReportAttachment,
  });
  final LeadChatSession? session;
  final List<LeadChatMessage> messages;
  final bool loading, sending;
  final String? error;
  final TextEditingController messageController;
  final ScrollController scrollController;
  final Future<void> Function() onReload, onRefresh, onSend;
  final ValueChanged<String> onChanged, onLocation, onStatus;
  final List<String> availableActions;
  final String Function(String) statusLabel, actionTitle;
  final String Function(DateTime?) timeLabel;
  final VoidCallback? onCounterpartyTap;
  final VoidCallback? onPickMedia;
  final ValueChanged<int>? onRemoveAttachment;
  final ChatMediaLimits? mediaLimits;
  final List<StagedChatAttachment> stagedAttachments;
  final RefreshAttachmentCallback? onRefreshAttachment;
  final ReportAttachmentCallback? onReportAttachment;
  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = colors.isDark;

    if (loading) {
      return Scaffold(
        backgroundColor: colors.bg,
        appBar: MainAppbar(
          title: AppStringsCatalog07.chatTitle.tr(context),
          showBottomBorder: true,
          backBtn: true,
        ),
        body: const ChatMessagesShimmer(),
      );
    }

    if (error != null || session == null) {
      return Scaffold(
        backgroundColor: colors.bg,
        appBar: MainAppbar(
          title: AppStringsCatalog07.chatTitle.tr(context),
          showBottomBorder: true,
          backBtn: true,
        ),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 42.sp,
                  color: colors.textMuted,
                ),
                SizedBox(height: 14.h),
                Text(
                  error ?? AppStringsCatalog07.chatUnavailable.tr(context),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: colors.textSecondary,
                  ),
                ),
                SizedBox(height: 14.h),
                OutlinedButton.icon(
                  onPressed: onReload,
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(AppStringsCatalog04.retry.tr(context)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final chat = session!;
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: chatThreadHeader(
        context,
        chat,
        statusLabel: statusLabel,
        actionTitle: actionTitle,
        availableActions: availableActions,
        onStatus: onStatus,
        onCounterpartyTap: onCounterpartyTap,
      ),
      body: Column(
        children: [
          if (chat.contextLabel.isNotEmpty &&
              chat.contextLabel.trim().toLowerCase() != 'ريل' &&
              chat.contextLabel.trim().toLowerCase() != 'reel')
            Container(
              margin: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF161922)
                    : const Color(0xFFF4F5F7),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF262C3A)
                      : const Color(0xFFE5E7EB),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 15.sp,
                    color: isDark
                        ? AppColors.roadikYellow
                        : AppColors.roadikRed,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      chat.contextLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: onRefresh,
              child: messages.isEmpty
                  ? Center(
                      child: Text(
                        AppStringsCatalog07.startChatWithFirstMessage.tr(
                          context,
                        ),
                        style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 13.sp,
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: scrollController,
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 12.h,
                      ),
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      itemCount: messages.length,
                      itemBuilder: (context, index) => ChatMessageBubble(
                        message: messages[index],
                        chat: chat,
                        isDark: isDark,
                        timeLabel: timeLabel(messages[index].createdAt),
                        onRefreshAttachment: onRefreshAttachment,
                        onReportAttachment: onReportAttachment,
                      ),
                    ),
            ),
          ),
          if (chat.isOpen)
            if (SharedMapLink.parse(messageController.text) case final link?)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ChatLocationCard(link: link),
              ),
          if (chat.isOpen)
            ChatComposerBar(
              controller: messageController,
              sending: sending,
              isDark: isDark,
              onSend: onSend,
              onChanged: onChanged,
              onLocation: onLocation,
              onPickMedia: onPickMedia,
              onRemoveAttachment: onRemoveAttachment,
              mediaLimits: mediaLimits,
              stagedAttachments: stagedAttachments,
              reference: chat.reference,
            )
          else
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(14.r),
              color: colors.surface,
              child: Text(
                AppStringsCatalog07.chatClosedReturnNotice.tr(context),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.sp, color: colors.textSecondary),
              ),
            ),
        ],
      ),
    );
  }
}
