import 'package:dio/dio.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:roadik/core/audio/data/sound_preferences.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/core/notifications/presentation/notification_permission_prompt.dart';
import 'package:roadik/core/utils/app_toast.dart';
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
    extends State<NotificationPreferencesSheet>
    with WidgetsBindingObserver {
  static const Map<String, bool> _defaultValues = {
    SoundPreferences.generalSoundKey: true,
    'notify_leads_in_app': true,
    'notify_leads_email': true,
    'notify_leads_whatsapp': true,
    'notify_leads_live_alert': true,
    'notify_leads_push': true,
    'notify_billing_in_app': true,
    'notify_billing_email': true,
    'notify_billing_whatsapp': true,
  };

  bool _isLoading = true;
  bool _isSaving = false;
  bool _notificationsDenied = false;
  String? _errorMessage;
  Map<String, bool> _values = Map<String, bool>.from(_defaultValues);
  Map<String, dynamic> _capabilities = {};
  Map<String, dynamic> _categories = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadPreferences();
    _checkNotificationPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkNotificationPermission();
    }
  }

  Future<void> _checkNotificationPermission() async {
    final denied = await NotificationPermissionPrompt.isPermissionDenied();
    if (!mounted || _notificationsDenied == denied) return;
    setState(() => _notificationsDenied = denied);
  }

  Future<void> _onEnableNotificationsTap() async {
    await NotificationPermissionPrompt.ensureOrPrompt(
      context,
      userInitiated: true,
    );
    if (mounted) await _checkNotificationPermission();
  }

  Future<void> _loadPreferences() async {
    final localSound = await const SoundPreferences().generalSoundEnabled();
    if (!mounted) return;
    setState(() => _values[SoundPreferences.generalSoundKey] = localSound);
    try {
      final preferences = await widget.repository.getPreferences();
      final enabled = await const SoundPreferences().acceptServerPreferences(
        preferences.values,
      );
      if (!mounted) return;
      final merged = <String, bool>{
        ..._defaultValues,
        ...preferences.values,
        SoundPreferences.generalSoundKey: enabled,
      };
      if (!preferences.emailChannelAvailable) {
        merged['notify_leads_email'] = false;
        merged['notify_billing_email'] = false;
      }
      if (!preferences.leadsWhatsappAvailable) {
        merged['notify_leads_whatsapp'] = false;
      }
      if (!preferences.billingWhatsappAvailable) {
        merged['notify_billing_whatsapp'] = false;
      }
      if (kDebugMode) {
        try {
          debugPrint(
            '[NOTIFICATION SETTINGS PARSED]\n'
            '${const JsonEncoder.withIndent('  ').convert({
              'categories': preferences.categories,
              'capabilities': preferences.capabilities,
              'server_values': preferences.values,
              'merged_values': merged,
            })}',
          );
        } catch (_) {
          debugPrint(
            '[NOTIFICATION SETTINGS PARSED] categories=${preferences.categories} '
            'capabilities=${preferences.capabilities} values=${preferences.values}',
          );
        }
      }
      setState(() {
        _isLoading = false;
        _values = merged;
        _capabilities = Map<String, dynamic>.from(preferences.capabilities);
        _categories = Map<String, dynamic>.from(preferences.categories);
      });
    } catch (error) {
      if (kDebugMode) {
        if (error is DioException) {
          debugPrint(
            '[NOTIFICATION SETTINGS ERROR] status=${error.response?.statusCode} '
            'url=${error.requestOptions.uri} response=${error.response?.data}',
          );
        } else {
          debugPrint('[NOTIFICATION SETTINGS ERROR] $error');
        }
      }
      if (!mounted) return;
      final isAr = Localizations.maybeLocaleOf(context)?.languageCode != 'en';
      setState(() {
        _isLoading = false;
        _errorMessage = _friendlyError(error, isAr: isAr);
      });
    }
  }

  String _friendlyError(Object error, {required bool isAr}) {
    final statusCode = error is DioException
        ? error.response?.statusCode
        : (error is ApiException ? error.statusCode : null);
    if (statusCode == 401) {
      return isAr
          ? 'يرجى تسجيل الدخول أولاً لعرض وتعديل إعدادات الإشعارات.'
          : 'Please sign in first to view and update notification settings.';
    }
    if (error is DioException) {
      return ApiResponseParser.exceptionFromDio(error).message;
    }
    if (error is ApiException) {
      return error.message;
    }
    return isAr
        ? 'تعذر الاتصال بالخادم حالياً، يرجى المحاولة لاحقاً.'
        : 'Unable to reach the server right now. Please try again later.';
  }

  void _changePreference(NotificationPreferenceChange change) {
    setState(() => _values[change.key] = change.value);
    if (change.key == SoundPreferences.generalSoundKey) {
      // Sound remains usable locally while the backend rolls out the field.
      unawaited(const SoundPreferences().setGeneralSoundEnabled(change.value));
    }
  }

  Future<void> _savePreferences() async {
    setState(() => _isSaving = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final brightness = Theme.of(context).brightness;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    try {
      final updated = NotificationPreferences(
        values: _values,
        capabilities: _capabilities,
        categories: _categories,
      );
      final result = await widget.repository.updatePreferences(updated);
      await const SoundPreferences().acceptServerPreferences(result.values);
      if (!mounted) return;
      Navigator.pop(context);
      AppToast.showSuccess(
        context,
        isAr
            ? 'تم حفظ إعدادات الإشعارات بنجاح'
            : 'Notification settings saved successfully',
        messenger: messenger,
        brightness: brightness,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      AppToast.showError(
        context,
        _friendlyError(error, isAr: isAr),
        messenger: messenger,
        brightness: brightness,
      );
    }
  }

  @override
  Widget build(BuildContext context) => NotificationPreferencesContent(
    isLoading: _isLoading,
    isSaving: _isSaving,
    errorMessage: _errorMessage,
    values: _values,
    capabilities: _capabilities,
    categories: _categories,
    onChanged: _changePreference,
    onSave: _savePreferences,
    showPermissionBanner: _notificationsDenied,
    onEnableNotificationsTap: _onEnableNotificationsTap,
  );
}
