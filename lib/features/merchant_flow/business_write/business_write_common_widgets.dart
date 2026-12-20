import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';


InputDecoration buildFieldDeco({
  required BuildContext context,
  required String label,
  IconData? icon,
  String? hint,
  bool isDark = true,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    labelStyle: TextStyle(
      color: isDark ? Colors.white70 : Colors.black54,
      fontSize: 13.sp,
    ),
    hintStyle: TextStyle(
      color: isDark ? Colors.white30 : Colors.black26,
      fontSize: 12.sp,
    ),
    filled: true,
    fillColor: isDark ? const Color(0xFF141720) : const Color(0xFFF7F8FA),
    prefixIcon: icon != null
        ? Icon(
            icon,
            color: isDark ? Colors.white54 : Colors.black45,
            size: 18.sp,
          )
        : null,
    contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(
        color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade300,
      ),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(
        color: isDark ? const Color(0xFF262C3A) : Colors.grey.shade300,
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: const BorderSide(color: AppColors.roadikYellow, width: 1.5),
    ),
  );
}

/// Converts an Egyptian E.164 / normalized number returned by the API
/// (e.g. `+201023817658` or `201023817658`) into national input (`01023817658`)
/// for fields that display a static `+20` prefix, while leaving short hotlines
/// (e.g. `19019`) untouched.
String formatEgyptNationalPhoneInput(String? raw) {
  final trimmed = raw?.trim() ?? '';
  if (trimmed.isEmpty) return '';
  final digitsOnly = trimmed.replaceAll(RegExp(r'[\s\-()]'), '');
  if (digitsOnly.startsWith('+20') && digitsOnly.length >= 11) {
    final rest = digitsOnly.substring(3);
    return rest.startsWith('0') ? rest : '0$rest';
  }
  if (digitsOnly.startsWith('20') &&
      digitsOnly.length >= 11 &&
      digitsOnly.length <= 12) {
    final rest = digitsOnly.substring(2);
    return rest.startsWith('0') ? rest : '0$rest';
  }
  return trimmed;
}

/// Reusable phone input with a fixed `+20` Egypt dial-code pill matching
/// the Roadik web business portal.
class BusinessPhoneWithCountryPrefix extends StatelessWidget {
  const BusinessPhoneWithCountryPrefix({
    super.key,
    required this.fieldKey,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.colors,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final RoadikThemeColors colors;

  @override
  Widget build(BuildContext context) {
    final isDark = colors.isDark;
    final accent = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        SizedBox(height: 5.h),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            children: [
              Container(
                height: 44.h,
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF141720)
                      : const Color(0xFFF7F8FA),
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF262C3A)
                        : Colors.grey.shade300,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('🇪🇬', style: TextStyle(fontSize: 14.sp)),
                    SizedBox(width: 4.w),
                    Text(
                      '+20',
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: TextFormField(
                  key: fieldKey,
                  controller: controller,
                  keyboardType: TextInputType.phone,
                  style: TextStyle(fontSize: 13.sp, color: colors.textPrimary),
                  decoration: InputDecoration(
                    hintText: hint,
                    isDense: true,
                    filled: true,
                    fillColor: isDark
                        ? const Color(0xFF141720)
                        : const Color(0xFFF7F8FA),
                    prefixIcon: Icon(
                      icon,
                      size: 16.sp,
                      color: colors.textSecondary,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 11.h,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: BorderSide(
                        color: isDark
                            ? const Color(0xFF262C3A)
                            : Colors.grey.shade300,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: BorderSide(
                        color: isDark
                            ? const Color(0xFF262C3A)
                            : Colors.grey.shade300,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: BorderSide(color: accent, width: 1.5),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Optional internal contact / hotline field used only by the Roadik team
/// to reach the business owner (`platform_contact_phone`). Never shown to customers.
class BusinessPlatformContactPhoneSection extends StatelessWidget {
  const BusinessPlatformContactPhoneSection({
    super.key,
    required this.controller,
    this.fieldKey = const ValueKey('business-platform-contact-phone-input'),
  });

  final TextEditingController controller;
  final Key fieldKey;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final accent = isDark ? AppColors.roadikYellow : AppColors.roadikRed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                isAr ? 'رقم تواصل فريق روديك' : 'Roadik team contact',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
            ),
            SizedBox(width: 6.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.5.h),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1F2430)
                    : const Color(0xFFEFF1F4),
                borderRadius: BorderRadius.circular(5.r),
              ),
              child: Text(
                isAr ? 'اختياري' : 'Optional',
                style: TextStyle(
                  fontSize: 9.5.sp,
                  fontWeight: FontWeight.w600,
                  color: c.textSecondary,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 5.h),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            children: [
              Container(
                height: 44.h,
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF141720)
                      : const Color(0xFFF7F8FA),
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF262C3A)
                        : Colors.grey.shade300,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('🇪🇬', style: TextStyle(fontSize: 14.sp)),
                    SizedBox(width: 4.w),
                    Text(
                      '+20',
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.bold,
                        color: c.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: TextFormField(
                  key: fieldKey,
                  controller: controller,
                  keyboardType: TextInputType.phone,
                  style: TextStyle(fontSize: 13.sp, color: c.textPrimary),
                  decoration: InputDecoration(
                    hintText: isAr
                        ? 'رقم هاتف للتواصل عند الحاجة'
                        : 'Private phone for Roadik team',
                    hintStyle: TextStyle(
                      color: c.textMuted,
                      fontSize: 11.sp,
                    ),
                    isDense: true,
                    filled: true,
                    fillColor: isDark
                        ? const Color(0xFF141720)
                        : const Color(0xFFF7F8FA),
                    prefixIcon: Icon(
                      Icons.headset_mic_outlined,
                      size: 16.sp,
                      color: c.textSecondary,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 11.h,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: BorderSide(
                        color: isDark
                            ? const Color(0xFF262C3A)
                            : Colors.grey.shade300,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: BorderSide(
                        color: isDark
                            ? const Color(0xFF262C3A)
                            : Colors.grey.shade300,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: BorderSide(color: accent, width: 1.5),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
