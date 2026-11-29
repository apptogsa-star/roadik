import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/notifications/presentation/widgets/notification_preference_section_card.dart';

class NotificationPreferencesContent extends StatelessWidget {
  const NotificationPreferencesContent({
    required this.isLoading,
    required this.isSaving,
    required this.errorMessage,
    required this.values,
    required this.onChanged,
    required this.onSave,
    super.key,
  });

  final bool isLoading;
  final bool isSaving;
  final String? errorMessage;
  final Map<String, bool> values;
  final ValueChanged<NotificationPreferenceChange> onChanged;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141720) : Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        border: Border.all(
          color: isDark
              ? const Color(0xFF262C3A)
              : Colors.grey.withValues(alpha: 0.15),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        20.w,
        14.h,
        20.w,
        24.h + MediaQuery.of(context).padding.bottom,
      ),
      child: isLoading
          ? _PreferencesLoadingIndicator()
          : _PreferencesForm(
              isDark: isDark,
              isSaving: isSaving,
              errorMessage: errorMessage,
              values: values,
              onChanged: onChanged,
              onSave: onSave,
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
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      _SheetHandle(bottomMargin: 20),
      SizedBox(height: 20.h),
      const CircularProgressIndicator(color: AppColors.roadikYellow),
      SizedBox(height: 20.h),
      Text(
        'ط¬ط§ط±ظٹ طھط­ظ…ظٹظ„ طھظپط¶ظٹظ„ط§طھ ط§ظ„ظ‚ظ†ظˆط§طھ...',
        style: TextStyle(color: Colors.grey, fontSize: 13.sp),
      ),
      SizedBox(height: 20.h),
    ],
  );
}

class _PreferencesForm extends StatelessWidget {
  const _PreferencesForm({
    required this.isDark,
    required this.isSaving,
    required this.errorMessage,
    required this.values,
    required this.onChanged,
    required this.onSave,
  });

  final bool isDark;
  final bool isSaving;
  final String? errorMessage;
  final Map<String, bool> values;
  final ValueChanged<NotificationPreferenceChange> onChanged;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    physics: const BouncingScrollPhysics(),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SheetHandle(bottomMargin: 16),
        _PreferencesTitle(isDark: isDark),
        SizedBox(height: 20.h),
        if (errorMessage != null) _PreferencesError(message: errorMessage!),
        _leadsSection(),
        SizedBox(height: 16.h),
        _billingSection(),
        SizedBox(height: 24.h),
        _saveButton(context),
      ],
    ),
  );

  Widget _leadsSection() => NotificationPreferenceSectionCard(
    title: 'طھظ†ط¨ظٹظ‡ط§طھ ط§ظ„ط¹ظ…ظ„ط§ط، ط§ظ„ظ…ط­طھظ…ظ„ظٹظ† (Leads & CRM)',
    icon: Icons.groups_rounded,
    iconColor: const Color(0xFF29B6F6),
    isDark: isDark,
    children: [
      _tile('ط¥ط´ط¹ط§ط±ط§طھ ط¯ط§ط®ظ„ ط§ظ„طھط·ط¨ظٹظ‚', 'notify_leads_in_app'),
      _tile(
        'طھظ†ط¨ظٹظ‡ ظ…ط¨ط§ط´ط± ظپظˆط±ظٹ (Live Alert)',
        'notify_leads_live_alert',
      ),
      _tile('ط¥ط´ط¹ط§ط±ط§طھ ط§ظ„ظ‡ط§طھظپ (Push)', 'notify_leads_push'),
      _tile(
        'ط±ط³ط§ط¦ظ„ ط§ظ„ط¨ط±ظٹط¯ ط§ظ„طإظ„ظƒطھط±ظˆظ†ظٹ',
        'notify_leads_email',
      ),
      _tile('ط±ط³ط§ط¦ظ„ ظˆط§طھط³ط§ط¨', 'notify_leads_whatsapp'),
    ],
  );

  Widget _billingSection() => NotificationPreferenceSectionCard(
    title: 'طھظ†ط¨ظٹظ‡ط§طھ ط§ظ„ظپظˆطھط±ط© ظˆط§ظ„ط§ط´طھط±ط§ظƒط§طھ (Billing)',
    icon: Icons.receipt_long_rounded,
    iconColor: AppColors.roadikYellow,
    isDark: isDark,
    children: [
      _tile('ط¥ط´ط¹ط§ط±ط§طھ ط¯ط§ط®ظ„ ط§ظ„طھط·ط¨ظٹظ‚', 'notify_billing_in_app'),
      _tile(
        'ظپظˆط§طھظٹط± ط¨ط§ظ„ط¨ط±ظٹط¯ ط§ظ„طإظ„ظƒطھط±ظˆظ†ظٹ',
        'notify_billing_email',
      ),
      _tile(
        'طھظ†ط¨ظٹظ‡ط§طھ ظˆط§طھط³ط§ط¨ ظ„ظ„ظپظˆطھط±ط©',
        'notify_billing_whatsapp',
      ),
    ],
  );

  Widget _tile(String title, String keyName) =>
      NotificationPreferenceSwitchTile(
        title: title,
        value: values[keyName] ?? false,
        isDark: isDark,
        onChanged: (value) =>
            onChanged(NotificationPreferenceChange(keyName, value)),
      );

  Widget _saveButton(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 48.h,
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
        elevation: 0,
      ),
      onPressed: isSaving ? null : onSave,
      child: isSaving
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: Colors.black,
              ),
            )
          : Text(
              'ط­ظپط¸ ط§ظ„طھظپط¶ظٹظ„ط§طھ',
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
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
      width: 44.w,
      height: 4.h,
      margin: EdgeInsets.only(bottom: bottomMargin.h),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(2.r),
      ),
    ),
  );
}

class _PreferencesTitle extends StatelessWidget {
  const _PreferencesTitle({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        padding: EdgeInsets.all(8.r),
        decoration: BoxDecoration(
          color: AppColors.roadikYellow.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: const Icon(
          Icons.tune_rounded,
          color: AppColors.roadikYellow,
          size: 20,
        ),
      ),
      SizedBox(width: 10.w),
      Expanded(
        child: Text(
          'طھظپط¶ظٹظ„ط§طھ ظ‚ظ†ظˆط§طھ ط§ظ„طإظ„ط¥ط´ط¹ط§ط±ط§طھ',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
      ),
    ],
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
