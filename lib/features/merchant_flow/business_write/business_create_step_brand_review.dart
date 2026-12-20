import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/core/utils/app_colors.dart';

class BusinessCreateStepBrandReview extends StatelessWidget {
  const BusinessCreateStepBrandReview({
    super.key,
    required this.logoPath,
    required this.coverPath,
    required this.onPickLogo,
    required this.onPickCover,
    required this.onRemoveLogo,
    required this.onRemoveCover,
    required this.selectedTypeName,
    required this.specialty,
    required this.businessName,
    required this.locationLabel,
    required this.contactNumber,
  });

  final String? logoPath;
  final String? coverPath;
  final VoidCallback onPickLogo;
  final VoidCallback onPickCover;
  final VoidCallback onRemoveLogo;
  final VoidCallback onRemoveCover;
  final String selectedTypeName;
  final String specialty;
  final String businessName;
  final String locationLabel;
  final String contactNumber;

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
            Expanded(
              child: Text(
                isAr ? 'العلامة والمراجعة' : 'Brand & review',
                style: TextStyle(
                  fontSize: 15.5.sp,
                  fontWeight: FontWeight.bold,
                  color: c.textPrimary,
                ),
              ),
            ),
            Text(
              '4 / 4',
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
              ? 'الصور اختيارية ويمكن تعديلها لاحقًا.'
              : 'Images are optional and can be added later.',
          style: TextStyle(fontSize: 10.5.sp, color: c.textSecondary),
        ),
        SizedBox(height: 10.h),
        // Cover photo (9:4)
        Container(
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isAr
                          ? 'صورة الغلاف (اختياري)'
                          : 'Cover photo (Optional)',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  if (coverPath != null)
                    TextButton(
                      onPressed: onRemoveCover,
                      child: Text(
                        isAr ? 'إزالة' : 'Remove',
                        style: const TextStyle(color: AppColors.roadikRed),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 6.h),
              InkWell(
                key: const ValueKey('business-pick-cover'),
                onTap: onPickCover,
                borderRadius: BorderRadius.circular(12.r),
                child: coverPath != null
                    ? AspectRatio(
                        aspectRatio: 9 / 4,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: accent),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.file(File(coverPath!), fit: BoxFit.cover),
                        ),
                      )
                    : Container(
                        height: 112.h,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF141720)
                              : const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: c.border),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.panorama_outlined,
                                size: 24.sp,
                                color: accent,
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                isAr
                                    ? '9:4 · اضغط لاختيار وضبط الغلاف'
                                    : '9:4 · Tap to pick & crop cover',
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  color: c.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
              SizedBox(height: 5.h),
              Text(
                isAr
                    ? 'بانر علوي · نسبة ثابتة 9:4 · المفضّل 900×400 · الحد الأقصى 8 ميغابايت'
                    : 'Header banner · Fixed 9:4 · 900×400 recommended · max 8 MB',
                style: TextStyle(fontSize: 10.sp, color: c.textSecondary),
              ),
            ],
          ),
        ),
        SizedBox(height: 10.h),
        // Logo (1:1)
        Container(
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: c.border),
          ),
          child: Row(
            children: [
              InkWell(
                key: const ValueKey('business-pick-logo'),
                onTap: onPickLogo,
                borderRadius: BorderRadius.circular(12.r),
                child: Container(
                  width: 68.r,
                  height: 68.r,
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF141720)
                        : const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: logoPath != null ? accent : c.border,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: logoPath != null
                      ? Image.file(File(logoPath!), fit: BoxFit.cover)
                      : Center(
                          child: FaIcon(
                            FontAwesomeIcons.store,
                            color: accent,
                            size: 24.sp,
                          ),
                        ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAr ? 'الشعار (اختياري)' : 'Logo (Optional)',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                        color: c.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      isAr
                          ? 'مربع 1:1 · المفضّل 512×512 · الحد الأقصى 5 ميغابايت'
                          : 'Square 1:1 · 512×512 recommended · max 5 MB',
                      style: TextStyle(fontSize: 10.sp, color: c.textSecondary),
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Flexible(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: accent,
                              side: BorderSide(
                                color: accent.withValues(alpha: 0.6),
                              ),
                              minimumSize: Size(0, 34.h),
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 6.h,
                              ),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9.r),
                              ),
                            ),
                            onPressed: onPickLogo,
                            icon: Icon(Icons.upload_rounded, size: 14.sp),
                            label: Text(
                              logoPath == null
                                  ? (isAr ? 'رفع الشعار' : 'Upload logo')
                                  : (isAr ? 'تغيير الشعار' : 'Change logo'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        if (logoPath != null) ...[
                          SizedBox(width: 6.w),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.roadikRed,
                              size: 18,
                            ),
                            onPressed: onRemoveLogo,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),
        // Review Summary Card
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: accent.withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.fact_check_outlined, color: accent, size: 18.sp),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      isAr ? 'المراجعة قبل الإنشاء' : 'Review before creating',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              Divider(color: c.divider, height: 18.h),
              _ReviewRow(
                label: isAr ? 'نوع النشاط التجاري' : 'Business type',
                value: selectedTypeName.isEmpty ? '—' : selectedTypeName,
                colors: c,
              ),
              _ReviewRow(
                label: isAr ? 'تخصصك' : 'Specialty',
                value: specialty.isEmpty ? '—' : specialty,
                colors: c,
              ),
              _ReviewRow(
                label: isAr ? 'اسم النشاط التجاري' : 'Business name',
                value: businessName.isEmpty ? '—' : businessName,
                colors: c,
              ),
              if (locationLabel.isNotEmpty)
                _ReviewRow(
                  label: isAr ? 'الموقع' : 'Location',
                  value: locationLabel,
                  colors: c,
                ),
              _ReviewRow(
                label: isAr ? 'رقم الاتصال' : 'Contact number',
                value: contactNumber.isEmpty ? '—' : contactNumber,
                colors: c,
                valueDirection: contactNumber.isEmpty
                    ? null
                    : TextDirection.ltr,
              ),
              _ReviewRow(
                label: isAr ? 'رابط الملف الشخصي' : 'Profile link',
                value: isAr
                    ? 'يُنشأ تلقائيًا من اسم نشاطك، ويمكنك تعديله لاحقًا من الإعدادات.'
                    : 'Created automatically from your business name. You can customize it later in profile settings.',
                colors: c,
                isLast: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.label,
    required this.value,
    required this.colors,
    this.valueDirection,
    this.isLast = false,
  });

  final String label;
  final String value;
  final RoadikThemeColors colors;
  final TextDirection? valueDirection;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112.w,
            child: Text(
              label,
              style: TextStyle(fontSize: 11.5.sp, color: colors.textSecondary),
            ),
          ),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                textDirection: valueDirection,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
