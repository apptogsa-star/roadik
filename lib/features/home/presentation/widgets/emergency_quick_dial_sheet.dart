import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'emergency_quick_dial_sheet_ui.dart';

class EmergencyQuickDialFab extends StatelessWidget {
  const EmergencyQuickDialFab({super.key});

  static void showEmergencySheet(BuildContext context) {
    EmergencyQuickDialSheet.show(context);
  }

  /// Opens the nearest gas station directly in the user's maps app.
  ///
  /// On iOS, tries Apple Maps (`https://maps.apple.com/...`) first and falls
  /// back to Google Maps web URL. On Android, uses a `geo:` intent so the
  /// default maps app opens right away (or shows the system "Open with"
  /// picker). We launch directly instead of gating on [canLaunchUrl], which
  /// returns false on some Android 11+ devices (e.g. Samsung One UI) and made
  /// the tap silently do nothing.
  Future<void> _openNearestGasStation(BuildContext context) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final brightness = Theme.of(context).brightness;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    final isIOS = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    final candidates = isIOS
        ? <Uri>[
            Uri.parse('https://maps.apple.com/?q=gas+station'),
            Uri.parse(
              'https://www.google.com/maps/search/?api=1&query=gas+station',
            ),
          ]
        : <Uri>[
            Uri.parse('geo:0,0?q=gas+station'),
            Uri.parse(
              'https://www.google.com/maps/search/?api=1&query=gas+station',
            ),
          ];

    for (final uri in candidates) {
      try {
        final opened = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        if (opened) return;
      } catch (_) {
        // Try the next fallback.
      }
    }

    AppToast.showErrorForMessenger(
      messenger,
      isAr
          ? 'تعذر فتح تطبيق الخرائط على هذا الجهاز'
          : 'Could not open a maps app on this device',
      brightness: brightness,
      isArabic: isAr,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final bgColor = c.isDark ? AppColors.roadikYellow : c.primary;
    final fgColor = c.isDark ? Colors.black87 : Colors.white;

    return Semantics(
      button: true,
      label: 'أقرب محطة وقود',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _openNearestGasStation(context),
        onLongPress: () => showEmergencySheet(context),
        child: Container(
          width: 44.r,
          height: 44.r,
          decoration: BoxDecoration(
            color: bgColor,
            shape: BoxShape.circle,
            border: Border.all(
              color: c.isDark
                  ? Colors.black.withValues(alpha: 0.10)
                  : Colors.white.withValues(alpha: 0.25),
              width: 1.0,
            ),
          ),
          child: Center(
            child: Icon(
              Icons.local_gas_station_rounded,
              color: fgColor,
              size: 22.r,
            ),
          ),
        ),
      ),
    );
  }
}
