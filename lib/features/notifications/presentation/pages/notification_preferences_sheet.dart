import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/notifications/domain/entities/notification_models.dart';
import 'package:roadik/features/notifications/domain/repositories/notification_repository.dart';
import 'package:roadik/features/notifications/presentation/widgets/notification_preferences_content.dart';

class NotificationPreferencesSheet extends StatefulWidget {
  const NotificationPreferencesSheet({required this.repository, super.key});

  final NotificationRepository repository;

  @override
  State<NotificationPreferencesSheet> createState() =>
      _NotificationPreferencesSheetState();
}

class _NotificationPreferencesSheetState
    extends State<NotificationPreferencesSheet> {
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;
  Map<String, bool> _values = {
    'notify_leads_in_app': true,
    'notify_leads_email': true,
    'notify_leads_whatsapp': true,
    'notify_leads_live_alert': true,
    'notify_leads_push': true,
    'notify_billing_in_app': true,
    'notify_billing_email': true,
    'notify_billing_whatsapp': true,
  };
  Map<String, dynamic> _capabilities = {};
  Map<String, dynamic> _categories = {};

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final preferences = await widget.repository.getPreferences();
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _values = Map<String, bool>.from(preferences.values);
        _capabilities = Map<String, dynamic>.from(preferences.capabilities);
        _categories = Map<String, dynamic>.from(preferences.categories);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.toString();
      });
    }
  }

  void _changePreference(NotificationPreferenceChange change) {
    setState(() => _values[change.key] = change.value);
  }

  Future<void> _savePreferences() async {
    setState(() => _isSaving = true);
    try {
      final updated = NotificationPreferences(
        values: _values,
        capabilities: _capabilities,
        categories: _categories,
      );
      await widget.repository.updatePreferences(updated);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: AppColors.roadikYellow,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'طھظ… ط­ظپط¸ طھظپط¶ظٹظ„ط§طھ ظ‚ظ†ظˆط§طھ ط§ظ„ط¥ط´ط¹ط§ط±ط§طھ ط¨ظ†ط¬ط§ط­',
              ),
            ],
          ),
          backgroundColor: const Color(0xFF1E222D),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.r),
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ظپط´ظ„ ط­ظپط¸ ط§ظ„طھظپط¶ظٹظ„ط§طھ: $error'),
          backgroundColor: AppColors.roadikRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.r),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => NotificationPreferencesContent(
    isLoading: _isLoading,
    isSaving: _isSaving,
    errorMessage: _errorMessage,
    values: _values,
    onChanged: _changePreference,
    onSave: _savePreferences,
  );
}
