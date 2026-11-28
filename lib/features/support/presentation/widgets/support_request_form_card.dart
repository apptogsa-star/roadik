import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';

class SupportRequestFormCard extends StatelessWidget {
  const SupportRequestFormCard({
    super.key,
    required this.subjectController,
    required this.bodyController,
    required this.categories,
    required this.selectedCategory,
    required this.isSubmitting,
    required this.isDark,
    required this.onCategoryChanged,
    required this.onSubmit,
  });

  final TextEditingController subjectController;
  final TextEditingController bodyController;
  final List<String> categories;
  final String selectedCategory;
  final bool isSubmitting;
  final bool isDark;
  final ValueChanged<String> onCategoryChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? const Color(0xFF18181B) : Colors.white;
    final inputBg = isDark ? const Color(0xFF1E2129) : const Color(0xFFF8FAFC);
    final borderColor = isDark
        ? const Color(0xFF2A2E39)
        : const Color(0xFFE2E8F0);

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
                value: selectedCategory,
                isExpanded: true,
                dropdownColor: isDark ? const Color(0xFF1E2129) : Colors.white,
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 20.sp,
                  color: Colors.grey,
                ),
                items: categories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Row(
                      children: [
                        Icon(
                          _categoryIcon(category),
                          size: 16.sp,
                          color: AppColors.roadikYellow,
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          _categoryLabel(context, category),
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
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
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return AppStringsCatalog09.fieldRequired.tr(context);
              }
              if (value.trim().length < 4) {
                return AppStringsCatalog10.supportSubjectMin.tr(context);
              }
              if (value.trim().length > 160) {
                return AppStringsCatalog10.supportSubjectMax.tr(context);
              }
              return null;
            },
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
            maxLines: 5,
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
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return AppStringsCatalog09.fieldRequired.tr(context);
              }
              if (value.trim().length < 10) {
                return AppStringsCatalog10.supportMessageMin.tr(context);
              }
              if (value.trim().length > 10000) {
                return AppStringsCatalog10.supportMessageMax.tr(context);
              }
              return null;
            },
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
        ],
      ),
    );
  }

  String _categoryLabel(BuildContext context, String category) {
    return switch (category) {
      'billing' => AppStringsCatalog10.topicBilling.tr(context),
      'account' => AppStringsCatalog10.topicAccount.tr(context),
      'verification' => AppStringsCatalog10.topicVerification.tr(context),
      'report' => AppStringsCatalog10.topicReport.tr(context),
      _ => AppStringsCatalog10.topicOther.tr(context),
    };
  }

  IconData _categoryIcon(String category) {
    return switch (category) {
      'billing' => Icons.receipt_long_rounded,
      'account' => Icons.manage_accounts_rounded,
      'verification' => Icons.verified_user_rounded,
      'report' => Icons.report_problem_rounded,
      _ => Icons.help_outline_rounded,
    };
  }
}
