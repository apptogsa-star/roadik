import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:video_player/video_player.dart';

import '../../domain/entities/lead_chat_models.dart';
import '../widgets/chat_composer_bar.dart';

enum _ChatMediaChoice { galleryPhotos, cameraPhoto, galleryVideo, cameraVideo }

class ChatMediaPickerHelper {
  static final ImagePicker _picker = ImagePicker();

  static Future<List<StagedChatAttachment>?> pick({
    required BuildContext context,
    required ChatMediaLimits limits,
    required List<StagedChatAttachment> existing,
  }) async {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    if (!limits.showAttachButton) return null;

    if (limits.usage.isExhausted) {
      AppToast.showInfo(
        context,
        isAr
            ? 'وصلت إلى الحد اليومي لإرسال المرفقات في المحادثات'
            : 'You have reached the daily attachment limit',
      );
      return null;
    }

    final hasExistingImages = existing.any((e) => !e.isVideo);
    final hasExistingVideo = existing.any((e) => e.isVideo);

    final choice = await _showSourceSheet(
      context,
      limits: limits,
      allowImages: limits.images.enabled && !hasExistingVideo,
      allowVideos: limits.videos.enabled && !hasExistingImages && !hasExistingVideo,
    );
    if (choice == null || !context.mounted) return null;

    switch (choice) {
      case _ChatMediaChoice.galleryPhotos:
        return _pickImages(
          context: context,
          limits: limits,
          existing: existing,
          fromCamera: false,
        );
      case _ChatMediaChoice.cameraPhoto:
        return _pickImages(
          context: context,
          limits: limits,
          existing: existing,
          fromCamera: true,
        );
      case _ChatMediaChoice.galleryVideo:
        return _pickVideo(
          context: context,
          limits: limits,
          fromCamera: false,
        );
      case _ChatMediaChoice.cameraVideo:
        return _pickVideo(
          context: context,
          limits: limits,
          fromCamera: true,
        );
    }
  }

  static Future<_ChatMediaChoice?> _showSourceSheet(
    BuildContext context, {
    required ChatMediaLimits limits,
    required bool allowImages,
    required bool allowVideos,
  }) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final colors = AppColors.of(context);
    final remaining = limits.usage.userRemaining;

    return showModalBottomSheet<_ChatMediaChoice>(
      context: context,
      showDragHandle: true,
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isAr ? 'إرفاق وسائط' : 'Attach media',
                        style: TextStyle(
                          fontSize: 15.5.sp,
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    if (remaining != null && remaining <= 5)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: colors.isDark
                              ? const Color(0xFF232836)
                              : const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          isAr
                              ? 'متبقي لك اليوم $remaining مرفقات'
                              : '$remaining uploads left today',
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 10.h),
                if (allowImages) ...[
                  _optionTile(
                    context: ctx,
                    icon: Icons.photo_library_outlined,
                    title: isAr ? 'صور من المعرض' : 'Photos from gallery',
                    subtitle: isAr
                        ? 'حتى ${limits.images.maxPerMessage} صور في الرسالة'
                        : 'Up to ${limits.images.maxPerMessage} photos per message',
                    onTap: () => Navigator.pop(ctx, _ChatMediaChoice.galleryPhotos),
                  ),
                  _optionTile(
                    context: ctx,
                    icon: Icons.camera_alt_outlined,
                    title: isAr ? 'التقاط صورة بالكاميرا' : 'Take a photo',
                    onTap: () => Navigator.pop(ctx, _ChatMediaChoice.cameraPhoto),
                  ),
                ],
                if (allowVideos) ...[
                  _optionTile(
                    context: ctx,
                    icon: Icons.video_library_outlined,
                    title: isAr ? 'فيديو من المعرض' : 'Video from gallery',
                    subtitle: limits.videos.maxDurationSeconds != null
                        ? (isAr
                              ? 'الحد الأقصى ${limits.videos.maxDurationSeconds} ثانية'
                              : 'Max ${limits.videos.maxDurationSeconds} seconds')
                        : null,
                    onTap: () => Navigator.pop(ctx, _ChatMediaChoice.galleryVideo),
                  ),
                  _optionTile(
                    context: ctx,
                    icon: Icons.videocam_outlined,
                    title: isAr ? 'تصوير فيديو قصير' : 'Record short video',
                    onTap: () => Navigator.pop(ctx, _ChatMediaChoice.cameraVideo),
                  ),
                ],
                if (!allowImages && !allowVideos)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    child: Text(
                      isAr
                          ? 'لا يمكن إضافة المزيد من المرفقات لهذه الرسالة'
                          : 'Cannot add more attachments to this message',
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Widget _optionTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    final colors = AppColors.of(context);
    final accent = colors.isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
      leading: Container(
        width: 38.r,
        height: 38.r,
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: accent, size: 20.sp),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 13.5.sp,
          fontWeight: FontWeight.w600,
          color: colors.textPrimary,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle,
              style: TextStyle(fontSize: 11.5.sp, color: colors.textSecondary),
            ),
      onTap: onTap,
    );
  }

  static Future<List<StagedChatAttachment>?> _pickImages({
    required BuildContext context,
    required ChatMediaLimits limits,
    required List<StagedChatAttachment> existing,
    required bool fromCamera,
  }) async {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final imgLimits = limits.images;
    final maxPerMsg = imgLimits.maxPerMessage > 0
        ? imgLimits.maxPerMessage
        : limits.maxFilesTotal;
    final cap = maxPerMsg < limits.maxFilesTotal
        ? maxPerMsg
        : limits.maxFilesTotal;
    var slotsLeft = cap - existing.length;
    if (limits.usage.userRemaining != null &&
        limits.usage.userRemaining! < slotsLeft) {
      slotsLeft = limits.usage.userRemaining!;
    }
    if (slotsLeft <= 0) {
      AppToast.showInfo(
        context,
        isAr
            ? 'الحد الأقصى للصور في الرسالة الواحدة هو $cap'
            : 'Maximum $cap photos per message',
      );
      return null;
    }

    final maxEdge = imgLimits.maxEdgePx?.toDouble();
    final picked = <XFile>[];
    if (fromCamera) {
      final file = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: maxEdge,
        maxHeight: maxEdge,
        imageQuality: 85,
      );
      if (file != null) picked.add(file);
    } else {
      final files = await _picker.pickMultiImage(
        maxWidth: maxEdge,
        maxHeight: maxEdge,
        imageQuality: 85,
        limit: slotsLeft > 1 ? slotsLeft : null,
      );
      picked.addAll(files);
    }
    if (picked.isEmpty || !context.mounted) return null;

    final result = <StagedChatAttachment>[];
    for (final file in picked.take(slotsLeft)) {
      if (!_isExtensionAllowed(file.path, imgLimits.extensions)) {
        if (context.mounted) {
          AppToast.showInfo(
            context,
            isAr ? 'صيغة الصورة غير مدعومة' : 'Unsupported image format',
          );
        }
        continue;
      }
      final bytes = await File(file.path).length();
      if (imgLimits.maxBytes > 0 && bytes > imgLimits.maxBytes) {
        final maxMb = (imgLimits.maxKilobytes / 1024).toStringAsFixed(1);
        if (context.mounted) {
          AppToast.showInfo(
            context,
            isAr
                ? 'حجم الصورة يتجاوز الحد الأقصى ($maxMb ميجابايت)'
                : 'Image exceeds the maximum size ($maxMb MB)',
          );
        }
        continue;
      }
      result.add(StagedChatAttachment(path: file.path, kind: 'image'));
    }

    if (picked.length > slotsLeft && context.mounted) {
      AppToast.showInfo(
        context,
        isAr
            ? 'تم اختيار أول $slotsLeft صور فقط حسب الحد المسموح'
            : 'Selected only the first $slotsLeft photos per message limit',
      );
    }

    return result.isEmpty ? null : result;
  }

  static Future<List<StagedChatAttachment>?> _pickVideo({
    required BuildContext context,
    required ChatMediaLimits limits,
    required bool fromCamera,
  }) async {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final vidLimits = limits.videos;
    final maxSec = vidLimits.maxDurationSeconds;

    final file = await _picker.pickVideo(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxDuration: maxSec != null ? Duration(seconds: maxSec) : null,
    );
    if (file == null || !context.mounted) return null;

    if (!_isExtensionAllowed(file.path, vidLimits.extensions)) {
      AppToast.showInfo(
        context,
        isAr ? 'صيغة الفيديو غير مدعومة' : 'Unsupported video format',
      );
      return null;
    }

    final bytes = await File(file.path).length();
    if (vidLimits.maxBytes > 0 && bytes > vidLimits.maxBytes) {
      final maxMb = (vidLimits.maxKilobytes / 1024).toStringAsFixed(0);
      if (context.mounted) {
        AppToast.showInfo(
          context,
          isAr
              ? 'حجم الفيديو يتجاوز الحد الأقصى ($maxMb ميجابايت)'
              : 'Video exceeds the maximum size ($maxMb MB)',
        );
      }
      return null;
    }

    int? durationSec;
    VideoPlayerController? probe;
    try {
      probe = VideoPlayerController.file(File(file.path));
      await probe.initialize();
      durationSec = probe.value.duration.inSeconds;
    } catch (_) {
      // If local probing fails on an exotic codec, server will still validate.
    } finally {
      await probe?.dispose();
    }

    if (maxSec != null && durationSec != null && durationSec > maxSec) {
      if (context.mounted) {
        AppToast.showInfo(
          context,
          isAr
              ? 'الحد الأقصى لمدة الفيديو هو $maxSec ثانية'
              : 'Maximum video duration is $maxSec seconds',
        );
      }
      return null;
    }

    return [
      StagedChatAttachment(
        path: file.path,
        kind: 'video',
        durationSeconds: durationSec,
      ),
    ];
  }

  static bool _isExtensionAllowed(String path, List<String> allowed) {
    if (allowed.isEmpty) return true;
    final dot = path.lastIndexOf('.');
    if (dot == -1 || dot == path.length - 1) return true;
    final ext = path.substring(dot + 1).toLowerCase();
    return allowed.contains(ext);
  }
}
