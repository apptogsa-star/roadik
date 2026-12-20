import 'package:flutter/material.dart';
import 'package:roadik/core/app_config/app_update_service.dart';
import 'package:roadik/core/app_config/models/app_update_config.dart';
import 'package:roadik/core/utils/app_colors.dart';

/// Non-dismissible full dialog displayed when the installed build is below
/// the server's `min_supported_build`.
class ForceUpdateDialog extends StatelessWidget {
  const ForceUpdateDialog({super.key, required this.config});

  final AppUpdatePlatformConfig config;

  static Future<void> show(
    BuildContext context,
    AppUpdatePlatformConfig config,
  ) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (_) => ForceUpdateDialog(config: config),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;
    final isArabic = localeCode.toLowerCase().startsWith('ar');
    final version = config.latestVersion;

    final title = isArabic ? 'تحديث مطلوب للمتابعة' : 'Update Required';
    final fallbackMessage = isArabic
        ? 'يرجى تحديث تطبيق روديك إلى أحدث إصدار للحصول على أفضل أداء وأمان.'
        : 'Please update Roadik to the latest version to continue with the best performance and security.';
    final message = config.localizedMessage(localeCode) ?? fallbackMessage;
    final ctaLabel = isArabic ? 'تحديث الآن' : 'Update Now';

    final accentColor = colors.isDark
        ? AppColors.roadikYellow
        : AppColors.roadikRed;
    final ctaForeground = colors.isDark ? Colors.black : Colors.white;

    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: colors.surface,
        elevation: 16,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: colors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  Icons.system_update_rounded,
                  size: 34,
                  color: accentColor,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              if (version != null && version.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: accentColor.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Text(
                    'v$version',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: accentColor,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () => AppUpdateService.instance.openStore(config),
                  icon: const Icon(Icons.download_rounded, size: 20),
                  label: Text(
                    ctaLabel,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: ctaForeground,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact, non-intrusive top banner shown inside `MainScreen` when a newer
/// optional build is available.
class OptionalUpdateBanner extends StatelessWidget {
  const OptionalUpdateBanner({
    super.key,
    required this.config,
    required this.onUpdate,
    required this.onDismiss,
  });

  final AppUpdatePlatformConfig config;
  final VoidCallback onUpdate;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;
    final isArabic = localeCode.toLowerCase().startsWith('ar');
    final version = config.latestVersion;

    final fallbackMessage = version != null && version.isNotEmpty
        ? (isArabic
              ? 'يتوفر إصدار جديد من روديك (v$version)'
              : 'A new version of Roadik is available (v$version)')
        : (isArabic
              ? 'يتوفر تحديث جديد من تطبيق روديك'
              : 'A new update is available for Roadik');
    final message = config.localizedMessage(localeCode) ?? fallbackMessage;
    final updateLabel = isArabic ? 'تحديث' : 'Update';
    final laterLabel = isArabic ? 'لاحقاً' : 'Later';

    final bannerBg = colors.isDark
        ? const Color(0xFF232015)
        : const Color(0xFFFFF8E1);
    final bannerBorder = colors.isDark
        ? AppColors.roadikYellow.withValues(alpha: 0.35)
        : const Color(0xFFF5C542).withValues(alpha: 0.55);
    final accentColor = colors.isDark
        ? AppColors.roadikYellow
        : const Color(0xFFB45309);
    final ctaBg = colors.isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final ctaFg = colors.isDark ? Colors.black : Colors.white;

    return Material(
      color: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 8, 12, 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: bannerBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: bannerBorder),
          boxShadow: [
            BoxShadow(
              color: colors.shadow,
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                Icons.rocket_launch_rounded,
                size: 17,
                color: accentColor,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                  color: colors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: onUpdate,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 30),
                padding: const EdgeInsets.symmetric(horizontal: 11),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                elevation: 0,
                backgroundColor: ctaBg,
                foregroundColor: ctaFg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: Text(
                updateLabel,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 2),
            IconButton(
              onPressed: onDismiss,
              tooltip: laterLabel,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
              icon: Icon(
                Icons.close_rounded,
                size: 16,
                color: colors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
