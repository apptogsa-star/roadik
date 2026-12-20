import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';

import 'business_write_error_widgets.dart';

class BusinessCreateStepDetails extends StatelessWidget {
  const BusinessCreateStepDetails({
    super.key,
    required this.nameController,
    required this.descriptionController,
    required this.inputDecoration,
    this.errorText,
  });

  final TextEditingController nameController;
  final TextEditingController descriptionController;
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
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                isAr ? 'تفاصيل النشاط التجاري' : 'Business details',
                style: TextStyle(
                  fontSize: 15.5.sp,
                  fontWeight: FontWeight.bold,
                  color: c.textPrimary,
                ),
              ),
            ),
            Text(
              '2 / 4',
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
              ? 'يظهر في ملفك العام ونتائج البحث.'
              : 'Shown on your public profile and search results.',
          style: TextStyle(fontSize: 10.5.sp, color: c.textSecondary),
        ),
        SizedBox(height: 12.h),
        if (errorText != null) InlineError(errorText!),
        TextFormField(
          key: const ValueKey('business-name-input'),
          controller: nameController,
          style: TextStyle(fontSize: 13.5.sp, color: c.textPrimary),
          decoration: inputDecoration(
            label: isAr ? 'اسم النشاط التجاري *' : 'Business name *',
            icon: Icons.storefront_outlined,
          ),
        ),
        SizedBox(height: 14.h),
        TextFormField(
          key: const ValueKey('business-description-input'),
          controller: descriptionController,
          minLines: 3,
          maxLines: 5,
          style: TextStyle(fontSize: 13.sp, color: c.textPrimary),
          decoration: inputDecoration(
            label: isAr
                ? 'عن نشاطك التجاري (اختياري)'
                : 'About your business (Optional)',
            icon: Icons.description_outlined,
            hint: isAr
                ? 'اكتب نبذة تعريفية بالنشاط والخدمات التي يقدمها...'
                : 'Describe your services, expertise, and highlights...',
          ),
        ),
      ],
    );
  }
}
