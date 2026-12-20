import 'package:flutter/material.dart';
import '../app_config/app_bootstrap_service.dart';
import '../utils/app_strings.dart';
import 'app_localization_en_1.dart';
import 'app_localization_en_2.dart';
import 'app_localization_en_3.dart';
import 'app_localization_en_4.dart';
import 'app_localization_en_5.dart';
import 'app_localization_ar_1.dart';
import 'app_localization_ar_2.dart';
import 'app_localization_ar_3.dart';
import 'app_localization_ar_4.dart';
import 'app_localization_ar_5.dart';
import 'vehicle_filter_strings.dart';
import 'sound_strings.dart';
import 'map_filter_strings.dart';
import 'location_strings.dart';
import 'home_vehicle_make_strings.dart';
import 'chat_location_strings.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      ...appLocalizationENPart1,
      ...appLocalizationENPart2,
      ...appLocalizationENPart3,
      ...appLocalizationENPart4,
      ...appLocalizationENPart5,
      ...VehicleFilterStrings.en,
      ...SoundStrings.en,
      ...MapFilterStrings.en,
      ...LocationStrings.en,
      ...HomeVehicleMakeStrings.en,
      ...ChatLocationStrings.en,
    },
    'ar': {
      ...appLocalizationARPart1,
      ...appLocalizationARPart2,
      ...appLocalizationARPart3,
      ...appLocalizationARPart4,
      ...appLocalizationARPart5,
      ...VehicleFilterStrings.ar,
      ...SoundStrings.ar,
      ...MapFilterStrings.ar,
      ...LocationStrings.ar,
      ...HomeVehicleMakeStrings.ar,
      ...ChatLocationStrings.ar,
    },
  };

  String translate(String key) {
    // Dynamic Overrides from AppBootstrapService
    if (key == AppStringsCatalog05.currencyLabel) {
      final symbol = AppBootstrapService.instance.settings.currencySymbol;
      if (symbol != null && symbol.isNotEmpty) return symbol;
    }
    if (key == AppStringsCatalog03.currency) {
      final code = AppBootstrapService.instance.settings.currencyCode;
      if (code != null && code.isNotEmpty) return code;
    }

    if (key == AppStringsCatalog01.appName) {
      final name = AppBootstrapService.instance.settings.appName;
      if (name.isNotEmpty) return name;
    }

    // Dynamic backend and API error response translations
    switch (key) {
      case 'too_many_requests':
      case 'throttle':
        return locale.languageCode == 'ar'
            ? 'تم تجاوز عدد المحاولات المسموح بها. يرجى الانتظار قليلاً.'
            : 'Too many attempts. Please wait a moment and try again.';
      case 'invalid_otp':
      case 'invalid_code':
        return locale.languageCode == 'ar'
            ? 'رمز التحقق غير صحيح أو منتهي الصلاحية.'
            : 'The verification code is invalid or has expired.';
      case 'unauthorized':
      case 'unauthenticated':
        return locale.languageCode == 'ar'
            ? 'جلسة الدخول غير صالحة. يرجى تسجيل الدخول مجددًا.'
            : 'Session expired. Please log in again.';
      case 'server_error':
      case 'internal_server_error':
        return locale.languageCode == 'ar'
            ? 'حدث خطأ في الخادم. يرجى المحاولة لاحقًا.'
            : 'A server error occurred. Please try again later.';
      case 'validation_error':
      case 'invalid_email':
        return locale.languageCode == 'ar'
            ? 'البريد الإلكتروني المدخل غير صالح.'
            : 'The entered email address is invalid.';
      case 'invalid_phone':
        return locale.languageCode == 'ar'
            ? 'رقم الهاتف المدخل غير صالح.'
            : 'The entered phone number is invalid.';
      case 'network_error':
        return locale.languageCode == 'ar'
            ? 'تعذر الاتصال بالإنترنت. يرجى التحقق من اتصالك.'
            : 'Network connection error. Please check your connection.';
    }

    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ar'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(LocalizationsDelegate<AppLocalizations> old) {
    return false;
  }
}

extension StringExtension on String {
  String tr(BuildContext context) {
    return AppLocalizations.of(context)?.translate(this) ?? this;
  }
}
