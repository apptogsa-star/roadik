import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/reels/presentation/widgets/business_verification_header.dart';
import 'package:roadik/features/reels/presentation/widgets/business_verification_document_list.dart';

import 'package:roadik/core/utils/app_toast.dart';
import '../widgets/roadik_top_header.dart';

class BusinessVerificationScreen extends StatefulWidget {
  final String businessType;
  final String businessName;

  const BusinessVerificationScreen({
    super.key,
    this.businessType = '',
    this.businessName = '',
  });

  @override
  State<BusinessVerificationScreen> createState() =>
      _BusinessVerificationScreenState();
}

class _BusinessVerificationScreenState
    extends State<BusinessVerificationScreen> {
  int _uploadedCount = 0;
  bool _idFrontUploaded = false;
  bool _idBackUploaded = false;
  bool _commercialRegUploaded = false;
  bool _taxCardUploaded = false;
  bool _isSubmittedForReview = false;

  void _onUploadDoc(int docIndex) {
    setState(() {
      if (docIndex == 1) {
        _idFrontUploaded = true;
      } else if (docIndex == 2) {
        _idBackUploaded = true;
      } else if (docIndex == 3) {
        _commercialRegUploaded = true;
      } else if (docIndex == 4) {
        _taxCardUploaded = true;
      }
      _uploadedCount = (_idFrontUploaded ? 1 : 0) + (_idBackUploaded ? 1 : 0);
    });

    AppToast.showSuccess(
      context,
      AppStringsCatalog03.demoDocumentSelected.tr(context),
    );
  }

  void _onSubmitAll() {
    if (!_idFrontUploaded || !_idBackUploaded) {
      AppToast.showWarning(
        context,
        AppStringsCatalog03.documentSidesRequired.tr(context),
      );
      return;
    }
    setState(() => _isSubmittedForReview = true);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF14171E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60.r,
              height: 60.r,
              decoration: const BoxDecoration(
                color: Color(0xFF342A15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.hourglass_top_rounded,
                color: AppColors.roadikYellow,
                size: 34.sp,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              AppStringsCatalog03.verificationPendingSample.tr(context),
              style: TextStyle(
                color: Colors.white,
                fontSize: 17.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              AppStringsCatalog08.businessVerificationNotice.tr(context),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12.sp,
                height: 1.4,
              ),
            ),
            SizedBox(height: 20.h),
            SizedBox(
              width: double.infinity,
              height: 44.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  AppStringsCatalog03.closeDialog.tr(context),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.sp,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0E12),
      body: SafeArea(
        child: Column(
          children: [
            const RoadikTopHeader(showBack: true),
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                children: [
                  BusinessVerificationHeader(
                    businessType: widget.businessType,
                    uploadedCount: _uploadedCount,
                    isSubmitted: _isSubmittedForReview,
                  ),
                  BusinessVerificationDocumentList(
                    idFrontUploaded: _idFrontUploaded,
                    idBackUploaded: _idBackUploaded,
                    commercialRegisterUploaded: _commercialRegUploaded,
                    taxCardUploaded: _taxCardUploaded,
                    onUpload: _onUploadDoc,
                  ),
                  BusinessVerificationSubmitButton(
                    isSubmitted: _isSubmittedForReview,
                    onSubmit: _onSubmitAll,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
