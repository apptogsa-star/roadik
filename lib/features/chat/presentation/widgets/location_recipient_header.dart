import 'package:flutter/material.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/chat_location_strings.dart';
import 'package:roadik/core/utils/app_colors.dart';
import '../../domain/entities/shared_map_link.dart';
import 'chat_location_card.dart';

class LocationRecipientHeader extends StatelessWidget {
  const LocationRecipientHeader({
    super.key,
    required this.link,
    required this.search,
    required this.onChanged,
    this.compact = false,
  });
  final SharedMapLink link;
  final TextEditingController search;
  final ValueChanged<String> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: colors.inputBorder),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!compact) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.border),
              ),
              child: ChatLocationCard(
                link: link,
                foreground: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              ChatLocationStrings.recipientHint.tr(context),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
          ],
          TextField(
            controller: search,
            onChanged: onChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: ChatLocationStrings.search.tr(context),
              hintStyle: TextStyle(color: colors.textSecondary),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: colors.iconSecondary,
              ),
              suffixIcon: search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).deleteButtonTooltip,
                      onPressed: () {
                        search.clear();
                        onChanged('');
                      },
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
              filled: true,
              fillColor: colors.inputBg,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              border: border,
              enabledBorder: border,
              focusedBorder: border.copyWith(
                borderSide: BorderSide(
                  color: colors.isDark
                      ? AppColors.roadikYellow
                      : AppColors.roadikRed,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            ChatLocationStrings.conversations.tr(context),
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
