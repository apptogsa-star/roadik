import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_colors.dart';

/// Minimal, sleek post-ignition loading bar that floats cleanly over the
/// bottom atmospheric scrim without boxing out the illuminated car.
///
/// Performance guarantees (locked 60fps, zero stutter):
/// - Zero `Opacity` widgets (alpha is baked directly into colors -> zero GPU saveLayers).
/// - Zero blurred `Text` shadows (eliminates per-frame Gaussian glyph blur on changing numbers).
/// - Zero `FractionallySizedBox` relayout per frame (track + gradient fill paint directly
///   via a cached `CustomPainter`).
/// - Fixed-width tabular percentage slot prevents horizontal row reflow as digits grow
///   from `1%` to `10%` to `100%`.
class SplashBottomBar extends StatefulWidget {
  const SplashBottomBar({
    super.key,
    required this.progress,
    required this.bottomBarOpacity,
  });

  final Animation<double> progress;
  final Animation<double> bottomBarOpacity;

  @override
  State<SplashBottomBar> createState() => _SplashBottomBarState();
}

class _SplashBottomBarState extends State<SplashBottomBar> {
  late Listenable _mergedAnimation;
  late _SplashProgressTrackPainter _trackPainter;

  @override
  void initState() {
    super.initState();
    _initBindings();
  }

  @override
  void didUpdateWidget(covariant SplashBottomBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress ||
        oldWidget.bottomBarOpacity != widget.bottomBarOpacity) {
      _initBindings();
    }
  }

  void _initBindings() {
    _mergedAnimation = Listenable.merge([
      widget.progress,
      widget.bottomBarOpacity,
    ]);
    _trackPainter = _SplashProgressTrackPainter(
      progress: widget.progress,
      opacity: widget.bottomBarOpacity,
      repaint: _mergedAnimation,
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewSize = MediaQuery.sizeOf(context);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final bottomOffset =
        bottomInset + (viewSize.height * 0.036).clamp(16.0, 34.0);
    final sidePadding = (viewSize.width * 0.085).clamp(22.0, 36.0);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final barHeight = 3.5.h;

    final textDirection = Directionality.of(context);
    _trackPainter.textDirection = textDirection;

    return Positioned(
      left: sidePadding,
      right: sidePadding,
      bottom: bottomOffset,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _mergedAnimation,
          builder: (context, _) {
            final opacity = widget.bottomBarOpacity.value.clamp(0.0, 1.0);
            if (opacity <= 0.005) return const SizedBox.shrink();

            final clampedProgress = widget.progress.value.clamp(0.0, 1.0);
            // Equal slice for every integer 1..99, landing on 100 at exact 1.0
            // so 99% never lingers longer than any other number.
            final percent = (1 + (clampedProgress * 99)).floor().clamp(1, 100);
            final isReady = percent >= 100;

            final labelColor = (isReady ? AppColors.secondary : Colors.white)
                .withValues(alpha: (isReady ? 1.0 : 0.88) * opacity);
            final percentColor = AppColors.secondary.withValues(alpha: opacity);

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        isReady
                            ? (isAr ? 'جاهز للانطلاق' : 'SYSTEM READY')
                            : (isAr
                                  ? 'جاري تهيئة الطريق...'
                                  : 'PREPARING ROAD...'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: labelColor,
                          fontWeight: FontWeight.w600,
                          letterSpacing: isAr ? 0.0 : 0.4,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    SizedBox(
                      width: 40.w,
                      child: Text(
                        '$percent%',
                        maxLines: 1,
                        softWrap: false,
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          color: percentColor,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                SizedBox(
                  height: barHeight,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _trackPainter,
                    size: Size(double.infinity, barHeight),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SplashProgressTrackPainter extends CustomPainter {
  _SplashProgressTrackPainter({
    required this.progress,
    required this.opacity,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final Animation<double> progress;
  final Animation<double> opacity;
  TextDirection textDirection = TextDirection.rtl;

  final Paint _trackPaint = Paint()..style = PaintingStyle.fill;
  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;

  Size? _cachedSize;
  Color? _cachedPrimary;
  Color? _cachedSecondary;
  TextDirection? _cachedDirection;
  Shader? _cachedShader;

  @override
  void paint(Canvas canvas, Size size) {
    final alpha = opacity.value.clamp(0.0, 1.0);
    if (alpha <= 0.005 || size.width <= 0 || size.height <= 0) return;

    final radius = Radius.circular(size.height * 0.5);
    final trackRect = RRect.fromRectAndRadius(Offset.zero & size, radius);

    _trackPaint.color = Colors.white.withValues(alpha: 0.14 * alpha);
    canvas.drawRRect(trackRect, _trackPaint);

    final fillFraction = (0.01 + progress.value.clamp(0.0, 1.0) * 0.99).clamp(
      0.01,
      1.0,
    );
    final fillWidth = (size.width * fillFraction).clamp(
      size.height,
      size.width,
    );

    final primary = AppColors.primary;
    final secondary = AppColors.secondary;
    final isRtl = textDirection == TextDirection.rtl;
    if (_cachedShader == null ||
        _cachedSize != size ||
        _cachedPrimary != primary ||
        _cachedSecondary != secondary ||
        _cachedDirection != textDirection) {
      _cachedSize = size;
      _cachedPrimary = primary;
      _cachedSecondary = secondary;
      _cachedDirection = textDirection;
      _cachedShader = LinearGradient(
        begin: isRtl ? Alignment.centerRight : Alignment.centerLeft,
        end: isRtl ? Alignment.centerLeft : Alignment.centerRight,
        colors: [primary, secondary],
      ).createShader(Offset.zero & size);
    }

    _fillPaint
      ..shader = _cachedShader
      ..color = Colors.white.withValues(alpha: alpha);

    final left = isRtl ? (size.width - fillWidth) : 0.0;
    final fillRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, 0, fillWidth, size.height),
      radius,
    );
    canvas.drawRRect(fillRect, _fillPaint);
  }

  @override
  bool shouldRepaint(covariant _SplashProgressTrackPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.opacity != opacity;
  }
}
