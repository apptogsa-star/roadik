import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/merchant_flow/domain/entities/public_business_demo.dart';

class WebReelPreviewCard extends StatelessWidget {
  const WebReelPreviewCard({
    super.key,
    required this.title,
    required this.thumbnailPath,
    required this.onTap,
  });

  final String title;
  final String thumbnailPath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    key: key,
    onTap: onTap,
    borderRadius: BorderRadius.circular(12.r),
    child: Container(
      width: 95.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFF262C3A), width: 0.8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(thumbnailPath, fit: BoxFit.cover),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.85),
                  ],
                ),
              ),
            ),
            Center(
              child: Container(
                width: 32.r,
                height: 32.r,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white30, width: 1.0),
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 20.sp,
                ),
              ),
            ),
            Positioned(
              bottom: 6.h,
              left: 6.w,
              right: 6.w,
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9.5.sp,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class BusinessServiceCard extends StatelessWidget {
  const BusinessServiceCard({
    super.key,
    required this.service,
    required this.onTap,
  });

  final DemoBusinessService service;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFF1B1E26),
    borderRadius: BorderRadius.circular(12.r),
    child: InkWell(
      key: ValueKey('request-service-${service.id}'),
      borderRadius: BorderRadius.circular(12.r),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(12.r),
        child: Row(
          children: [
            Icon(
              service.requiresAppointment
                  ? Icons.event_available_outlined
                  : Icons.miscellaneous_services_outlined,
              color: AppColors.roadikYellow,
              size: 18.sp,
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.titleKey.tr(context),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    service.descriptionKey.tr(context),
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 10.5.sp,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: AppColors.roadikYellow.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                AppStringsCatalog07.orderServiceAction.tr(context),
                style: TextStyle(
                  color: AppColors.roadikYellow,
                  fontSize: 10.5.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class RequestTextField extends StatelessWidget {
  const RequestTextField({
    super.key,
    required this.initialValue,
    required this.onChanged,
    required this.label,
    required this.hint,
    this.requiredField = false,
    this.maxLines = 1,
  });

  final String initialValue;
  final ValueChanged<String> onChanged;
  final String label;
  final String hint;
  final bool requiredField;
  final int maxLines;

  @override
  Widget build(BuildContext context) => TextFormField(
    initialValue: initialValue,
    onChanged: onChanged,
    maxLines: maxLines,
    style: const TextStyle(color: Colors.white),
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: Colors.white70),
      hintStyle: const TextStyle(color: Colors.white54),
      filled: true,
      fillColor: const Color(0xFF1B202B),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Color(0xFF343B49)),
      ),
    ),
    validator: requiredField
        ? (value) => value == null || value.trim().isEmpty
              ? AppStringsCatalog01.requiredField.tr(context)
              : null
        : null,
  );
}

class AppointmentPickerField extends StatelessWidget {
  const AppointmentPickerField({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final String hint;
  final String value;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(color: Colors.white70)),
      SizedBox(height: 6.h),
      SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 18.sp),
          label: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value.isEmpty ? hint : value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            alignment: AlignmentDirectional.centerStart,
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 13.h),
            side: const BorderSide(color: Color(0xFF343B49)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
        ),
      ),
    ],
  );
}

class ServiceRequestDetails {
  const ServiceRequestDetails({required this.message});

  final String message;
}
