import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/custom_dropdown.dart';

import 'business_map_pin_picker.dart';
import 'business_write_common_widgets.dart';
import 'business_write_error_widgets.dart';
import 'business_write_models.dart';

class BusinessCreateStepLocationContact extends StatelessWidget {
  const BusinessCreateStepLocationContact({
    super.key,
    required this.regions,
    required this.citiesForSelectedRegion,
    required this.selectedRegionId,
    required this.selectedCityId,
    required this.onRegionChanged,
    required this.onCityChanged,
    required this.addressController,
    required this.placeSearchController,
    required this.onSearchChanged,
    required this.onSearchSubmit,
    required this.suggestions,
    required this.onSelectSuggestion,
    required this.onPlacePinFromAddress,
    required this.onUseMyLocation,
    required this.latitude,
    required this.longitude,
    required this.onCoordinatesChanged,
    required this.geocoding,
    this.geocodeStatus,
    required this.phoneController,
    required this.whatsappController,
    required this.notifyInApp,
    required this.notifyEmail,
    required this.notifyWhatsapp,
    required this.userEmail,
    required this.hasAccountPhone,
    required this.onNotifyInAppChanged,
    required this.onNotifyEmailChanged,
    required this.onNotifyWhatsappChanged,
    required this.inputDecoration,
    this.errorText,
  });

  final List<BusinessRegionOption> regions;
  final List<BusinessOption> citiesForSelectedRegion;
  final String? selectedRegionId;
  final String? selectedCityId;
  final ValueChanged<String?> onRegionChanged;
  final ValueChanged<String?> onCityChanged;
  final TextEditingController addressController;
  final TextEditingController placeSearchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchSubmit;
  final List<BusinessGeocodeSuggestion> suggestions;
  final ValueChanged<BusinessGeocodeSuggestion> onSelectSuggestion;
  final VoidCallback onPlacePinFromAddress;
  final VoidCallback onUseMyLocation;
  final double? latitude;
  final double? longitude;
  final void Function(double lat, double lng) onCoordinatesChanged;
  final bool geocoding;
  final String? geocodeStatus;
  final TextEditingController phoneController;
  final TextEditingController whatsappController;
  final bool notifyInApp;
  final bool notifyEmail;
  final bool notifyWhatsapp;
  final String? userEmail;
  final bool hasAccountPhone;
  final ValueChanged<bool> onNotifyInAppChanged;
  final ValueChanged<bool> onNotifyEmailChanged;
  final ValueChanged<bool> onNotifyWhatsappChanged;
  final InputDecoration Function({
    required String label,
    IconData? icon,
    String? hint,
  })
  inputDecoration;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final accent = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final hasRegions = regions.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                isAr ? 'الموقع والاتصال' : 'Location & contact',
                style: TextStyle(
                  fontSize: 15.5.sp,
                  fontWeight: FontWeight.bold,
                  color: c.textPrimary,
                ),
              ),
            ),
            Text(
              '3 / 4',
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: c.textSecondary,
              ),
            ),
          ],
        ),
        SizedBox(height: 2.h),
        Text(
          isAr
              ? 'بيانات فرعك الأول ووسائل التواصل مع العملاء.'
              : 'Your first branch details and customer contact info.',
          style: TextStyle(fontSize: 10.5.sp, color: c.textSecondary),
        ),
        SizedBox(height: 10.h),
        Container(
          key: const ValueKey('business-main-location-notice'),
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF171B26) : const Color(0xFFF0F4FF),
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: isDark ? const Color(0xFF262F44) : const Color(0xFFD6E2FF),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 15.sp,
                color: accent,
              ),
              SizedBox(width: 7.w),
              Expanded(
                child: Text(
                  AppStringsCatalog11.mainLocationAddBranchesLaterNotice.tr(
                    context,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 10.h),
        if (errorText != null) InlineError(errorText!),
        if (hasRegions) ...[
          CustomDropdown<String>(
            key: const ValueKey('business-governorate-dropdown'),
            value: regions.any((r) => r.id == selectedRegionId)
                ? selectedRegionId
                : null,
            hint: isAr ? 'اختر المحافظة *' : 'Select governorate *',
            sheetTitle: isAr ? 'المحافظة' : 'Governorate',
            prefixIcon: Icons.map_outlined,
            isSearchable: true,
            searchHint: isAr ? 'ابحث عن محافظة...' : 'Search governorate...',
            fillColor: isDark
                ? const Color(0xFF141720)
                : const Color(0xFFF7F8FA),
            borderColor: isDark ? const Color(0xFF262C3A) : Colors.grey.shade300,
            borderRadius: BorderRadius.circular(10.r),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 14.w,
              vertical: 12.h,
            ),
            roadikItems: [
              for (final r in regions)
                RoadikDropdownItem<String>(value: r.id, label: r.name),
            ],
            onChanged: onRegionChanged,
          ),
          SizedBox(height: 10.h),
        ],
        CustomDropdown<String>(
          key: const ValueKey('business-city-dropdown'),
          value: citiesForSelectedRegion.any((item) => item.id == selectedCityId)
              ? selectedCityId
              : null,
          enabled: !hasRegions || selectedRegionId != null,
          hint: isAr ? 'اختر المنطقة *' : 'Select district *',
          sheetTitle: isAr ? 'المنطقة' : 'District',
          prefixIcon: Icons.location_city_outlined,
          isSearchable: true,
          searchHint: isAr ? 'ابحث عن منطقة...' : 'Search district...',
          fillColor: isDark ? const Color(0xFF141720) : const Color(0xFFF7F8FA),
          borderColor: isDark ? const Color(0xFF262C3A) : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(10.r),
          contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          roadikItems: [
            for (final item in citiesForSelectedRegion)
              RoadikDropdownItem<String>(value: item.id, label: item.name),
          ],
          onChanged: onCityChanged,
        ),
        SizedBox(height: 10.h),
        TextFormField(
          key: const ValueKey('business-address-input'),
          controller: addressController,
          minLines: 1,
          maxLines: 2,
          style: TextStyle(fontSize: 13.sp, color: c.textPrimary),
          decoration: inputDecoration(
            label: isAr
                ? 'عنوان الشارع (اختياري)'
                : 'Street address (Optional)',
            icon: Icons.pin_drop_outlined,
            hint: isAr
                ? 'المبنى والشارع وأقرب معلم'
                : 'Building, street, and nearby landmark',
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          isAr ? 'موقع الخريطة' : 'Map location',
          style: TextStyle(
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
        ),
        SizedBox(height: 6.h),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('business-place-search'),
                controller: placeSearchController,
                onChanged: onSearchChanged,
                onSubmitted: (_) => onSearchSubmit(),
                style: TextStyle(fontSize: 12.5.sp, color: c.textPrimary),
                decoration: inputDecoration(
                  label: isAr
                      ? 'ابحث عن مكان أو عنوان...'
                      : 'Search for a place or address...',
                  icon: Icons.search_rounded,
                ),
              ),
            ),
            SizedBox(width: 8.w),
            SizedBox(
              height: 40.h,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: accent,
                  side: BorderSide(color: accent),
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                onPressed: geocoding ? null : onSearchSubmit,
                child: Text(
                  isAr ? 'بحث' : 'Search',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (suggestions.isNotEmpty) ...[
          SizedBox(height: 6.h),
          Material(
            color: c.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.r),
              side: BorderSide(color: c.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final item in suggestions.take(4))
                  ListTile(
                    dense: true,
                    leading: Icon(
                      Icons.place_outlined,
                      size: 16.sp,
                      color: accent,
                    ),
                    title: Text(
                      item.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5.sp, color: c.textPrimary),
                    ),
                    onTap: () => onSelectSuggestion(item),
                  ),
              ],
            ),
          ),
        ],
        SizedBox(height: 8.h),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const ValueKey('business-geocode-address'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: c.textPrimary,
                  side: BorderSide(color: c.border),
                  minimumSize: Size(0, 34.h),
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9.r),
                  ),
                ),
                onPressed: geocoding ? null : onPlacePinFromAddress,
                icon: Icon(Icons.location_searching_rounded, size: 14.sp),
                label: Text(
                  isAr ? 'من العنوان' : 'From address',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.sp),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: OutlinedButton.icon(
                key: const ValueKey('business-use-my-location'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: accent,
                  side: BorderSide(color: accent.withValues(alpha: 0.6)),
                  minimumSize: Size(0, 34.h),
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9.r),
                  ),
                ),
                onPressed: geocoding ? null : onUseMyLocation,
                icon: Icon(Icons.my_location_rounded, size: 14.sp),
                label: Text(
                  isAr ? 'استخدم موقعي' : 'My location',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (geocodeStatus != null) ...[
          SizedBox(height: 6.h),
          Text(
            geocodeStatus!,
            style: TextStyle(fontSize: 11.sp, color: accent),
          ),
        ],
        SizedBox(height: 8.h),
        BusinessMapPinPreviewCard(
          latitude: latitude,
          longitude: longitude,
          onCoordinatesChanged: onCoordinatesChanged,
        ),
        SizedBox(height: 12.h),
        BusinessPhoneWithCountryPrefix(
          fieldKey: const ValueKey('business-phone-input'),
          controller: phoneController,
          label: isAr ? 'هاتف الفرع' : 'Branch phone',
          hint: isAr ? 'أدخل رقم الهاتف' : 'Enter phone number',
          icon: Icons.phone_outlined,
          colors: c,
        ),
        SizedBox(height: 10.h),
        BusinessPhoneWithCountryPrefix(
          fieldKey: const ValueKey('business-whatsapp-input'),
          controller: whatsappController,
          label: isAr ? 'واتساب الفرع' : 'Branch WhatsApp',
          hint: isAr ? 'أدخل رقم الهاتف' : 'Enter phone number',
          icon: Icons.chat_bubble_outline_rounded,
          colors: c,
        ),
        SizedBox(height: 16.h),
        Material(
          color: c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
            side: BorderSide(color: c.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: EdgeInsets.all(12.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Text(
                isAr ? 'تنبيهات الرسائل' : 'Message alerts',
                style: TextStyle(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.bold,
                  color: c.textPrimary,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                isAr
                    ? 'عندما يتواصل شخص بشأن إعلان أو ملف شخصي.'
                    : 'When someone contacts you about a listing or profile.',
                style: TextStyle(fontSize: 11.sp, color: c.textSecondary),
              ),
              SizedBox(height: 8.h),
              SwitchListTile.adaptive(
                value: notifyInApp,
                onChanged: onNotifyInAppChanged,
                dense: true,
                contentPadding: EdgeInsets.zero,
                activeTrackColor: accent,
                title: Text(
                  isAr ? 'تنبيهات داخل التطبيق' : 'In-app alerts',
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
                subtitle: Text(
                  isAr
                      ? 'تظهر في جرس الإشعارات وصندوق الوارد.'
                      : 'Show in the notification bell and this inbox.',
                  style: TextStyle(fontSize: 11.sp, color: c.textSecondary),
                ),
              ),
              SwitchListTile.adaptive(
                value: notifyEmail,
                onChanged: onNotifyEmailChanged,
                dense: true,
                contentPadding: EdgeInsets.zero,
                activeTrackColor: accent,
                title: Text(
                  isAr ? 'نسخ عبر البريد الإلكتروني' : 'Email copies',
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
                subtitle: Text(
                  userEmail != null && userEmail!.isNotEmpty
                      ? (isAr
                            ? 'أرسل نسخة إلى $userEmail عند حدوث شيء مهم.'
                            : 'Send a copy to $userEmail when something important happens.')
                      : (isAr
                            ? 'أرسل نسخة إلى بريدك الإلكتروني عند حدوث شيء مهم.'
                            : 'Send a copy to your email when something important happens.'),
                  style: TextStyle(fontSize: 11.sp, color: c.textSecondary),
                ),
              ),
              SwitchListTile.adaptive(
                key: const ValueKey('business-notify-whatsapp-switch'),
                value: hasAccountPhone ? notifyWhatsapp : false,
                onChanged: hasAccountPhone ? onNotifyWhatsappChanged : null,
                dense: true,
                contentPadding: EdgeInsets.zero,
                activeTrackColor: accent,
                title: Text(
                  isAr ? 'تنبيهات واتساب' : 'WhatsApp alerts',
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w600,
                    color: hasAccountPhone ? c.textPrimary : c.textMuted,
                  ),
                ),
                subtitle: Text(
                  hasAccountPhone
                      ? (isAr
                            ? 'استلم تنبيهات فورية على واتساب عند وصول استفسار جديد.'
                            : 'Receive instant WhatsApp alerts for new leads.')
                      : (isAr
                            ? 'أضف رقم هاتف إلى حسابك لتفعيل تنبيهات واتساب.'
                            : 'Add a phone number to your account to enable WhatsApp alerts.'),
                  style: TextStyle(fontSize: 11.sp, color: c.textSecondary),
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                isAr
                    ? 'يمكنك تعديلها لاحقًا من إعدادات الإشعارات.'
                    : 'You can change these anytime in Notification settings.',
                style: TextStyle(fontSize: 10.5.sp, color: c.textMuted),
              ),
            ],
          ),
          ),
        ),
      ],
    );
  }
}
