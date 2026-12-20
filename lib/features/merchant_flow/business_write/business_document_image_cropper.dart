import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';

class DocumentCropPresetSpec {
  const DocumentCropPresetSpec({
    required this.key,
    required this.aspectRatio,
    required this.targetWidth,
    required this.targetHeight,
    required this.isFree,
    required this.ratioLabel,
  });

  final String key;
  final double? aspectRatio;
  final int targetWidth;
  final int targetHeight;
  final bool isFree;
  final String ratioLabel;

  String get dimensionsLabel => '$targetWidth×$targetHeight';

  static DocumentCropPresetSpec resolve(String? preset) {
    switch (preset?.trim().toLowerCase()) {
      case 'id_card':
        return const DocumentCropPresetSpec(
          key: 'id_card',
          aspectRatio: 3 / 2,
          targetWidth: 1200,
          targetHeight: 800,
          isFree: false,
          ratioLabel: '3:2',
        );
      case 'document_a4':
        return const DocumentCropPresetSpec(
          key: 'document_a4',
          aspectRatio: 3 / 4,
          targetWidth: 1050,
          targetHeight: 1400,
          isFree: false,
          ratioLabel: '3:4',
        );
      case 'logo':
      case 'avatar':
        return const DocumentCropPresetSpec(
          key: 'logo',
          aspectRatio: 1,
          targetWidth: 512,
          targetHeight: 512,
          isFree: false,
          ratioLabel: '1:1',
        );
      case 'cover':
        return const DocumentCropPresetSpec(
          key: 'cover',
          aspectRatio: 9 / 4,
          targetWidth: 900,
          targetHeight: 400,
          isFree: false,
          ratioLabel: '9:4',
        );
      case 'document_free':
      default:
        return const DocumentCropPresetSpec(
          key: 'document_free',
          aspectRatio: null,
          targetWidth: 1600,
          targetHeight: 1600,
          isFree: true,
          ratioLabel: 'Free',
        );
    }
  }
}

class BusinessDocumentImageCropper {
  const BusinessDocumentImageCropper._();

  /// Opens a full-screen framing/cropping editor with left/right 90° rotation
  /// and a 3x3 rule-of-thirds grid for an image file at [path], matching [cropPreset].
  static Future<String?> cropFile(
    BuildContext context, {
    required String path,
    String? cropPreset,
    String? title,
    String? filePrefix,
  }) async {
    ui.Image uiImage;
    try {
      final bytes = await File(path).readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      try {
        final frame = await codec.getNextFrame();
        uiImage = frame.image;
      } finally {
        codec.dispose();
      }
    } catch (_) {
      return null;
    }
    if (!context.mounted) {
      uiImage.dispose();
      return null;
    }

    final preset = DocumentCropPresetSpec.resolve(cropPreset);
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _CropDocumentImageScreen(
          initialImage: uiImage,
          preset: preset,
          title: title,
          filePrefix: filePrefix ?? 'roadik_doc',
        ),
      ),
    );
    return result;
  }
}

class _CropDocumentImageScreen extends StatefulWidget {
  const _CropDocumentImageScreen({
    required this.initialImage,
    required this.preset,
    this.title,
    required this.filePrefix,
  });

  final ui.Image initialImage;
  final DocumentCropPresetSpec preset;
  final String? title;
  final String filePrefix;

  @override
  State<_CropDocumentImageScreen> createState() =>
      _CropDocumentImageScreenState();
}

class _CropDocumentImageScreenState extends State<_CropDocumentImageScreen> {
  final TransformationController _controller = TransformationController();
  late ui.Image _currentImage = widget.initialImage;
  double _vpW = 0;
  double _vpH = 0;
  double _fittedW = 0;
  double _fittedH = 0;
  bool _initialized = false;
  bool _rotating = false;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    _currentImage.dispose();
    super.dispose();
  }

  double get _frameRatio {
    if (!widget.preset.isFree && widget.preset.aspectRatio != null) {
      return widget.preset.aspectRatio!;
    }
    final natural = _currentImage.width / _currentImage.height;
    return natural.clamp(0.55, 1.85);
  }

  void _ensureInitialTransform(double vpW, double vpH) {
    final imgW = _currentImage.width.toDouble();
    final imgH = _currentImage.height.toDouble();
    final coverScale = math.max(vpW / imgW, vpH / imgH);
    final fittedW = imgW * coverScale;
    final fittedH = imgH * coverScale;

    if (!_initialized ||
        (_vpW - vpW).abs() > 0.5 ||
        (_vpH - vpH).abs() > 0.5) {
      _vpW = vpW;
      _vpH = vpH;
      _fittedW = fittedW;
      _fittedH = fittedH;
      final tx = (vpW - fittedW) / 2;
      final ty = (vpH - fittedH) / 2;
      _controller.value = Matrix4.translationValues(tx, ty, 0);
      _initialized = true;
    }
  }

  Future<void> _rotate({required bool clockwise}) async {
    if (_rotating || _saving) return;
    setState(() => _rotating = true);
    try {
      final oldImage = _currentImage;
      final newW = oldImage.height;
      final newH = oldImage.width;

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      if (clockwise) {
        canvas.translate(newW.toDouble(), 0);
        canvas.rotate(math.pi / 2);
      } else {
        canvas.translate(0, newH.toDouble());
        canvas.rotate(-math.pi / 2);
      }
      canvas.drawImage(
        oldImage,
        Offset.zero,
        Paint()..filterQuality = FilterQuality.high,
      );
      final picture = recorder.endRecording();
      final rotated = await picture.toImage(newW, newH);
      picture.dispose();

      if (!mounted) {
        rotated.dispose();
        return;
      }
      setState(() {
        _currentImage = rotated;
        _initialized = false;
        _rotating = false;
      });
      oldImage.dispose();
    } catch (_) {
      if (mounted) setState(() => _rotating = false);
    }
  }

  Future<void> _confirmCrop() async {
    if (_saving || _rotating || !_initialized) return;
    setState(() => _saving = true);
    try {
      final inv = Matrix4.inverted(_controller.value);
      final topLeft = MatrixUtils.transformPoint(inv, Offset.zero);
      final bottomRight = MatrixUtils.transformPoint(inv, Offset(_vpW, _vpH));

      final imgW = _currentImage.width.toDouble();
      final imgH = _currentImage.height.toDouble();
      final scaleX = imgW / _fittedW;
      final scaleY = imgH / _fittedH;

      final left = (topLeft.dx * scaleX).clamp(0.0, imgW - 1);
      final top = (topLeft.dy * scaleY).clamp(0.0, imgH - 1);
      final right = (bottomRight.dx * scaleX).clamp(left + 1, imgW);
      final bottom = (bottomRight.dy * scaleY).clamp(top + 1, imgH);

      final srcRect = Rect.fromLTRB(left, top, right, bottom);

      int outW;
      int outH;
      if (widget.preset.isFree) {
        final srcW = srcRect.width;
        final srcH = srcRect.height;
        const maxDim = 1600.0;
        final downscale = math.min(1.0, math.min(maxDim / srcW, maxDim / srcH));
        outW = math.max(1, (srcW * downscale).round());
        outH = math.max(1, (srcH * downscale).round());
      } else {
        outW = widget.preset.targetWidth;
        outH = widget.preset.targetHeight;
      }

      final dstRect = Rect.fromLTWH(0, 0, outW.toDouble(), outH.toDouble());
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawImageRect(
        _currentImage,
        srcRect,
        dstRect,
        Paint()..filterQuality = FilterQuality.high,
      );
      final picture = recorder.endRecording();
      final cropped = await picture.toImage(outW, outH);
      final byteData = await cropped.toByteData(format: ui.ImageByteFormat.png);
      cropped.dispose();
      picture.dispose();

      if (byteData == null) {
        if (mounted) setState(() => _saving = false);
        return;
      }

      final file = File(
        '${Directory.systemTemp.path}/${widget.filePrefix}_${DateTime.now().microsecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
      if (mounted) Navigator.of(context).pop(file.path);
    } catch (_) {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final accent = isDark ? AppColors.roadikYellow : AppColors.roadikRed;
    final ratio = _frameRatio;
    final headerTitle = widget.title?.trim().isNotEmpty == true
        ? widget.title!.trim()
        : (isAr ? 'ضبط الصورة' : 'Crop image');

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.preset.isFree
              ? headerTitle
              : '$headerTitle (${widget.preset.ratioLabel})',
          style: TextStyle(fontSize: 14.5.sp, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            key: const ValueKey('doc-crop-rotate-left-btn'),
            tooltip: isAr ? 'تدوير لليسار' : 'Rotate left',
            onPressed:
                _rotating || _saving ? null : () => _rotate(clockwise: false),
            icon: const Icon(Icons.rotate_left_rounded),
          ),
          IconButton(
            key: const ValueKey('doc-crop-rotate-btn'),
            tooltip: isAr ? 'تدوير لليمين' : 'Rotate right',
            onPressed:
                _rotating || _saving ? null : () => _rotate(clockwise: true),
            icon: const Icon(Icons.rotate_right_rounded),
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          children: [
            SizedBox(height: 10.h),
            Text(
              widget.preset.isFree
                  ? (isAr
                        ? 'اسحب أو كبّر أو دوّر الصورة لضبطها داخل الإطار (حتى ${widget.preset.dimensionsLabel})'
                        : 'Drag, pinch, or rotate to frame clearly (max ${widget.preset.dimensionsLabel})')
                  : (isAr
                        ? 'اسحب أو كبّر أو دوّر الصورة لضبطها داخل الإطار · المقاس المُصدَّر: ${widget.preset.dimensionsLabel}'
                        : 'Drag, pinch, or rotate to frame clearly · Exported size: ${widget.preset.dimensionsLabel}'),
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 11.5.sp),
            ),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: ratio,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      _ensureInitialTransform(
                        constraints.maxWidth,
                        constraints.maxHeight,
                      );
                      final radius = BorderRadius.circular(12.r);
                      return ClipRRect(
                        borderRadius: radius,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            InteractiveViewer(
                              constrained: false,
                              transformationController: _controller,
                              minScale: 1.0,
                              maxScale: 4.5,
                              boundaryMargin: EdgeInsets.zero,
                              child: SizedBox(
                                width: _fittedW,
                                height: _fittedH,
                                child: RawImage(
                                  image: _currentImage,
                                  fit: BoxFit.fill,
                                ),
                              ),
                            ),
                            IgnorePointer(
                              child: CustomPaint(
                                painter: _CropThirdsGridPainter(
                                  lineColor: Colors.white.withValues(alpha: 0.35),
                                ),
                              ),
                            ),
                            IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  border: Border.all(color: accent, width: 2),
                                  borderRadius: radius,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.only(bottom: 18.h),
                child: Row(
                  children: [
                    IconButton.outlined(
                      tooltip: isAr ? 'تدوير لليسار' : 'Rotate left',
                      onPressed: _rotating || _saving
                          ? null
                          : () => _rotate(clockwise: false),
                      style: IconButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white24),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      icon: const Icon(Icons.rotate_left_rounded, size: 20),
                    ),
                    SizedBox(width: 8.w),
                    IconButton.outlined(
                      tooltip: isAr ? 'تدوير لليمين' : 'Rotate right',
                      onPressed: _rotating || _saving
                          ? null
                          : () => _rotate(clockwise: true),
                      style: IconButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white24),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      icon: const Icon(Icons.rotate_right_rounded, size: 20),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: SizedBox(
                        height: 46.h,
                        child: ElevatedButton(
                          key: const ValueKey('doc-crop-confirm-btn'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accent,
                            foregroundColor: isDark
                                ? Colors.black
                                : Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          onPressed: _saving || _rotating ? null : _confirmCrop,
                          child: _saving
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: isDark ? Colors.black : Colors.white,
                                  ),
                                )
                              : Text(
                                  isAr ? 'حفظ الاقتصاص' : 'Save crop',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CropThirdsGridPainter extends CustomPainter {
  const _CropThirdsGridPainter({required this.lineColor});

  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.0;

    final wThird = size.width / 3;
    final hThird = size.height / 3;

    canvas.drawLine(Offset(wThird, 0), Offset(wThird, size.height), paint);
    canvas.drawLine(
      Offset(wThird * 2, 0),
      Offset(wThird * 2, size.height),
      paint,
    );
    canvas.drawLine(Offset(0, hThird), Offset(size.width, hThird), paint);
    canvas.drawLine(
      Offset(0, hThird * 2),
      Offset(size.width, hThird * 2),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CropThirdsGridPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor;
}
