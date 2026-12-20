import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'business_document_image_cropper.dart';
import 'business_write_models.dart';

enum _DocumentPickSource { camera, gallery, pdf }

class StagedVerificationImage {
  const StagedVerificationImage({
    required this.originalPath,
    required this.croppedPath,
  });

  final String originalPath;
  final String croppedPath;
}

class PickedVerificationDocument {
  const PickedVerificationDocument({
    this.path,
    this.originalImagePath,
    this.isImage = false,
    this.validationError,
  });

  final String? path;
  final String? originalImagePath;
  final bool isImage;
  final String? validationError;
}

class BusinessVerificationPicker {
  const BusinessVerificationPicker._();

  static bool isImageFilePath(String path) {
    final lower = path.trim().toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.heic') ||
        lower.endsWith('.gif');
  }

  static String? validateMaxFilesize(
    BuildContext context,
    String path,
    int? maxFilesizeKb,
  ) {
    if (maxFilesizeKb == null || maxFilesizeKb <= 0) return null;
    try {
      final bytes = File(path).lengthSync();
      if (bytes > maxFilesizeKb * 1024) {
        final isAr = Localizations.localeOf(context).languageCode == 'ar';
        final maxLabel = formatMaxKb(maxFilesizeKb, isAr: isAr);
        return isAr
            ? 'حجم الملف يتجاوز الحد الأقصى المسموح ($maxLabel).'
            : 'Selected file exceeds the maximum allowed size ($maxLabel).';
      }
    } catch (_) {
      // Let backend validate if file size cannot be read locally.
    }
    return null;
  }

  static Future<PickedVerificationDocument?> pickForDocument(
    BuildContext context, {
    required BusinessDocument document,
    Future<String?> Function(BusinessDocument document)? filePickerOverride,
    Future<String?> Function(BusinessDocument document, String originalPath)?
    cropperOverride,
  }) async {
    String? pickedPath;
    String? originalImagePath;
    bool isImage = false;

    if (filePickerOverride != null) {
      pickedPath = await filePickerOverride(document);
      if (pickedPath != null &&
          pickedPath.trim().isNotEmpty &&
          isImageFilePath(pickedPath)) {
        isImage = true;
        originalImagePath = pickedPath;
        if (document.requiresCrop && context.mounted) {
          pickedPath = cropperOverride != null
              ? await cropperOverride(document, originalImagePath)
              : await BusinessDocumentImageCropper.cropFile(
                  context,
                  path: originalImagePath,
                  cropPreset: document.cropPreset,
                  title: document.label,
                );
        }
      }
    } else if (document.isPdfOnly) {
      pickedPath = await _pickPdfFile();
    } else {
      final source = await _showPickSourceSheet(
        context,
        allowImages: document.acceptsImages,
        allowPdf: document.acceptsPdf,
        title: document.label,
      );
      if (source == null || !context.mounted) return null;

      if (source == _DocumentPickSource.pdf) {
        pickedPath = await _pickPdfFile();
      } else {
        final picked = await ImagePicker().pickImage(
          source: source == _DocumentPickSource.camera
              ? ImageSource.camera
              : ImageSource.gallery,
        );
        if (picked == null || !context.mounted) return null;

        isImage = true;
        originalImagePath = picked.path;
        if (document.requiresCrop) {
          pickedPath = cropperOverride != null
              ? await cropperOverride(document, originalImagePath)
              : await BusinessDocumentImageCropper.cropFile(
                  context,
                  path: originalImagePath,
                  cropPreset: document.cropPreset,
                  title: document.label,
                );
        } else {
          pickedPath = picked.path;
        }
      }
    }

    if (pickedPath == null || pickedPath.trim().isEmpty || !context.mounted) {
      return null;
    }

    final sizeError = validateMaxFilesize(
      context,
      pickedPath,
      document.maxFilesizeKb,
    );
    if (sizeError != null) {
      return PickedVerificationDocument(validationError: sizeError);
    }

    return PickedVerificationDocument(
      path: pickedPath,
      originalImagePath: originalImagePath,
      isImage: isImage,
    );
  }

  /// Re-opens the crop/rotation editor from [staged.originalPath] so the merchant
  /// can re-frame without losing previously cropped edges prior to upload.
  static Future<PickedVerificationDocument?> recropStagedImage(
    BuildContext context, {
    required BusinessDocument document,
    required StagedVerificationImage staged,
    Future<String?> Function(BusinessDocument document, String originalPath)?
    cropperOverride,
  }) async {
    final croppedPath = cropperOverride != null
        ? await cropperOverride(document, staged.originalPath)
        : await BusinessDocumentImageCropper.cropFile(
            context,
            path: staged.originalPath,
            cropPreset: document.cropPreset,
            title: document.label,
          );

    if (croppedPath == null || croppedPath.trim().isEmpty || !context.mounted) {
      return null;
    }

    final sizeError = validateMaxFilesize(
      context,
      croppedPath,
      document.maxFilesizeKb,
    );
    if (sizeError != null) {
      return PickedVerificationDocument(validationError: sizeError);
    }

    return PickedVerificationDocument(
      path: croppedPath,
      originalImagePath: staged.originalPath,
      isImage: true,
    );
  }

  /// Drops any locally staged image whose document is no longer editable.
  static void pruneStagedImages(
    Map<String, StagedVerificationImage> staged,
    BusinessVerification verification,
  ) {
    if (!verification.canUpload) {
      staged.clear();
      return;
    }
    final bySlug = {for (final d in verification.documents) d.slug: d};
    staged.removeWhere((slug, _) {
      final doc = bySlug[slug];
      if (doc == null || doc.locked || !doc.canManage) return true;
      if (doc.isMultiFile && (!doc.canAdd || doc.isAtMaxFiles)) return true;
      return false;
    });
  }

  static String formatMaxKb(int kb, {bool isAr = false}) {
    if (kb >= 1024) {
      final value = (kb / 1024).toStringAsFixed(kb % 1024 == 0 ? 0 : 1);
      return isAr ? '$value ميجابايت' : '$value MB';
    }
    return isAr ? '$kb كيلوبايت' : '$kb KB';
  }

  static Future<String?> _pickPdfFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
      allowMultiple: false,
    );
    return result?.files.singleOrNull?.path;
  }

  static Future<_DocumentPickSource?> _showPickSourceSheet(
    BuildContext context, {
    required bool allowImages,
    required bool allowPdf,
    required String title,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final accent = isDark ? AppColors.roadikYellow : AppColors.roadikRed;

    return showModalBottomSheet<_DocumentPickSource>(
      context: context,
      backgroundColor: isDark ? const Color(0xFF141720) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : Colors.black12,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                title,
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                isAr ? 'اختر طريقة رفع المستند' : 'Choose how to upload',
                style: TextStyle(
                  color: isDark ? Colors.white60 : Colors.black54,
                  fontSize: 12.sp,
                ),
              ),
              SizedBox(height: 12.h),
              if (allowImages) ...[
                ListTile(
                  key: const ValueKey('doc-source-camera'),
                  contentPadding: EdgeInsets.symmetric(horizontal: 6.w),
                  leading: CircleAvatar(
                    backgroundColor: accent.withValues(alpha: 0.14),
                    child: Icon(Icons.camera_alt_outlined, color: accent),
                  ),
                  title: Text(
                    isAr ? 'التقاط صورة بالكاميرا' : 'Take photo with camera',
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () =>
                      Navigator.of(sheetCtx).pop(_DocumentPickSource.camera),
                ),
                ListTile(
                  key: const ValueKey('doc-source-gallery'),
                  contentPadding: EdgeInsets.symmetric(horizontal: 6.w),
                  leading: CircleAvatar(
                    backgroundColor: accent.withValues(alpha: 0.14),
                    child: Icon(Icons.photo_library_outlined, color: accent),
                  ),
                  title: Text(
                    isAr
                        ? 'اختيار صورة من المعرض'
                        : 'Choose photo from gallery',
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () =>
                      Navigator.of(sheetCtx).pop(_DocumentPickSource.gallery),
                ),
              ],
              if (allowPdf)
                ListTile(
                  key: const ValueKey('doc-source-pdf'),
                  contentPadding: EdgeInsets.symmetric(horizontal: 6.w),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.roadikRed.withValues(alpha: 0.14),
                    child: const Icon(
                      Icons.picture_as_pdf_outlined,
                      color: AppColors.roadikRed,
                    ),
                  ),
                  title: Text(
                    isAr ? 'اختيار ملف PDF' : 'Choose PDF file',
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () =>
                      Navigator.of(sheetCtx).pop(_DocumentPickSource.pdf),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class BusinessVerificationDocumentCard extends StatelessWidget {
  const BusinessVerificationDocumentCard({
    super.key,
    required this.document,
    required this.canUpload,
    required this.working,
    required this.isBusy,
    required this.onUpload,
    required this.onDeleteMedia,
    this.stagedImage,
    this.onRecropStaged,
    this.onDiscardStaged,
    this.onConfirmStagedUpload,
  });

  final BusinessDocument document;
  final bool canUpload;
  final bool working;
  final bool isBusy;
  final VoidCallback onUpload;
  final void Function(BusinessDocumentFile file) onDeleteMedia;
  final StagedVerificationImage? stagedImage;
  final VoidCallback? onRecropStaged;
  final VoidCallback? onDiscardStaged;
  final VoidCallback? onConfirmStagedUpload;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final accent = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final canAct = canUpload && !document.locked && document.canManage;
    final showAddButton =
        canAct &&
        (document.isMultiFile
            ? (document.canAdd && !document.isAtMaxFiles)
            : (!document.uploaded || document.canReplace));

    final IconData leadingIcon = _iconForDocument(document);
    final specLine = canAct ? _buildSpecLine(document, isAr) : '';
    final List<BusinessDocumentFile> uploadedFiles = document.files.isNotEmpty
        ? document.files
        : (document.uploaded && document.previewUrl != null
              ? [
                  BusinessDocumentFile(
                    id: '',
                    name: document.isPdf
                        ? (isAr ? 'ملف PDF مرفوع' : 'Uploaded PDF')
                        : '',
                    url: document.previewUrl,
                    mimeType: document.mimeType,
                    isPdf: document.isPdf,
                  ),
                ]
              : const []);
    final BusinessDocumentFile? inlineThumbnailFile =
        uploadedFiles.length == 1 && !uploadedFiles.first.isPdf
        ? uploadedFiles.first
        : null;
    final hasDescription = document.description?.isNotEmpty == true;
    final hasBodyRow =
        hasDescription || specLine.isNotEmpty || inlineThumbnailFile != null;

    return Container(
      key: ValueKey('doc-card-${document.slug}'),
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(11.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141720) : Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: isDark
              ? const Color(0xFF262C3A)
              : Colors.grey.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 32.r,
                height: 32.r,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1F2533)
                      : const Color(0xFFEFF2F8),
                  borderRadius: BorderRadius.circular(9.r),
                ),
                child: Center(
                  child: Icon(leadingIcon, color: accent, size: 17.sp),
                ),
              ),
              SizedBox(width: 9.w),
              Expanded(
                child: Text(
                  document.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(width: 6.w),
              _buildStatusPill(document, isAr, isDark),
            ],
          ),
          if (hasBodyRow) ...[
            SizedBox(height: 6.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hasDescription)
                        Text(
                          document.description!,
                          maxLines: document.uploaded || !canAct ? 2 : 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isDark ? Colors.white70 : Colors.black54,
                            fontSize: 11.sp,
                            height: 1.3,
                          ),
                        ),
                      if (specLine.isNotEmpty) ...[
                        if (hasDescription) SizedBox(height: 3.h),
                        Text(
                          specLine,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isDark ? Colors.white54 : Colors.black45,
                            fontSize: 10.sp,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (inlineThumbnailFile != null) ...[
                  SizedBox(width: 10.w),
                  _buildImageThumbnail(
                    context,
                    file: inlineThumbnailFile,
                    isDark: isDark,
                    canDelete:
                        canAct &&
                        document.isMultiFile &&
                        inlineThumbnailFile.id.isNotEmpty,
                    thumbHeight: 48.h,
                  ),
                ],
              ],
            ),
          ],
          if (uploadedFiles.isNotEmpty && inlineThumbnailFile == null) ...[
            SizedBox(height: 8.h),
            _buildUploadedFilesSection(
              context,
              files: uploadedFiles,
              isDark: isDark,
              isAr: isAr,
              canDelete: canAct && document.isMultiFile,
            ),
          ],
          if (stagedImage != null && canAct) ...[
            SizedBox(height: 8.h),
            _buildStagedImageSection(
              context,
              staged: stagedImage!,
              isDark: isDark,
              isAr: isAr,
              accent: accent,
            ),
          ] else if (canAct) ...[
            SizedBox(height: 8.h),
            if (showAddButton)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (document.isMultiFile)
                    Text(
                      isAr
                          ? 'الملفات المرفوعة: ${document.fileCount} من ${document.maxFiles}'
                          : 'Files: ${document.fileCount} of ${document.maxFiles}',
                      style: TextStyle(
                        color: isDark ? Colors.white54 : Colors.black54,
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                  OutlinedButton.icon(
                    key: ValueKey('doc-upload-${document.slug}'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size(0, 32.h),
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 5.h,
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      side: BorderSide(
                        color: isDark
                            ? const Color(0xFF2E3547)
                            : Colors.grey.shade300,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9.r),
                      ),
                    ),
                    icon: isBusy
                        ? SizedBox(
                            width: 13,
                            height: 13,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: accent,
                            ),
                          )
                        : Icon(
                            document.isMultiFile
                                ? Icons.add_rounded
                                : (document.uploaded
                                      ? Icons.swap_horiz_rounded
                                      : Icons.upload_file_rounded),
                            size: 15,
                            color: accent,
                          ),
                    label: Text(
                      document.isMultiFile
                          ? (isAr ? 'إضافة ملف' : 'Add file')
                          : (document.uploaded
                                ? (isAr ? 'استبدال' : 'Replace')
                                : AppStringsCatalog08.uploadDocument.tr(context)),
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    onPressed: working ? null : onUpload,
                  ),
                ],
              )
            else if (document.isAtMaxFiles)
              Text(
                isAr
                    ? 'وصلت للحد الأقصى للملفات — احذف ملفاً لإضافة غيره.'
                    : 'Maximum files reached — remove a file to add another.',
                style: TextStyle(
                  color: isDark ? Colors.white54 : Colors.black54,
                  fontSize: 11.sp,
                ),
              ),
          ],
        ],
      ),
    );
  }

  IconData _iconForDocument(BusinessDocument doc) {
    if (doc.isPdfOnly) return Icons.picture_as_pdf_outlined;
    final slug = doc.slug.toLowerCase();
    final label = doc.label.toLowerCase();
    if (slug.contains('id') ||
        slug.contains('identity') ||
        slug.contains('national') ||
        label.contains('هوية') ||
        label.contains('بطاقة الهوية')) {
      return Icons.badge_outlined;
    }
    if (slug.contains('commercial') ||
        slug.contains('register') ||
        slug == 'cr' ||
        label.contains('سجل')) {
      return Icons.business_center_outlined;
    }
    if (slug.contains('tax') || label.contains('ضريب')) {
      return Icons.receipt_long_outlined;
    }
    if (slug.contains('license') ||
        slug.contains('permit') ||
        label.contains('رخص') ||
        label.contains('ترخيص')) {
      return Icons.workspace_premium_outlined;
    }
    if (doc.acceptsPdf && doc.acceptsImages) {
      return Icons.attach_file_rounded;
    }
    return Icons.description_outlined;
  }

  String _buildSpecLine(BusinessDocument doc, bool isAr) {
    final maxSizeLabel = doc.maxFilesizeKb != null
        ? BusinessVerificationPicker.formatMaxKb(doc.maxFilesizeKb!, isAr: isAr)
        : null;
    final cropSpec = doc.requiresCrop
        ? DocumentCropPresetSpec.resolve(doc.cropPreset)
        : null;

    final String modeText;
    switch (doc.uploadMode) {
      case 'cropped_image':
        if (cropSpec != null && !cropSpec.isFree) {
          modeText = '${cropSpec.ratioLabel} · ${cropSpec.dimensionsLabel}';
        } else {
          modeText = isAr
              ? 'قص حر · ${cropSpec?.dimensionsLabel ?? "1600×1600"}'
              : 'Free crop · ${cropSpec?.dimensionsLabel ?? "1600×1600"}';
        }
      case 'pdf':
        modeText = isAr ? 'PDF فقط' : 'PDF only';
      case 'image_or_pdf':
        modeText = isAr ? 'صورة أو PDF' : 'Photo or PDF';
      case 'image':
      default:
        modeText = isAr ? 'صورة' : 'Photo';
    }

    return [
      modeText,
      if (maxSizeLabel != null)
        isAr ? 'حتى $maxSizeLabel' : 'Max $maxSizeLabel',
    ].join(' · ');
  }

  Widget _buildUploadedFilesSection(
    BuildContext context, {
    required List<BusinessDocumentFile> files,
    required bool isDark,
    required bool isAr,
    required bool canDelete,
  }) {
    final imageFiles = files.where((f) => !f.isPdf).toList();
    final pdfFiles = files.where((f) => f.isPdf).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (imageFiles.isNotEmpty)
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              for (final file in imageFiles)
                _buildImageThumbnail(
                  context,
                  file: file,
                  isDark: isDark,
                  canDelete: canDelete && file.id.isNotEmpty,
                ),
            ],
          ),
        if (pdfFiles.isNotEmpty) ...[
          if (imageFiles.isNotEmpty) SizedBox(height: 8.h),
          for (final file in pdfFiles)
            _buildPdfFileTile(
              file: file,
              isDark: isDark,
              isAr: isAr,
              canDelete: canDelete && file.id.isNotEmpty,
            ),
        ],
      ],
    );
  }

  Widget _buildStagedImageSection(
    BuildContext context, {
    required StagedVerificationImage staged,
    required bool isDark,
    required bool isAr,
    required Color accent,
  }) {
    final textPrimary = isDark ? Colors.white : Colors.black87;
    final textSecondary = isDark ? Colors.white60 : Colors.black54;

    return Container(
      key: ValueKey('doc-staged-${document.slug}'),
      padding: EdgeInsets.all(10.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1F2B) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: accent.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _buildThumbnailBox(
                context,
                localPath: staged.croppedPath,
                isDark: isDark,
                deleteKey: ValueKey('doc-staged-discard-${document.slug}'),
                onDelete: working ? null : onDiscardStaged,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAr
                          ? 'الصورة جاهزة (لم تُرفع بعد)'
                          : 'Photo ready (not uploaded yet)',
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      isAr
                          ? 'اضغط على الصورة للمعاينة، أو عدّل القص قبل الحفظ.'
                          : 'Tap photo to preview, or edit crop before saving.',
                      style: TextStyle(
                        color: textSecondary,
                        fontSize: 10.5.sp,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: ValueKey('doc-staged-recrop-${document.slug}'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size(0, 34.h),
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 6.h,
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    side: BorderSide(
                      color: isDark
                          ? const Color(0xFF2E3547)
                          : Colors.grey.shade300,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9.r),
                    ),
                  ),
                  icon: Icon(
                    Icons.crop_rotate_rounded,
                    size: 15,
                    color: accent,
                  ),
                  label: Text(
                    isAr ? 'تعديل القص' : 'Edit crop',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                  onPressed: working ? null : onRecropStaged,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: ElevatedButton.icon(
                  key: ValueKey('doc-staged-upload-${document.slug}'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: isDark ? Colors.black : Colors.white,
                    minimumSize: Size(0, 34.h),
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 6.h,
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9.r),
                    ),
                  ),
                  icon: isBusy
                      ? SizedBox(
                          width: 13,
                          height: 13,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: isDark ? Colors.black : Colors.white,
                          ),
                        )
                      : const Icon(Icons.cloud_upload_outlined, size: 15),
                  label: Text(
                    isAr ? 'حفظ ورفع' : 'Save & upload',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: working ? null : onConfirmStagedUpload,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImageThumbnail(
    BuildContext context, {
    required BusinessDocumentFile file,
    required bool isDark,
    required bool canDelete,
    double? thumbHeight,
  }) => _buildThumbnailBox(
    context,
    networkUrl: file.url,
    isDark: isDark,
    thumbHeight: thumbHeight,
    deleteKey: canDelete
        ? ValueKey('doc-delete-${document.slug}-${file.id}')
        : null,
    onDelete: canDelete ? (working ? null : () => onDeleteMedia(file)) : null,
  );

  Widget _buildThumbnailBox(
    BuildContext context, {
    String? networkUrl,
    String? localPath,
    required bool isDark,
    double? thumbHeight,
    Key? deleteKey,
    VoidCallback? onDelete,
  }) {
    final spec = document.requiresCrop
        ? DocumentCropPresetSpec.resolve(document.cropPreset)
        : null;
    final ratio = (spec != null && !spec.isFree && spec.aspectRatio != null)
        ? spec.aspectRatio!
        : 3 / 2;
    final resolvedHeight = thumbHeight ?? 58.h;
    final thumbWidth = (resolvedHeight * ratio).clamp(54.w, 108.w);

    final Widget imageWidget;
    if (localPath != null && localPath.isNotEmpty) {
      imageWidget = Image.file(
        File(localPath),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Icon(
          Icons.image_outlined,
          size: 22.sp,
          color: isDark ? Colors.white54 : Colors.black45,
        ),
      );
    } else if (networkUrl != null && networkUrl.isNotEmpty) {
      imageWidget = Image.network(
        networkUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Icon(
          Icons.image_outlined,
          size: 22.sp,
          color: isDark ? Colors.white54 : Colors.black45,
        ),
      );
    } else {
      imageWidget = Icon(
        Icons.image_outlined,
        size: 22.sp,
        color: isDark ? Colors.white54 : Colors.black45,
      );
    }

    final canPreview =
        (localPath != null && localPath.isNotEmpty) ||
        (networkUrl != null && networkUrl.isNotEmpty);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: !canPreview
              ? null
              : () => _showImagePreview(
                  context,
                  url: networkUrl,
                  localPath: localPath,
                ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: Container(
              width: thumbWidth,
              height: resolvedHeight,
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1B202C)
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF2E3547)
                      : const Color(0xFFE2E8F0),
                ),
              ),
              child: imageWidget,
            ),
          ),
        ),
        if (deleteKey != null)
          PositionedDirectional(
            top: -5.h,
            end: -5.w,
            child: InkWell(
              key: deleteKey,
              onTap: onDelete,
              borderRadius: BorderRadius.circular(999),
              child: Container(
                width: 20.r,
                height: 20.r,
                decoration: BoxDecoration(
                  color: AppColors.roadikRed,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark ? const Color(0xFF141720) : Colors.white,
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  Icons.close_rounded,
                  size: 12.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _showImagePreview(
    BuildContext context, {
    String? url,
    String? localPath,
  }) {
    final child = (localPath != null && localPath.isNotEmpty)
        ? Image.file(File(localPath), fit: BoxFit.contain)
        : Image.network(url!, fit: BoxFit.contain);
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.all(16.r),
        child: Stack(
          children: [
            InteractiveViewer(child: child),
            PositionedDirectional(
              top: 8.h,
              end: 8.w,
              child: IconButton(
                onPressed: () => Navigator.of(ctx).pop(),
                icon: const Icon(Icons.close_rounded, color: Colors.white),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPdfFileTile({
    required BusinessDocumentFile file,
    required bool isDark,
    required bool isAr,
    required bool canDelete,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 6.h),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B202C) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: isDark ? const Color(0xFF293142) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34.r,
            height: 34.r,
            decoration: BoxDecoration(
              color: AppColors.roadikRed.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(
              Icons.picture_as_pdf_rounded,
              size: 18.sp,
              color: AppColors.roadikRed,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (file.formattedSize != null) ...[
                  SizedBox(height: 1.5.h),
                  Text(
                    'PDF · ${file.formattedSize!}',
                    style: TextStyle(
                      color: isDark ? Colors.white54 : Colors.black54,
                      fontSize: 10.sp,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (canDelete)
            IconButton(
              key: ValueKey('doc-delete-${document.slug}-${file.id}'),
              tooltip: isAr ? 'حذف الملف' : 'Remove file',
              onPressed: working ? null : () => onDeleteMedia(file),
              icon: Icon(
                Icons.delete_outline_rounded,
                size: 18.sp,
                color: AppColors.roadikRed,
              ),
              constraints: const BoxConstraints(),
              padding: EdgeInsets.all(6.r),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusPill(BusinessDocument doc, bool isAr, bool isDark) {
    final lower = doc.status.toLowerCase();
    Color bg;
    Color fg;
    String label;

    if (lower == 'approved' || lower == 'accepted' || lower == 'verified') {
      bg = const Color(0xFF0F2F24);
      fg = const Color(0xFF27D796);
      label = isAr ? 'معتمد' : 'Approved';
    } else if (lower == 'pending' || lower == 'under_review') {
      bg = const Color(0xFF2B2008);
      fg = const Color(0xFFF59E0B);
      label = isAr ? 'قيد المراجعة' : 'Pending';
    } else if (doc.uploaded || lower == 'uploaded') {
      bg = const Color(0xFF0F2F24);
      fg = const Color(0xFF27D796);
      label = isAr ? 'مرفوع' : 'Uploaded';
    } else if (doc.isRequired) {
      bg = isDark ? const Color(0xFF332A0D) : const Color(0xFFFEF3C7);
      fg = isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);
      label = isAr ? 'مطلوب' : 'Required';
    } else {
      bg = isDark ? const Color(0xFF1F2430) : const Color(0xFFEFF1F4);
      fg = isDark ? Colors.white60 : Colors.black54;
      label = isAr ? 'اختياري' : 'Optional';
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.5.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 10.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
