import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';

class SpeedometerArcPainter extends CustomPainter {
  final Animation<double> progress;

  SpeedometerArcPainter({required this.progress}) : super(repaint: progress);

  static const double _startAngle = 135 * (math.pi / 180);
  static const double _totalSweep = 270 * (math.pi / 180);
  static const int _tickCount = 24;

  static const List<String> _speedLabels = [
    '0',
    '40',
    '80',
    '120',
    '160',
    '200',
    '240',
  ];

  // Precomputed unit-circle vectors eliminate 32 trig calls per frame.
  static final List<Offset> _tickUnitVectors = List<Offset>.generate(
    _tickCount + 1,
    (i) {
      final angle = _startAngle + (_totalSweep * (i / _tickCount));
      return Offset(math.cos(angle), math.sin(angle));
    },
    growable: false,
  );

  static final List<Offset> _labelUnitVectors = List<Offset>.generate(
    _speedLabels.length,
    (j) {
      final angle =
          _startAngle + (_totalSweep * (j / (_speedLabels.length - 1)));
      return Offset(math.cos(angle), math.sin(angle));
    },
    growable: false,
  );

  static final Map<String, TextPainter> _labelPainterCache = {};

  final Paint _bezelPaint = Paint()
    ..color = Colors.white.withValues(alpha: 0.12)
    ..style = PaintingStyle.stroke;

  final Paint _trackPaint = Paint()
    ..color = Colors.white.withValues(alpha: 0.08)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final Paint _activePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  final Paint _haloPaint = Paint()..style = PaintingStyle.fill;
  final Paint _dotPaint = Paint()..style = PaintingStyle.fill;
  final Paint _tickPaint = Paint()..strokeCap = StrokeCap.round;

  Size? _cachedShaderSize;
  Color? _cachedPrimary;
  Color? _cachedSecondary;
  Shader? _cachedActiveShader;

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
    final value = progress.value.clamp(0.0, 1.0);
    final wUnit = 1.w;
    final rUnit = 1.r;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - (8.0 * wUnit);

    // 1. Ultra-thin Outer Guide Bezel Ring
    _bezelPaint.strokeWidth = 0.8 * wUnit;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius + (2.5 * wUnit)),
      _startAngle,
      _totalSweep,
      false,
      _bezelPaint,
    );

    // 2. Track Background Arc (Subdued Dark Track)
    _trackPaint.strokeWidth = 2.8 * wUnit;
    final arcRect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(
      arcRect,
      _startAngle,
      _totalSweep,
      false,
      _trackPaint,
    );

    // 3. Active Colored Rev Arc with Cached Sweep Shader
    if (value > 0) {
      final activeSweep = _totalSweep * value;
      final primary = AppColors.primary;
      final secondary = AppColors.secondary;

      if (_cachedActiveShader == null ||
          _cachedShaderSize != size ||
          _cachedPrimary != primary ||
          _cachedSecondary != secondary) {
        _cachedShaderSize = size;
        _cachedPrimary = primary;
        _cachedSecondary = secondary;
        _cachedActiveShader = SweepGradient(
          startAngle: _startAngle,
          endAngle: _startAngle + _totalSweep,
          colors: [primary, secondary],
        ).createShader(arcRect);
      }

      _activePaint
        ..shader = _cachedActiveShader
        ..strokeWidth = 3.6 * wUnit;

      canvas.drawArc(arcRect, _startAngle, activeSweep, false, _activePaint);

      // Crisp Needle Head Indicator (no GPU blur stutter)
      final headAngle = _startAngle + activeSweep;
      final headCenter = Offset(
        center.dx + radius * math.cos(headAngle),
        center.dy + radius * math.sin(headAngle),
      );

      _haloPaint.color = secondary.withValues(alpha: 0.24);
      _dotPaint.color = secondary;

      canvas.drawCircle(headCenter, 4.6 * rUnit, _haloPaint);
      canvas.drawCircle(headCenter, 2.4 * rUnit, _dotPaint);
    }

    // 4. Sharp High-Precision Instrument Ticks (24 Segments)
    final outerR = radius - (1.5 * wUnit);
    final majorLen = 6.5 * wUnit;
    final mediumLen = 4.0 * wUnit;
    final minorLen = 2.5 * wUnit;
    final majorStroke = 1.4 * wUnit;
    final mediumStroke = 0.9 * wUnit;
    final minorStroke = 0.7 * wUnit;
    final activeMinorYellow = AppColors.roadikYellow.withValues(alpha: 0.75);
    final inactiveMajor = Colors.white.withValues(alpha: 0.35);
    final inactiveMedium = Colors.white.withValues(alpha: 0.20);
    final inactiveMinor = Colors.white.withValues(alpha: 0.10);

    for (int i = 0; i <= _tickCount; i++) {
      final t = i / _tickCount;
      final unit = _tickUnitVectors[i];
      final isMajor = i % 4 == 0; // 0, 4, 8, 12, 16, 20, 24 (7 majors)
      final isMedium = !isMajor && i % 2 == 0;
      final isActive = t <= value;

      final tickLength = isMajor ? majorLen : (isMedium ? mediumLen : minorLen);
      final innerR = outerR - tickLength;

      _tickPaint
        ..color = isActive
            ? (isMajor ? AppColors.roadikYellow : activeMinorYellow)
            : (isMajor
                  ? inactiveMajor
                  : (isMedium ? inactiveMedium : inactiveMinor))
        ..strokeWidth = isMajor
            ? majorStroke
            : (isMedium ? mediumStroke : minorStroke);

      canvas.drawLine(
        Offset(center.dx + innerR * unit.dx, center.dy + innerR * unit.dy),
        Offset(center.dx + outerR * unit.dx, center.dy + outerR * unit.dy),
        _tickPaint,
      );
    }

    // 5. Minimalist High-Precision Speed Numerals (0, 40, 80, 120, 160, 200, 240)
    final numRadius = radius - (15.0 * wUnit);
    final labelFontSize = 7.2.sp;
    for (int j = 0; j < _speedLabels.length; j++) {
      final t = j / (_speedLabels.length - 1);
      final unit = _labelUnitVectors[j];
      final numX = center.dx + numRadius * unit.dx;
      final numY = center.dy + numRadius * unit.dy;
      final isReached = value >= t;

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
