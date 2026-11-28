import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';

class BusinessVerificationHeader extends StatelessWidget {
  const BusinessVerificationHeader({
    super.key,
    required this.businessType,
    required this.uploadedCount,
    required this.isSubmitted,
  });

  final String businessType;
  final int uploadedCount;
  final bool isSubmitted;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppStringsCatalog08.business.tr(context),
              style: TextStyle(color: Colors.grey, fontSize: 12.sp),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w),
              child: Icon(
                Icons.chevron_left_rounded,
                color: Colors.grey,
                size: 16.sp,
              ),
            ),
            Text(
              AppStringsCatalog08.verification.tr(context),
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      SizedBox(height: 12.h),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            AppStringsCatalog08.verificationDocuments.tr(context),
            style: TextStyle(
              color: Colors.white,
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '$uploadedCount / 2',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      SizedBox(height: 4.h),
      Text(
        AppStringsCatalog03.demoVerificationNotice.tr(context),
        style: TextStyle(color: Colors.white70, fontSize: 12.sp),
      ),
      SizedBox(height: 16.h),
      if (isSubmitted)
        Container(
          width: double.infinity,
          margin: EdgeInsets.only(bottom: 14.h),
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color: const Color(0xFF302913),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: AppColors.roadikYellow.withValues(alpha: 0.4),
            ),
          ),
          child: Text(
            AppStringsCatalog03.verificationPendingSample.tr(context),
            style: TextStyle(color: Colors.white, fontSize: 12.sp),
          ),
        ),
      Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: const Color(0xFF14171E),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFF262C3A)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStringsCatalog08.documentsChecklist.tr(context),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1F2430),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    businessType,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              '$uploadedCount / 2 ${AppStringsCatalog03.demoDocumentSelected.tr(context)}',
              style: TextStyle(color: Colors.grey, fontSize: 11.5.sp),
            ),
            SizedBox(height: 10.h),
            ClipRRect(
              borderRadius: BorderRadius.circular(4.r),
              child: LinearProgressIndicator(
                value: uploadedCount / 2,
                minHeight: 5.h,
                backgroundColor: const Color(0xFF262C3A),
                color: AppColors.roadikYellow,
              ),
            ),
          ],
        ),
      ),
      SizedBox(height: 16.h),
    ],
  );
}
