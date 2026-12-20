import 'package:flutter/material.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/chat_location_strings.dart';
import 'package:roadik/core/utils/app_colors.dart';
import '../../domain/entities/lead_chat_models.dart';

class LocationRecipientTile extends StatelessWidget {
  const LocationRecipientTile({
    super.key,
    required this.chat,
    required this.onTap,
  });
  final LeadChatSession chat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final name = chat.counterpartyName.trim();
    final contextLabel = chat.contextLabel.trim();
    final fallback = Icon(
      Icons.person_outline_rounded,
      color: colors.iconPrimary,
    );
    final avatar = chat.counterpartyAvatar;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: ClipOval(
        child: SizedBox.square(
          dimension: 46,
          child: ColoredBox(
            color: colors.surfaceSecondary,
            child: avatar == null || avatar.isEmpty
                ? fallback
                : Image.network(
                    avatar,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => fallback,
                  ),
          ),
        ),
      ),
      title: Text(
        name,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: colors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          contextLabel.isNotEmpty && contextLabel != name
              ? contextLabel
              : ChatLocationStrings.openChat.tr(context),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: colors.textSecondary, fontSize: 12),
        ),
      ),
      trailing: Icon(
        Directionality.of(context) == TextDirection.rtl
            ? Icons.chevron_left_rounded
            : Icons.chevron_right_rounded,
        color: colors.iconSecondary,
        size: 22,
      ),
      onTap: onTap,
    );
  }
}
