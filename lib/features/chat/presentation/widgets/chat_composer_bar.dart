import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import '../../domain/entities/lead_chat_models.dart';
import 'chat_location_actions.dart';

class StagedChatAttachment {
  const StagedChatAttachment({
    required this.path,
    required this.kind,
    this.durationSeconds,
  });

  final String path;
  final String kind; // 'image' | 'video'
  final int? durationSeconds;

  bool get isVideo => kind == 'video';
}

class ChatComposerBar extends StatelessWidget {
  const ChatComposerBar({
    super.key,
    required this.controller,
    required this.sending,
    required this.isDark,
    required this.onSend,
    required this.onChanged,
    this.onLocation,
    this.onPickMedia,
    this.onRemoveAttachment,
    this.mediaLimits,
    this.stagedAttachments = const [],
    this.reference = '',
  });

  final TextEditingController controller;
  final bool sending;
  final bool isDark;
  final VoidCallback onSend;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onLocation;
  final VoidCallback? onPickMedia;
  final ValueChanged<int>? onRemoveAttachment;
  final ChatMediaLimits? mediaLimits;
  final List<StagedChatAttachment> stagedAttachments;
  final String reference;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final canSend =
        !sending &&
        (controller.text.trim().isNotEmpty || stagedAttachments.isNotEmpty);
    final showMediaBtn =
        onPickMedia != null && (mediaLimits?.showAttachButton ?? false);
    final mediaExhausted = mediaLimits?.usage.isExhausted ?? false;
    final accent = isDark ? AppColors.roadikYellow : AppColors.roadikRed;

    return Container(
      padding: EdgeInsets.fromLTRB(10.w, 8.h, 10.w, 8.h),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(
            color: colors.border.withValues(alpha: 0.6),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (stagedAttachments.isNotEmpty) ...[
              _StagedAttachmentsStrip(
                attachments: stagedAttachments,
                isDark: isDark,
                enabled: !sending,
                onRemove: onRemoveAttachment,
              ),
              SizedBox(height: 8.h),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Container(
                    constraints: BoxConstraints(minHeight: 46.r),
                    padding: EdgeInsetsDirectional.only(
                      start: 14.w,
                      end: 6.w,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF161922)
                          : const Color(0xFFF4F5F7),
                      borderRadius: BorderRadius.circular(23.r),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF262C3A)
                            : const Color(0xFFE5E7EB),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minHeight: 44.r),
                            child: Center(
                              child: TextField(
                                controller: controller,
                                maxLength: 2000,
                                minLines: 1,
                                maxLines: 5,
                                textAlignVertical: TextAlignVertical.center,
                                onChanged: onChanged,
                                onSubmitted: (_) {
                                  if (canSend) onSend();
                                },
                                style: TextStyle(
                                  fontSize: 13.5.sp,
                                  color: colors.textPrimary,
                                ),
                                decoration: InputDecoration(
                                  hintText: stagedAttachments.isNotEmpty
                                      ? (isAr
                                            ? 'أضف تعليقاً (اختياري)...'
                                            : 'Add a caption (optional)...')
                                      : AppStringsCatalog07
                                            .typeSellerMessageHint
                                            .tr(context),
                                  hintStyle: TextStyle(
                                    fontSize: 13.sp,
                                    color: colors.textMuted,
                                  ),
                                  counterText: '',
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: 10.r,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (showMediaBtn || onLocation != null)
                          SizedBox(
                            height: 44.r,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                if (showMediaBtn)
                                  Tooltip(
                                    message: isAr
                                        ? 'إرفاق صور أو فيديو'
                                        : 'Attach photos or video',
                                    child: SizedBox(
                                      width: 36,
                                      height: 44,
                                      child: IconButton(
                                        key: const ValueKey(
                                          'chat-attach-media',
                                        ),
                                        onPressed: sending ? null : onPickMedia,
                                        padding: EdgeInsets.zero,
                                        alignment: Alignment.center,
                                        visualDensity: VisualDensity.compact,
                                        splashRadius: 20,
                                        color: mediaExhausted
                                            ? colors.textMuted.withValues(
                                                alpha: 0.45,
                                              )
                                            : colors.textSecondary,
                                        icon: Transform.rotate(
                                          angle: -0.45,
                                          child: const Icon(
                                            Icons.attach_file_rounded,
                                            size: 21,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                if (onLocation != null)
                                  ChatLocationActions(
                                    onLocation: onLocation!,
                                    reference: reference,
                                    enabled: !sending,
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                SizedBox(
                  height: 46.r,
                  width: 46.r,
                  child: FilledButton(
                    key: const ValueKey('chat-send-button'),
                    onPressed: canSend ? onSend : null,
                    style: FilledButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: canSend
                          ? accent
                          : (isDark
                                ? const Color(0xFF1F2430)
                                : const Color(0xFFE4E4E7)),
                      disabledBackgroundColor: isDark
                          ? const Color(0xFF1F2430)
                          : const Color(0xFFE4E4E7),
                      foregroundColor: isDark
                          ? const Color(0xFF18181B)
                          : Colors.white,
                      shape: const CircleBorder(),
                      elevation: 0,
                    ),
                    child: sending
                        ? SizedBox(
                            width: 18.r,
                            height: 18.r,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: isDark ? Colors.black : Colors.white,
                            ),
                          )
                        : Icon(
                            Icons.send_rounded,
                            color: canSend
                                ? (isDark
                                      ? const Color(0xFF18181B)
                                      : Colors.white)
                                : (isDark
                                      ? Colors.white38
                                      : Colors.black38),
                            size: 20.r,
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StagedAttachmentsStrip extends StatelessWidget {
  const _StagedAttachmentsStrip({
    required this.attachments,
    required this.isDark,
    required this.enabled,
    this.onRemove,
  });

  final List<StagedChatAttachment> attachments;
  final bool isDark;
  final bool enabled;
  final ValueChanged<int>? onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 68.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: attachments.length,
        separatorBuilder: (_, _) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final item = attachments[index];
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 66.r,
                height: 66.r,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1B1F2A)
                      : const Color(0xFFEFF1F5),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF2B3242)
                        : const Color(0xFFD4D4D8),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: item.isVideo
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          Container(color: const Color(0xFF11151F)),
                          const Center(
                            child: Icon(
                              Icons.videocam_rounded,
                              color: Colors.white70,
                              size: 26,
                            ),
                          ),
                          if (item.durationSeconds != null)
                            Positioned(
                              bottom: 3,
                              right: 4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black87,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '0:${item.durationSeconds!.toString().padLeft(2, '0')}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      )
                    : Image.file(
                        File(item.path),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.image_outlined,
                          color: Colors.grey,
                        ),
                      ),
              ),
              if (enabled && onRemove != null)
                PositionedDirectional(
                  top: -4,
                  end: -4,
                  child: GestureDetector(
                    onTap: () => onRemove!(index),
                    child: Container(
                      width: 20.r,
                      height: 20.r,
                      decoration: const BoxDecoration(
                        color: Colors.black87,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 13,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
