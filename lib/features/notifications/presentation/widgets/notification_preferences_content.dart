import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/sound_strings.dart';
import 'package:roadik/core/notifications/presentation/notification_permission_prompt.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/audio/data/sound_preferences.dart';
import 'package:roadik/features/notifications/domain/entities/notification_models.dart';
import 'package:roadik/features/notifications/presentation/widgets/notification_preference_section_card.dart';

class NotificationPreferencesContent extends StatelessWidget {
  const NotificationPreferencesContent({
    required this.isLoading,
    required this.isSaving,
    required this.errorMessage,
    required this.values,
    required this.onChanged,
    required this.onSave,
    this.capabilities = const {},
    this.categories = const {},
    this.showPermissionBanner = false,
    this.onEnableNotificationsTap,
    super.key,
  });

  final bool isLoading;
  final bool isSaving;
  final String? errorMessage;
  final Map<String, bool> values;
  final Map<String, dynamic> capabilities;
  final Map<String, dynamic> categories;
  final ValueChanged<NotificationPreferenceChange> onChanged;
  final VoidCallback onSave;
  final bool showPermissionBanner;
  final VoidCallback? onEnableNotificationsTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.88,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF141720) : Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
          border: Border.all(
            color: isDark
                ? const Color(0xFF262C3A)
                : Colors.grey.withValues(alpha: 0.15),
          ),
        ),
        padding: EdgeInsets.fromLTRB(
          16.w,
          10.h,
          16.w,
          14.h + MediaQuery.of(context).padding.bottom,
        ),
        child: isLoading
            ? _PreferencesLoadingIndicator()
            : _PreferencesForm(
                isDark: isDark,
                isSaving: isSaving,
                errorMessage: errorMessage,
                preferences: NotificationPreferences(
                  values: values,
                  capabilities: capabilities,
                  categories: categories,
                ),
                onChanged: onChanged,
                onSave: onSave,
                showPermissionBanner: showPermissionBanner,
                onEnableNotificationsTap: onEnableNotificationsTap,
              ),
      ),
    );
  }
}

class NotificationPreferenceChange {
  const NotificationPreferenceChange(this.key, this.value);

  final String key;
  final bool value;
}

class _PreferencesLoadingIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SheetHandle(bottomMargin: 20),
        SizedBox(height: 20.h),
        CircularProgressIndicator(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.roadikYellow
              : AppColors.roadikRed,
        ),
        SizedBox(height: 20.h),
        Text(
          isAr
              ? 'جاري تحميل إعدادات الإشعارات...'
              : 'Loading notification settings...',
          style: TextStyle(color: Colors.grey, fontSize: 12.5.sp),
        ),
        SizedBox(height: 20.h),
      ],
    );
  }
}

class _PreferencesForm extends StatelessWidget {
  const _PreferencesForm({
    required this.isDark,
    required this.isSaving,
    required this.errorMessage,
    required this.preferences,
    required this.onChanged,
    required this.onSave,
    required this.showPermissionBanner,
    required this.onEnableNotificationsTap,
  });

  final bool isDark;
  final bool isSaving;
  final String? errorMessage;
  final NotificationPreferences preferences;
  final ValueChanged<NotificationPreferenceChange> onChanged;
  final VoidCallback onSave;
  final bool showPermissionBanner;
  final VoidCallback? onEnableNotificationsTap;

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SheetHandle(bottomMargin: 10),
          _PreferencesTitle(isDark: isDark, isAr: isAr),
          SizedBox(height: 12.h),
          if (showPermissionBanner && onEnableNotificationsTap != null) ...[
            NotificationPermissionDisabledBanner(
              margin: EdgeInsets.only(bottom: 12.h),
              onTap: onEnableNotificationsTap!,
            ),
          ],
          if (errorMessage != null) _PreferencesError(message: errorMessage!),
          _leadsSection(context, isAr),
          SizedBox(height: 10.h),
          _billingSection(context, isAr),
          SizedBox(height: 14.h),
          _saveButton(context, isAr),
        ],
      ),
    );
  }

  Widget _leadsSection(BuildContext context, bool isAr) {
    final emailAvailable = preferences.emailChannelAvailable;
    final whatsappAvailable = preferences.leadsWhatsappAvailable;
    final pushAvailable = preferences.fcmEnabled;
    final whatsappHint = !preferences.phoneChannelAvailable
        ? AppStringsCatalog11.prefNeedPhoneHint.tr(context)
        : (!preferences.leadsWhatsappGatewayAvailable
              ? AppStringsCatalog11.prefWhatsappUnavailableHint.tr(context)
              : null);

    return NotificationPreferenceSectionCard(
      title:
          preferences.categoryTitle('leads') ??
          (isAr
              ? 'تنبيهات العملاء المحتملين (Leads & CRM)'
              : 'Leads & CRM Alerts'),
      icon: Icons.groups_rounded,
      iconColor: const Color(0xFF29B6F6),
      isDark: isDark,
      children: [
        _tile(
          isAr ? 'إشعارات داخل التطبيق' : 'In-App Notifications',
          'notify_leads_in_app',
        ),
        _tile(
          isAr ? 'تنبيه مباشر فوري (Live Alert)' : 'Live Alert',
          'notify_leads_live_alert',
        ),
        _tile(
          isAr ? 'إشعارات الهاتف (Push)' : 'Push Notifications',
          'notify_leads_push',
          enabled: pushAvailable,
          subtitle: pushAvailable
              ? null
              : AppStringsCatalog11.prefPushUnavailableHint.tr(context),
        ),
        _tile(
          isAr ? 'رسائل البريد الإلكتروني' : 'Email Notifications',
          'notify_leads_email',
          enabled: emailAvailable,
          subtitle: emailAvailable
              ? null
              : AppStringsCatalog11.prefNeedEmailHint.tr(context),
        ),
        _tile(
          isAr ? 'رسائل واتساب' : 'WhatsApp Messages',
          'notify_leads_whatsapp',
          enabled: whatsappAvailable,
          subtitle: whatsappHint,
        ),
        NotificationPreferenceSwitchTile(
          key: const ValueKey('general-notification-sound'),
          title: SoundStrings.general.tr(context),
          value: preferences.values[SoundPreferences.generalSoundKey] ?? true,
          enabled: !isSaving,
          isDark: isDark,
          onChanged: (value) => onChanged(
            NotificationPreferenceChange(
              SoundPreferences.generalSoundKey,
              value,
            ),
          ),
        ),
      ],
    );
  }

  Widget _billingSection(BuildContext context, bool isAr) {
    final emailAvailable = preferences.emailChannelAvailable;
    final whatsappAvailable = preferences.billingWhatsappAvailable;
    final whatsappHint = !preferences.phoneChannelAvailable
        ? AppStringsCatalog11.prefNeedPhoneHint.tr(context)
        : (!preferences.billingWhatsappGatewayAvailable
              ? AppStringsCatalog11.prefWhatsappUnavailableHint.tr(context)
              : null);

    return NotificationPreferenceSectionCard(
      title:
          preferences.categoryTitle('billing') ??
          (isAr
              ? 'تنبيهات الفوترة والاشتراكات (Billing)'
              : 'Billing & Subscription Alerts'),
      icon: Icons.receipt_long_rounded,
      iconColor: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
      isDark: isDark,
      children: [
        _tile(
          isAr ? 'إشعارات داخل التطبيق' : 'In-App Notifications',
          'notify_billing_in_app',
        ),
        _tile(
          isAr ? 'فواتير بالبريد الإلكتروني' : 'Billing Emails',
          'notify_billing_email',
          enabled: emailAvailable,
          subtitle: emailAvailable
              ? null
              : AppStringsCatalog11.prefNeedEmailHint.tr(context),
        ),
        _tile(
          isAr ? 'تنبيهات واتساب للفوترة' : 'Billing WhatsApp Alerts',
          'notify_billing_whatsapp',
          enabled: whatsappAvailable,
          subtitle: whatsappHint,
        ),
      ],
    );
  }

  Widget _tile(
    String title,
    String keyName, {
    bool enabled = true,
    String? subtitle,
  }) => NotificationPreferenceSwitchTile(
    title: title,
    subtitle: subtitle,
    value: enabled ? (preferences.values[keyName] ?? false) : false,
    enabled: enabled,
    isDark: isDark,
    onChanged: (value) =>
        onChanged(NotificationPreferenceChange(keyName, value)),
  );

  Widget _saveButton(BuildContext context, bool isAr) => SizedBox(
    width: double.infinity,
    height: 44.h,
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: isDark
            ? AppColors.secondary
            : Theme.of(context).colorScheme.primary,
        foregroundColor: isDark ? Colors.black : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
        elevation: 0,
      ),
      onPressed: isSaving ? null : onSave,
      child: isSaving
          ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: isDark ? Colors.black : Colors.white,
              ),
            )
          : Text(
              isAr ? 'حفظ الإعدادات' : 'Save Settings',
              style: TextStyle(
                fontSize: 13.5.sp,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.black : Colors.white,
              ),
            ),
    ),
  );
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle({required this.bottomMargin});

  final double bottomMargin;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 38.w,
      height: 3.5.h,
      margin: EdgeInsets.only(bottom: bottomMargin.h),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(2.r),
      ),
    ),
  );
}

class _PreferencesTitle extends StatelessWidget {
  const _PreferencesTitle({required this.isDark, required this.isAr});

  final bool isDark;
  final bool isAr;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 2.w),
    child: Text(
      isAr ? 'إعدادات الإشعارات' : 'Notification Settings',
      style: TextStyle(
        fontSize: 15.5.sp,
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.white : Colors.black87,
      ),
    ),
  );
}

class _PreferencesError extends StatelessWidget {
  const _PreferencesError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(12.r),
    margin: EdgeInsets.only(bottom: 14.h),
    decoration: BoxDecoration(
      color: AppColors.roadikRed.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(12.r),
      border: Border.all(color: AppColors.roadikRed.withValues(alpha: 0.3)),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.info_outline_rounded,
          color: AppColors.roadikRed,
          size: 20,
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            message,
            style: TextStyle(fontSize: 11.5.sp, color: AppColors.roadikRed),
          ),
        ),
      ],
    ),
  );
}
