import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'business_document_image_cropper.dart';

class BusinessBrandImageCropper {
  const BusinessBrandImageCropper._();

  /// Picks an image from [source] and lets the user frame, rotate, and crop it
  /// into the backend-required aspect ratio:
  /// 1:1 (512x512) for logo, 9:4 (900x400) for cover.
  static Future<String?> pickAndCrop(
    BuildContext context, {
    required bool isLogo,
    ImageSource source = ImageSource.gallery,
  }) async {
    final picked = await ImagePicker().pickImage(source: source);
    if (picked == null || !context.mounted) return null;

    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return BusinessDocumentImageCropper.cropFile(
      context,
      path: picked.path,
      cropPreset: isLogo ? 'logo' : 'cover',
      title: isLogo
          ? (isAr ? 'ضبط الشعار' : 'Adjust logo')
          : (isAr ? 'ضبط صورة الغلاف' : 'Adjust cover'),
      filePrefix: 'roadik_brand',
    );
  }
}
