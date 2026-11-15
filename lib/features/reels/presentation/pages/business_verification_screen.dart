import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import '../widgets/roadik_top_header.dart';

class BusinessVerificationScreen extends StatefulWidget {
  final String businessType;
  final String businessName;

  const BusinessVerificationScreen({
    super.key,
    this.businessType = 'مركز تلميع وبوليش',
    this.businessName = 'مركز النخبة',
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

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppStrings.demoDocumentSelected.tr(context))),
    );
  }

  void _onSubmitAll() {
    if (!_idFrontUploaded || !_idBackUploaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.documentSidesRequired.tr(context))),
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
              AppStrings.verificationPendingSample.tr(context),
              style: TextStyle(
                color: Colors.white,
                fontSize: 17.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'فريق العمل يراجع المستندات لتفعيل شارة النشاط الموثّق والظهور في الخريطة وشبكة روديك خلال 24 ساعة.',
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
                  backgroundColor: AppColors.roadikYellow,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  AppStrings.closeDialog.tr(context),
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
            // Top Header Bar
            const RoadikTopHeader(showBack: true),

            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                children: [
                  // Breadcrumb Navigation (Screenshot 3)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'النشاط التجاري',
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
                          'التوثيق',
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

                  // Screen Title & Subtitle (Screenshot 3)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'مستندات التوثيق',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '$_uploadedCount / 2',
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
                    AppStrings.demoVerificationNotice.tr(context),
                    style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                  ),
                  SizedBox(height: 16.h),
                  if (_isSubmittedForReview)
                    Container(
                      width: double.infinity,
                      margin: EdgeInsets.only(bottom: 14.h),
                      padding: EdgeInsets.all(12.r),
                      decoration: BoxDecoration(
                        color: const Color(0xFF302913),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: AppColors.roadikYellow.withValues(alpha: .4),
                        ),
                      ),
                      child: Text(
                        AppStrings.verificationPendingSample.tr(context),
                        style: TextStyle(color: Colors.white, fontSize: 12.sp),
                      ),
                    ),

                  // Card 1: قائمة التحقق من المستندات (Screenshot 3)
                  Container(
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: const Color(0xFF14171E),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: const Color(0xFF262C3A),
                        width: 1.0,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'قائمة التحقق من المستندات',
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
                                widget.businessType,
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
                          '$_uploadedCount / 2 ${AppStrings.demoDocumentSelected.tr(context)}',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 11.5.sp,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4.r),
                          child: LinearProgressIndicator(
                            value: _uploadedCount / 2.0,
                            minHeight: 5.h,
                            backgroundColor: const Color(0xFF262C3A),
                            color: AppColors.roadikYellow,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16.h),

                  // Card 2: بطاقة الهوية – الوجه (Screenshot 3 & 4)
                  _buildDocumentCard(
                    title: 'بطاقة الهوية – الوجه',
                    badge: 'مطلوب',
                    isBadgeRequired: true,
                    description:
                        'صورة واضحة للوجه الأمامي لبطاقة المالك أو المفوّض.',
                    aspectRatioText: '3:2 • أفلت أو انقر',
                    specsText:
                        'نسبة ثابتة 3:2 • الحد الأدنى 600×400 • المفضل 1200 × 800 • الحد الأقصى 8 ميغابايت',
                    isUploaded: _idFrontUploaded,
                    onUpload: () => _onUploadDoc(1),
                  ),
                  SizedBox(height: 16.h),

                  // Card 3: بطاقة الهوية – الظهر (Screenshot 4)
                  _buildDocumentCard(
                    title: 'بطاقة الهوية – الظهر',
                    badge: 'مطلوب',
                    isBadgeRequired: true,
                    description: 'صورة واضحة للوجه الخلفي تظهر رقم الهوية.',
                    aspectRatioText: '3:2 • أفلت أو انقر',
                    specsText:
                        'نسبة ثابتة 3:2 • الحد الأدنى 600×400 • المفضل 1200 × 800 • الحد الأقصى 8 ميغابايت',
                    isUploaded: _idBackUploaded,
                    onUpload: () => _onUploadDoc(2),
                  ),
                  SizedBox(height: 16.h),

                  // Card 4: السجل التجاري (Screenshot 1)
                  _buildDocumentCard(
                    title: 'السجل التجاري',
                    badge: 'اختياري',
                    isBadgeRequired: false,
                    description: 'شهادة السجل التجاري الساري للنشاط.',
                    aspectRatioText: '3:4 • أفلت أو انقر',
                    specsText:
                        'نسبة ثابتة 3:4 • الحد الأدنى 450×600 • المفضل 900 × 1200 • الحد الأقصى 8 ميغابايت',
                    isUploaded: _commercialRegUploaded,
                    onUpload: () => _onUploadDoc(3),
                  ),
                  SizedBox(height: 16.h),

                  // Card 5: البطاقة الضريبية (Screenshot 1 & 2)
                  _buildDocumentCard(
                    title: 'البطاقة الضريبية',
                    badge: 'اختياري',
                    isBadgeRequired: false,
                    description:
                        'البطاقة الضريبية أو مستند التسجيل الضريبي عند توفره.',
                    aspectRatioText: '3:4 • أفلت أو انقر',
                    specsText:
                        'نسبة ثابتة 3:4 • الحد الأدنى 450×600 • المفضل 900 × 1200 • الحد الأقصى 8 ميغابايت',
                    isUploaded: _taxCardUploaded,
                    onUpload: () => _onUploadDoc(4),
                  ),
                  SizedBox(height: 24.h),

                  // Submit All Documents Button
                  SizedBox(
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
                      onPressed: _isSubmittedForReview ? null : _onSubmitAll,
                      child: Text(
                        _isSubmittedForReview
                            ? AppStrings.verificationPendingSample.tr(context)
                            : AppStrings.submitDocuments.tr(context),
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Document Upload Card matching Screenshots 3, 4, 1, 2
  Widget _buildDocumentCard({
    required String title,
    required String badge,
    required bool isBadgeRequired,
    required String description,
    required String aspectRatioText,
    required String specsText,
    required bool isUploaded,
    required VoidCallback onUpload,
  }) {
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
            'صورة المستند',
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
                        ? AppStrings.demoDocumentSelected.tr(context)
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
                AppStrings.chooseDocumentPreview.tr(context),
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
                  backgroundColor: AppColors.roadikYellow,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  elevation: 0,
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(AppStrings.demoDataNotice.tr(context)),
                    ),
                  );
                },
                child: Text(
                  AppStrings.saveAsDraft.tr(context),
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
