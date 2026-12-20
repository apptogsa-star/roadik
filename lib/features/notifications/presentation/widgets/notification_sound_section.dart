import 'package:flutter/material.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/sound_strings.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'notification_preference_section_card.dart';

class NotificationSoundSection extends StatelessWidget {
  const NotificationSoundSection({
    required this.enabled,
    required this.isDark,
    required this.onChanged,
    this.isSaving = false,
    super.key,
  });

  final bool enabled;
  final bool isDark;
  final bool isSaving;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => NotificationPreferenceSectionCard(
    title: SoundStrings.section.tr(context),
    icon: Icons.volume_up_rounded,
    iconColor: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
    isDark: isDark,
    children: [
      NotificationPreferenceSwitchTile(
        key: const ValueKey('general-notification-sound'),
        title: SoundStrings.general.tr(context),
        subtitle: SoundStrings.hint.tr(context),
        value: enabled,
        enabled: !isSaving,
        isDark: isDark,
        onChanged: onChanged,
      ),
    ],
  );
}
