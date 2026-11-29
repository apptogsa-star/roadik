import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shimmer/shimmer.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/widgets/verified_badge.dart';
import 'business_write_api.dart';
import 'business_write_error_widgets.dart';


class BusinessVerificationDocumentsScreen extends StatefulWidget {
  const BusinessVerificationDocumentsScreen({super.key, required this.api});
  final BusinessWriteApi api;
  @override
  State<BusinessVerificationDocumentsScreen> createState() =>
      _BusinessVerificationDocumentsScreenState();
}

class _BusinessVerificationDocumentsScreenState
    extends State<BusinessVerificationDocumentsScreen> {
  BusinessVerification? _verification;
  bool _loading = true;
  bool _working = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final value = await widget.api.getVerification();
      if (mounted) setState(() => _verification = value);
    } catch (error) {
      if (mounted) {
        setState(() => _error = businessErrorText(error, context: context));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _upload(BusinessDocument document) async {
    if (_working || _verification?.canUpload != true) return;
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image == null || !mounted) return;
    setState(() => _working = true);
    try {
      await widget.api.uploadDocument(document.slug, image.path);
      await _load();
    } catch (error) {
      if (mounted) {
        setState(() => _error = businessErrorText(error, context: context));
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _submit() async {
    if (_working || _verification?.canSubmit != true) return;
    setState(() => _working = true);
    try {
      await widget.api.submitVerification();
      await _load();
    } catch (error) {
      if (mounted) {
        setState(() => _error = businessErrorText(error, context: context));
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) => _buildVerificationScreen(context);
}


extension _BusinessVerificationScreenUi
    on _BusinessVerificationDocumentsScreenState {
  Widget _buildVerificationScreen(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.of(context).surface,
      appBar: MainAppbar(
        title: AppStringsCatalog08.verification.tr(context),
        backBtn: true,
        showBottomBorder: true,
      ),
      body: _loading && _verification == null
          ? _buildVerificationShimmer(isDark)
          : _error != null && _verification == null
          ? BusinessError(message: _error!, onRetry: _load)
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                children: [
                  if (_error != null) InlineError(_error!),

                  // Verification Status Card
                  _buildStatusCard(isDark),
                  SizedBox(height: 16.h),

                  // Section Title
                  Text(
                    'المستندات المطلوبة للتوثيق',
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10.h),

                  // Document Cards
                  for (final document in _verification!.documents) ...[
                    Container(
                      margin: EdgeInsets.only(bottom: 12.h),
                      padding: EdgeInsets.all(14.r),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF141720) : Colors.white,
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF262C3A)
                              : Colors.grey.withValues(alpha: 0.18),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42.r,
                            height: 42.r,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF1F2533)
                                  : const Color(0xFFEFF2F8),
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.description_outlined,
                                color: AppColors.roadikYellow,
                                size: 22.sp,
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  document.label,
                                  style: TextStyle(
                                    color: isDark
                                        ? Colors.white
                                        : Colors.black87,
                                    fontSize: 13.5.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                _buildDocumentStatusPill(document.status),
                              ],
                            ),
                          ),
                          if (_verification!.canUpload)
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 6.h,
                                ),
                                side: BorderSide(
                                  color: isDark
                                      ? const Color(0xFF2E3547)
                                      : Colors.grey.shade300,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                              ),
                              icon: const Icon(
                                Icons.upload_file_rounded,
                                size: 16,
                              ),
                              label: Text(
                                document.status.isNotEmpty
                                    ? 'استبدال'
                                    : AppStringsCatalog08.uploadDocument.tr(
                                        context,
                                      ),
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              onPressed: _working
                                  ? null
                                  : () => _upload(document),
                            ),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(height: 16.h),

                  // Submit for Review Button
                  SizedBox(
                    width: double.infinity,
                    height: 48.h,
                    child: ElevatedButton(
                      key: const ValueKey('business-verification-submit'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: isDark
                            ? const Color(0xFF262C3A)
                            : Colors.grey.shade300,
                        disabledForegroundColor: isDark
                            ? Colors.white30
                            : Colors.black38,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        elevation: 0,
                      ),
                      onPressed: _working || !_verification!.canSubmit
                          ? null
                          : _submit,
                      child: _working
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.black,
                              ),
                            )
                          : Text(
                              AppStringsCatalog08.submitForReview.tr(context),
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  SizedBox(height: 40.h),
                ],
              ),
            ),
    );
  }
}


extension _BusinessVerificationShimmer
    on _BusinessVerificationDocumentsScreenState {
  Widget _buildVerificationShimmer(bool isDark) {
    final baseColor = isDark
        ? const Color(0xFF141720)
        : const Color(0xFFE4E7EC);
    final highlightColor = isDark
        ? const Color(0xFF262C3A)
        : const Color(0xFFF2F4F7);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Container(
            height: 90.h,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14.r),
            ),
          ),
          SizedBox(height: 16.h),
          Container(
            height: 110.h,
            margin: EdgeInsets.only(bottom: 12.h),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14.r),
            ),
          ),
          Container(
            height: 110.h,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14.r),
            ),
          ),
        ],
      ),
    );
  }
}


extension _BusinessVerificationStatus
    on _BusinessVerificationDocumentsScreenState {
  Widget _buildStatusCard(bool isDark) {
    final status = _verification?.status.toLowerCase() ?? '';
    final isVerified = status == 'verified' || status == 'approved';
    final isPending = status == 'pending' || status == 'under_review';

    if (isVerified) {
      return Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: const Color(0xFF0D281E),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: const Color(0xFF10B981).withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          children: [
            RoadikVerifiedBadge(size: 32.sp),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'نشاط تجاري موثّق',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    'تم التحقق من بيانات النشاط والوثائق الرسمية بنجاح، وشارة التوثيق مفعّلة في ملفك التجاري.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11.sp,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (isPending) {
      return Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: const Color(0xFF2B2008),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.hourglass_top_rounded,
              color: const Color(0xFFF59E0B),
              size: 30.sp,
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'الوثائق قيد المراجعة',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    'تم استلام المستندات وجاري مراجعتها من قبل فريق العمل للتحقق من نشاطك التجاري.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11.sp,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141720) : const Color(0xFFF0F4FF),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isDark ? const Color(0xFF262C3A) : const Color(0xFFD6E2FF),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.verified_user_outlined,
            color: AppColors.roadikYellow,
            size: 28.sp,
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${AppStringsCatalog08.businessStatusPrefix.tr(context)}: ${_verification!.status.isNotEmpty ? _verification!.status : "غير موثّق"}',
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  'ارفع المستندات المطلوبة (السجل التجاري أو البطاقة الضريبية) لتأكيد نشاطك وتفعيل شارة التوثيق.',
                  style: TextStyle(
                    color: isDark ? Colors.white60 : Colors.black54,
                    fontSize: 11.sp,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentStatusPill(String status) {
    final lower = status.toLowerCase();
    Color bg;
    Color fg;
    String label = status;

    if (lower == 'approved' || lower == 'accepted' || lower == 'verified') {
      bg = const Color(0xFF0F2F24);
      fg = const Color(0xFF27D796);
      label = 'معتمد';
    } else if (lower == 'pending' ||
        lower == 'uploaded' ||
        lower == 'under_review') {
      bg = const Color(0xFF2B2008);
      fg = const Color(0xFFF59E0B);
      label = 'قيد المراجعة';
    } else {
      bg = const Color(0xFF1F2430);
      fg = Colors.white54;
      label = status.isNotEmpty ? status : 'مطلوب';
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 10.5.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
