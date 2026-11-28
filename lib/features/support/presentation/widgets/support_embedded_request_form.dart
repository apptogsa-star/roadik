import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'support_email_fallback.dart';

class SupportEmbeddedRequestForm extends StatelessWidget {
  const SupportEmbeddedRequestForm({
    super.key,
    required this.subjectController,
    required this.bodyController,
    required this.category,
    required this.isSubmitting,
    required this.isDark,
    required this.onCategoryChanged,
    required this.onSubmit,
    required this.onEmail,
  });

  final TextEditingController subjectController;
  final TextEditingController bodyController;
  final String category;
  final bool isSubmitting;
  final bool isDark;
  final ValueChanged<String> onCategoryChanged;
  final VoidCallback onSubmit;
  final ValueChanged<String> onEmail;

  @override
  Widget build(BuildContext context) {
    final inputBg = isDark ? const Color(0xFF1E2129) : const Color(0xFFF8FAFC);
    final borderColor = isDark
        ? const Color(0xFF2A2E39)
        : const Color(0xFFE2E8F0);

    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF18181B) : Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: AppColors.roadikYellow.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.headset_mic_rounded,
                  size: 26.sp,
                  color: AppColors.roadikYellow,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStringsCatalog10.messageRoadikTeam.tr(context),
                      style: TextStyle(
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'أخبرنا بما تحتاجه وسنتابع معك ونرد على طلبك مباشرة',
                      style: TextStyle(fontSize: 11.sp, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 18.h),
          Text(
            AppStringsCatalog10.chooseATopic.tr(context),
            style: TextStyle(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
          SizedBox(height: 6.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            decoration: BoxDecoration(
              color: inputBg,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: borderColor),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: category,
                isExpanded: true,
                dropdownColor: isDark ? const Color(0xFF1E2129) : Colors.white,
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 20.sp,
                  color: Colors.grey,
                ),
                items: [
                  DropdownMenuItem(
                    value: 'billing',
                    child: Text(
                      AppStringsCatalog10.topicBilling.tr(context),
                      style: TextStyle(fontSize: 12.5.sp),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'account',
                    child: Text(
                      AppStringsCatalog10.topicAccount.tr(context),
                      style: TextStyle(fontSize: 12.5.sp),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'verification',
                    child: Text(
                      AppStringsCatalog10.topicVerification.tr(context),
                      style: TextStyle(fontSize: 12.5.sp),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'report',
                    child: Text(
                      AppStringsCatalog10.topicReport.tr(context),
                      style: TextStyle(fontSize: 12.5.sp),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'other',
                    child: Text(
                      AppStringsCatalog10.topicOther.tr(context),
                      style: TextStyle(fontSize: 12.5.sp),
                    ),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) onCategoryChanged(value);
                },
              ),
            ),
          ),
          SizedBox(height: 14.h),
          Text(
            AppStringsCatalog10.subjectLabel.tr(context),
            style: TextStyle(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
          SizedBox(height: 6.h),
          TextFormField(
            key: const ValueKey('support-subject-input'),
            controller: subjectController,
            maxLength: 160,
            decoration: InputDecoration(
              hintText: AppStringsCatalog10.subjectPlaceholder.tr(context),
              counterText: '',
              hintStyle: TextStyle(fontSize: 12.sp, color: Colors.grey),
              filled: true,
              fillColor: inputBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(
                  color: AppColors.roadikYellow,
                  width: 1.5,
                ),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 12.h,
              ),
            ),
          ),
          SizedBox(height: 14.h),
          Text(
            AppStringsCatalog10.messageLabel.tr(context),
            style: TextStyle(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
          SizedBox(height: 6.h),
          TextFormField(
            key: const ValueKey('support-body-input'),
            controller: bodyController,
            maxLines: 4,
            maxLength: 10000,
            decoration: InputDecoration(
              hintText: AppStringsCatalog10.messagePlaceholder.tr(context),
              counterText: '',
              hintStyle: TextStyle(fontSize: 12.sp, color: Colors.grey),
              filled: true,
              fillColor: inputBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(
                  color: AppColors.roadikYellow,
                  width: 1.5,
                ),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 12.h,
              ),
            ),
          ),
          SizedBox(height: 18.h),
          SizedBox(
            height: 48.h,
            child: ElevatedButton(
              key: const ValueKey('support-submit-btn'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.roadikYellow,
                foregroundColor: const Color(0xFF18181B),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 1,
              ),
              onPressed: isSubmitting ? null : onSubmit,
              child: isSubmitting
                  ? SizedBox(
                      width: 20.r,
                      height: 20.r,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF18181B),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.send_rounded,
                          size: 18.sp,
                          color: const Color(0xFF18181B),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'إرسال طلب الدعم',
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF18181B),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          SizedBox(height: 18.h),
          SupportEmailFallback(
            onTap: () => onEmail(SupportEmailFallback.email),
          ),
        ],
      ),
    );
  }
}
