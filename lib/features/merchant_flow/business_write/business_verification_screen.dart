import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/widgets/verified_badge.dart';
import 'business_verification_widgets.dart';
import 'business_write_api.dart';
import 'business_write_error_widgets.dart';

class BusinessVerificationDocumentsScreen extends StatefulWidget {
  const BusinessVerificationDocumentsScreen({
    super.key,
    required this.api,
    this.filePickerOverride,
    this.cropperOverride,
  });

  final BusinessWriteApi api;

  /// Optional override used in widget tests to return a picked local file path
  /// without invoking platform file/image pickers.
  final Future<String?> Function(BusinessDocument document)? filePickerOverride;

  /// Optional override used in widget tests to simulate cropping/re-cropping.
  final Future<String?> Function(
    BusinessDocument document,
    String originalPath,
  )?
  cropperOverride;

  @override
  State<BusinessVerificationDocumentsScreen> createState() =>
      _BusinessVerificationDocumentsScreenState();
}

class _BusinessVerificationDocumentsScreenState
    extends State<BusinessVerificationDocumentsScreen> {
  BusinessVerification? _verification;
  bool _loading = true;
  bool _working = false;
  String? _busyDocumentSlug;
  final Map<String, StagedVerificationImage> _stagedImages = {};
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
      if (mounted) {
        setState(() {
          _verification = value;
          BusinessVerificationPicker.pruneStagedImages(_stagedImages, value);
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _error = businessErrorText(error, context: context));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  bool _canEditDocument(BusinessDocument document) {
    if (_working ||
        _verification?.canUpload != true ||
        document.locked ||
        !document.canManage) {
      return false;
    }
    if (document.isMultiFile && (!document.canAdd || document.isAtMaxFiles)) {
      return false;
    }
    return true;
  }

  Future<void> _upload(BusinessDocument document) async {
    if (!_canEditDocument(document)) return;

    final picked = await BusinessVerificationPicker.pickForDocument(
      context,
      document: document,
      filePickerOverride: widget.filePickerOverride,
      cropperOverride: widget.cropperOverride,
    );
    if (picked == null || !mounted) return;
    if (picked.validationError != null) {
      setState(() => _error = picked.validationError);
      return;
    }
    final pickedPath = picked.path;
    if (pickedPath == null || pickedPath.isEmpty) return;

    if (picked.isImage) {
      setState(() {
        _error = null;
        _stagedImages[document.slug] = StagedVerificationImage(
          originalPath: picked.originalImagePath ?? pickedPath,
          croppedPath: pickedPath,
        );
      });
      return;
    }

    await _performUpload(document, pickedPath);
  }

  Future<void> _recropStaged(BusinessDocument document) async {
    final staged = _stagedImages[document.slug];
    if (staged == null || !_canEditDocument(document)) return;

    final recropped = await BusinessVerificationPicker.recropStagedImage(
      context,
      document: document,
      staged: staged,
      cropperOverride: widget.cropperOverride,
    );
    if (recropped == null || !mounted) return;
    if (recropped.validationError != null) {
      setState(() => _error = recropped.validationError);
      return;
    }
    final newPath = recropped.path;
    if (newPath == null || newPath.isEmpty) return;
    setState(() {
      _error = null;
      _stagedImages[document.slug] = StagedVerificationImage(
        originalPath: staged.originalPath,
        croppedPath: newPath,
      );
    });
  }

  void _discardStaged(BusinessDocument document) {
    if (_working) return;
    setState(() => _stagedImages.remove(document.slug));
  }

  Future<void> _confirmStagedUpload(BusinessDocument document) async {
    final staged = _stagedImages[document.slug];
    if (staged == null || !_canEditDocument(document)) return;
    await _performUpload(document, staged.croppedPath);
  }

  Future<void> _performUpload(
    BusinessDocument document,
    String filePath,
  ) async {
    if (!_canEditDocument(document)) return;

    setState(() {
      _working = true;
      _busyDocumentSlug = document.slug;
      _error = null;
    });
    try {
      final updated = await widget.api.uploadDocument(document.slug, filePath);
      if (!mounted) return;
      if (updated != null) {
        setState(() {
          _stagedImages.remove(document.slug);
          _verification = updated;
          BusinessVerificationPicker.pruneStagedImages(
            _stagedImages,
            updated,
          );
        });
      } else {
        setState(() => _stagedImages.remove(document.slug));
        await _load();
      }
    } catch (error) {
      if (mounted) {
        setState(() => _error = businessErrorText(error, context: context));
      }
    } finally {
      if (mounted) {
        setState(() {
          _working = false;
          _busyDocumentSlug = null;
        });
      }
    }
  }

  Future<void> _deleteMedia(
    BusinessDocument document,
    BusinessDocumentFile file,
  ) async {
    if (_working ||
        document.locked ||
        !document.canManage ||
        file.id.trim().isEmpty) {
      return;
    }
    setState(() {
      _working = true;
      _busyDocumentSlug = document.slug;
      _error = null;
    });
    try {
      final updated = await widget.api.deleteDocumentMedia(
        document.slug,
        file.id,
      );
      if (!mounted) return;
      if (updated != null) {
        setState(() => _verification = updated);
      } else {
        await _load();
      }
    } catch (error) {
      if (mounted) {
        setState(() => _error = businessErrorText(error, context: context));
      }
    } finally {
      if (mounted) {
        setState(() {
          _working = false;
          _busyDocumentSlug = null;
        });
      }
    }
  }

  Future<void> _submit() async {
    if (_working || _verification?.canSubmit != true) return;
    setState(() {
      _working = true;
      _error = null;
    });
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
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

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
                  _buildStatusCard(isDark, isAr),
                  SizedBox(height: 16.h),

                  // Section Title + Progress
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          isAr
                              ? 'المستندات المطلوبة للتوثيق'
                              : 'Verification Documents',
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if ((int.tryParse(
                                '${_verification!.progress['required_count'] ?? 0}',
                              ) ??
                              0) >
                          0)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1E2330)
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Text(
                            isAr
                                ? '${_verification!.progress['uploaded_count'] ?? 0} من ${_verification!.progress['required_count']}'
                                : '${_verification!.progress['uploaded_count'] ?? 0} / ${_verification!.progress['required_count']}',
                            style: TextStyle(
                              color: isDark ? Colors.white70 : Colors.black87,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 10.h),

                  // Document Cards
                  for (final document in _verification!.documents)
                    BusinessVerificationDocumentCard(
                      document: document,
                      canUpload: _verification!.canUpload,
                      working: _working,
                      isBusy: _working && _busyDocumentSlug == document.slug,
                      stagedImage: _stagedImages[document.slug],
                      onUpload: () => _upload(document),
                      onRecropStaged: () => _recropStaged(document),
                      onDiscardStaged: () => _discardStaged(document),
                      onConfirmStagedUpload: () =>
                          _confirmStagedUpload(document),
                      onDeleteMedia: (file) => _deleteMedia(document, file),
                    ),

                  SizedBox(height: 16.h),

                  // Submit for Review Button
                  SizedBox(
                    width: double.infinity,
                    height: 48.h,
                    child: ElevatedButton(
                      key: const ValueKey('business-verification-submit'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor:
                            Theme.of(context).colorScheme.onPrimary,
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
                      child: _working && _busyDocumentSlug == null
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
  Widget _buildStatusCard(bool isDark, bool isAr) {
    final status = _verification?.status.toLowerCase() ?? '';
    final isVerified = status == 'verified' || status == 'approved';
    final isPending = status == 'pending' || status == 'under_review';
    final pendingNotice = _verification?.pendingReviewNotice;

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
                    isAr ? 'نشاط تجاري موثّق' : 'Verified Business',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    isAr
                        ? 'تم التحقق من بيانات النشاط والوثائق الرسمية بنجاح، وشارة التوثيق مفعّلة في ملفك التجاري.'
                        : 'Your business documents have been verified and the verification badge is active.',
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
                    isAr ? 'الوثائق قيد المراجعة' : 'Documents Under Review',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    pendingNotice?.isNotEmpty == true
                        ? pendingNotice!
                        : (isAr
                              ? 'تم استلام المستندات وجاري مراجعتها من قبل فريق العمل للتحقق من نشاطك التجاري.'
                              : 'Your documents were received and are being reviewed by our team.'),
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
                  '${AppStringsCatalog08.businessStatusPrefix.tr(context)}: ${_verification!.status.isNotEmpty ? _verification!.status : (isAr ? "غير موثّق" : "Unverified")}',
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  isAr
                      ? 'ارفع المستندات المطلوبة لتأكيد نشاطك وتفعيل شارة التوثيق.'
                      : 'Upload the required documents to verify your business and activate your badge.',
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
}
