import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/reels/presentation/widgets/business_verification_document_card.dart';

class BusinessVerificationDocumentList extends StatelessWidget {
  const BusinessVerificationDocumentList({
    super.key,
    required this.idFrontUploaded,
    required this.idBackUploaded,
    required this.commercialRegisterUploaded,
    required this.taxCardUploaded,
    required this.onUpload,
  });

  final bool idFrontUploaded;
  final bool idBackUploaded;
  final bool commercialRegisterUploaded;
  final bool taxCardUploaded;
  final ValueChanged<int> onUpload;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      BusinessVerificationDocumentCard(
        title: AppStringsCatalog08.idCardFront.tr(context),
        badge: AppStringsCatalog08.required.tr(context),
        isBadgeRequired: true,
        description: AppStringsCatalog08.idCardFrontDesc.tr(context),
        aspectRatioText: AppStringsCatalog08.ratio32DropOrClick.tr(context),
        specsText: AppStringsCatalog08.ratio32SpecsDesc.tr(context),
        isUploaded: idFrontUploaded,
        onUpload: () => onUpload(1),
      ),
      SizedBox(height: 16.h),
      BusinessVerificationDocumentCard(
        title: AppStringsCatalog08.idCardBack.tr(context),
        badge: AppStringsCatalog08.required.tr(context),
        isBadgeRequired: true,
        description: AppStringsCatalog08.idCardBackDesc.tr(context),
        aspectRatioText: AppStringsCatalog08.ratio32DropOrClick.tr(context),
        specsText: AppStringsCatalog08.ratio32SpecsDesc.tr(context),
        isUploaded: idBackUploaded,
        onUpload: () => onUpload(2),
      ),
      SizedBox(height: 16.h),
      BusinessVerificationDocumentCard(
        title: AppStringsCatalog08.commercialRegister.tr(context),
        badge: AppStringsCatalog06.optional.tr(context),
        isBadgeRequired: false,
        description: AppStringsCatalog08.commercialRegisterDesc.tr(context),
        aspectRatioText: AppStringsCatalog08.ratio34DropOrClick.tr(context),
        specsText: AppStringsCatalog08.ratio34SpecsDesc.tr(context),
        isUploaded: commercialRegisterUploaded,
        onUpload: () => onUpload(3),
      ),
      SizedBox(height: 16.h),
      BusinessVerificationDocumentCard(
        title: AppStringsCatalog08.taxCard.tr(context),
        badge: AppStringsCatalog06.optional.tr(context),
        isBadgeRequired: false,
        description: AppStringsCatalog08.taxCardDesc.tr(context),
        aspectRatioText: AppStringsCatalog08.ratio34DropOrClick.tr(context),
        specsText: AppStringsCatalog08.ratio34SpecsDesc.tr(context),
        isUploaded: taxCardUploaded,
        onUpload: () => onUpload(4),
      ),
      SizedBox(height: 24.h),
    ],
  );
}

class BusinessVerificationSubmitButton extends StatelessWidget {
  const BusinessVerificationSubmitButton({
    super.key,
    required this.isSubmitted,
    required this.onSubmit,
  });

  final bool isSubmitted;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 24.h),
    child: SizedBox(
      width: double.infinity,
      height: 46.h,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.roadikYellow,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.r),
          ),
          elevation: 0,
        ),
        onPressed: isSubmitted ? null : onSubmit,
        child: Text(
          isSubmitted
              ? AppStringsCatalog03.verificationPendingSample.tr(context)
              : AppStringsCatalog03.submitDocuments.tr(context),
          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
        ),
      ),
    ),
  );
}
