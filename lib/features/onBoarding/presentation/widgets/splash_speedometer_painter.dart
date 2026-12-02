import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';

class SpeedometerArcPainter extends CustomPainter {
  final double progress;

  SpeedometerArcPainter({required this.progress});

  static const List<String> _speedLabels = [
    '0',
    '40',
    '80',
    '120',
    '160',
    '200',
    '240',
  ];

  static final Map<String, TextPainter> _labelPainterCache = {};

  static TextPainter _getLabelPainter(
    String text,
    double fontSize,
    bool reached,
  ) {
    final key = '${text}_${fontSize.toStringAsFixed(1)}_$reached';
    return _labelPainterCache.putIfAbsent(
      key,
      () => TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: fontSize,
            fontFamily: 'monospace',
            fontWeight: FontWeight.w600,
            color: reached
                ? AppColors.roadikYellow
                : Colors.white.withValues(alpha: 0.35),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8.w;

    // 135 deg to 405 deg = 270 deg (standard automotive tachometer sweep)
    const startAngle = 135 * (math.pi / 180);
    const totalSweep = 270 * (math.pi / 180);

    // 1. Ultra-thin Outer Guide Bezel Ring
    final bezelPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8.w;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius + 2.5.w),
      startAngle,
      totalSweep,
      false,
      bezelPaint,
    );

    // 2. Track Background Arc (Subdued Dark Track)
    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8.w
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      totalSweep,
      false,
      trackPaint,
    );

    // 3. Active Colored Rev Arc with Dynamic Gradient
    if (progress > 0) {
      final activeSweep = totalSweep * progress.clamp(0.0, 1.0);
      final rect = Rect.fromCircle(center: center, radius: radius);

      final activePaint = Paint()
        ..shader = SweepGradient(
          startAngle: startAngle,
          endAngle: startAngle + totalSweep,
          colors: [AppColors.primary, AppColors.secondary],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.6.w
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, startAngle, activeSweep, false, activePaint);

      // Crisp Needle Head Indicator (no GPU blur stutter)
      final headAngle = startAngle + activeSweep;
      final headX = center.dx + radius * math.cos(headAngle);
      final headY = center.dy + radius * math.sin(headAngle);

      final haloPaint = Paint()
        ..color = AppColors.secondary.withValues(alpha: 0.24)
        ..style = PaintingStyle.fill;

      final dotPaint = Paint()
        ..color = AppColors.secondary
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(headX, headY), 4.6.r, haloPaint);
      canvas.drawCircle(Offset(headX, headY), 2.4.r, dotPaint);
    }

    // 4. Sharp High-Precision Instrument Ticks (24 Segments)
    const tickCount = 24;
    for (int i = 0; i <= tickCount; i++) {
      final t = i / tickCount;
      final angle = startAngle + (totalSweep * t);
      final isMajor = i % 4 == 0; // 0, 4, 8, 12, 16, 20, 24 (7 majors)
      final isMedium = !isMajor && i % 2 == 0;
      final isActive = t <= progress;

      final tickLength = isMajor ? 6.5.w : (isMedium ? 4.0.w : 2.5.w);
      final strokeW = isMajor ? 1.4.w : (isMedium ? 0.9.w : 0.7.w);

      final innerR = radius - 1.5.w - tickLength;
      final outerR = radius - 1.5.w;

      final tickPaint = Paint()
        ..color = isActive
            ? (isMajor
                  ? AppColors.roadikYellow
                  : AppColors.roadikYellow.withValues(alpha: 0.75))
            : Colors.white.withValues(
                alpha: isMajor ? 0.35 : (isMedium ? 0.20 : 0.10),
              )
        ..strokeWidth = strokeW
        ..strokeCap = StrokeCap.round;

      final x1 = center.dx + innerR * math.cos(angle);
      final y1 = center.dy + innerR * math.sin(angle);
      final x2 = center.dx + outerR * math.cos(angle);
      final y2 = center.dy + outerR * math.sin(angle);

      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), tickPaint);
    }

    // 5. Minimalist High-Precision Speed Numerals (0, 40, 80, 120, 160, 200, 240)
    final numRadius = radius - 15.0.w;
    final labelFontSize = 7.2.sp;
    for (int j = 0; j < _speedLabels.length; j++) {
      final t = j / (_speedLabels.length - 1);
      final angle = startAngle + (totalSweep * t);
      final numX = center.dx + numRadius * math.cos(angle);
      final numY = center.dy + numRadius * math.sin(angle);
      final isReached = progress >= t;

      final tp = _getLabelPainter(_speedLabels[j], labelFontSize, isReached);
      tp.paint(canvas, Offset(numX - tp.width / 2, numY - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant SpeedometerArcPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// Dynamic sports car front widget that casts twin headlight beams
