import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/roadik_object_dropdown.dart';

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
          RoadikObjectDropdown<String>(
            items: categories,
            value: selectedCategory,
            hint: AppStringsCatalog10.chooseATopic.tr(context),
            keyOf: (item) => item,
            labelOf: (item) => _categoryLabel(context, item),
            iconOf: (item) => Icon(
              _categoryIcon(item),
              size: 16.sp,
              color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
            ),
            fillColor: inputBg,
            borderColor: borderColor,
            onChanged: (value) {
              if (value != null) onCategoryChanged(value);
            },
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
                borderSide: BorderSide(
                  color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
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
                borderSide: BorderSide(
                  color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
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
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: isDark ? Colors.black : Colors.white,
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
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: isDark ? Colors.black : Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.send_rounded,
                          size: 18.sp,
                          color: isDark ? Colors.black : Colors.white,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'إرسال طلب الدعم',
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.black : Colors.white,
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
