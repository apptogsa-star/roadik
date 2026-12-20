import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import '../../domain/entities/lead_chat_models.dart';

PreferredSizeWidget chatThreadHeader(
  BuildContext context,
  LeadChatSession chat, {
  required String Function(String) statusLabel,
  required String Function(String) actionTitle,
  required List<String> availableActions,
  required ValueChanged<String> onStatus,
  VoidCallback? onCounterpartyTap,
}) {
  final colors = AppColors.of(context);
  final isDark = colors.isDark;
  final initial = chat.counterpartyName.trim().isNotEmpty
      ? chat.counterpartyName.trim().characters.first.toUpperCase()
      : '؟';

  final titleContent = Row(
    children: [
      CircleAvatar(
        radius: 19.r,
        backgroundColor: isDark
            ? const Color(0xFF262C3A)
            : const Color(0xFFEFF1F5),
        backgroundImage:
            (chat.counterpartyAvatar != null &&
                chat.counterpartyAvatar!.isNotEmpty)
            ? NetworkImage(chat.counterpartyAvatar!)
            : null,
        child:
            (chat.counterpartyAvatar == null ||
                chat.counterpartyAvatar!.isEmpty)
            ? Center(
                child: Text(
                  initial,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.roadikYellow
                        : AppColors.roadikRed,
                  ),
                ),
              )
            : null,
      ),
      SizedBox(width: 10.w),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              chat.counterpartyName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14.5.sp,
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
              ),
            ),
            SizedBox(height: 2.h),
            Row(
              children: [
                Container(
                  width: 7.r,
                  height: 7.r,
                  decoration: BoxDecoration(
                    color: chat.isOpen
                        ? const Color(0xFF10B981)
                        : Colors.grey,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 5.w),
                Text(
                  statusLabel(chat.status),
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ],
  );

  return MainAppbar(
    showBottomBorder: true,
    backBtn: true,
    mainWidget: onCounterpartyTap == null
        ? titleContent
        : InkWell(
            key: const ValueKey('chat-header-profile-tap'),
            onTap: onCounterpartyTap,
            borderRadius: BorderRadius.circular(10.r),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 2.w),
              child: titleContent,
            ),
          ),
    actions: [
      if (availableActions.isNotEmpty)
        PopupMenuButton<String>(
          tooltip: AppStringsCatalog07.manageChat.tr(context),
          icon: Icon(Icons.more_vert_rounded, color: colors.textPrimary),
          onSelected: onStatus,
          itemBuilder: (_) => availableActions
              .map(
                (action) => PopupMenuItem<String>(
                  value: action,
                  child: Text(actionTitle(action)),
                ),
              )
              .toList(),
        ),
    ],
  );
}
