import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';

class BusinessVerificationDocumentCard extends StatelessWidget {
  const BusinessVerificationDocumentCard({
    super.key,
    required this.title,
    required this.badge,
    required this.isBadgeRequired,
    required this.description,
    required this.aspectRatioText,
    required this.specsText,
    required this.isUploaded,
    required this.onUpload,
  });

  final String title;
  final String badge;
  final bool isBadgeRequired;
  final String description;
  final String aspectRatioText;
  final String specsText;
  final bool isUploaded;
  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row with Title & Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.5.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: isBadgeRequired
                      ? const Color(0xFF381F14)
                      : const Color(0xFF1E2430),
                  borderRadius: BorderRadius.circular(6.r),
                  border: Border.all(
                    color: isBadgeRequired
                        ? const Color(0xFF78350F)
                        : Colors.white12,
                  ),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    color: isBadgeRequired
                        ? const Color(0xFFFBBF24)
                        : Colors.grey,
                    fontSize: 10.5.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),

          // Description
          Text(
            description,
            style: TextStyle(color: Colors.white70, fontSize: 11.5.sp),
          ),
          SizedBox(height: 14.h),

          Text(
            AppStringsCatalog08.documentImage.tr(context),
            style: TextStyle(
              color: Colors.grey,
              fontSize: 11.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),

          // Upload Box (Screenshot 3, 4, 1, 2)
          GestureDetector(
            onTap: onUpload,
            child: Container(
              height: 120.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF1B202B),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: isUploaded
                      ? const Color(0xFF10B981)
                      : const Color(0xFF283142),
                  width: 1.2,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isUploaded
                        ? Icons.check_circle_rounded
                        : Icons.crop_original_rounded,
                    color: isUploaded ? const Color(0xFF10B981) : Colors.grey,
                    size: 34.sp,
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    isUploaded
                        ? AppStringsCatalog03.demoDocumentSelected.tr(context)
                        : aspectRatioText,
                    style: TextStyle(
                      color: isUploaded ? const Color(0xFF10B981) : Colors.grey,
                      fontSize: 11.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 8.h),

          // Specs text (Screenshot 4, 1, 2)
          Text(
            specsText,
            style: TextStyle(color: Colors.grey, fontSize: 10.sp),
          ),
          SizedBox(height: 14.h),

          // Red Full-Width Button: رفع صورة (Screenshot 4, 1, 2)
          SizedBox(
            width: double.infinity,
            height: 40.h,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.roadikRed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                elevation: 0,
              ),
              onPressed: onUpload,
              child: Text(
                AppStringsCatalog03.chooseDocumentPreview.tr(context),
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SizedBox(height: 10.h),

          // Small Yellow Button: حفظ المستند (Screenshot 4, 1, 2)
          Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              height: 34.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  elevation: 0,
                ),
                onPressed: () {
                  AppToast.showInfo(
                    context,
                    AppStringsCatalog02.demoDataNotice.tr(context),
                  );
                },
                child: Text(
                  AppStringsCatalog02.saveAsDraft.tr(context),
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
