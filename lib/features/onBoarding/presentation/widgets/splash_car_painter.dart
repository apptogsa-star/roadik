import 'package:flutter/material.dart';
import 'package:roadik/core/utils/app_colors.dart';

class CarFrontSilhouettePainter extends CustomPainter {
  final double headlightsIntensity; // 0.0 to 1.0
  final double speedProgress; // 0.0 to 1.0

  CarFrontSilhouettePainter({
    required this.headlightsIntensity,
    required this.speedProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. DUAL LIGHT BEAMS (Forward road illumination cones)
    if (headlightsIntensity > 0.05) {
      final beamPaint = Paint()
        ..style = PaintingStyle.fill
        ..isAntiAlias = true;

      // Left Light Cone
      final leftBeam = Path()
        ..moveTo(w * 0.22, h * 0.58)
        ..lineTo(w * 0.29, h * 0.58)
        ..lineTo(w * 0.39, h * 1.0)
        ..lineTo(w * 0.03, h * 1.0)
        ..close();

      beamPaint.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFFFF9C4).withValues(alpha: 0.65 * headlightsIntensity),
          AppColors.roadikYellow.withValues(alpha: 0.25 * headlightsIntensity),
          Colors.transparent,
        ],
        stops: const [0.0, 0.35, 1.0],
      ).createShader(Rect.fromLTRB(w * 0.03, h * 0.58, w * 0.39, h * 1.0));

      canvas.drawPath(leftBeam, beamPaint);

      // Right Light Cone
      final rightBeam = Path()
        ..moveTo(w * 0.71, h * 0.58)
        ..lineTo(w * 0.78, h * 0.58)
        ..lineTo(w * 0.97, h * 1.0)
        ..lineTo(w * 0.61, h * 1.0)
        ..close();

      beamPaint.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFFFF9C4).withValues(alpha: 0.65 * headlightsIntensity),
          AppColors.roadikYellow.withValues(alpha: 0.25 * headlightsIntensity),
          Colors.transparent,
        ],
        stops: const [0.0, 0.35, 1.0],
      ).createShader(Rect.fromLTRB(w * 0.61, h * 0.58, w * 0.97, h * 1.0));

      canvas.drawPath(rightBeam, beamPaint);
    }

    // 2. LUXURY SPORTS CAR BODY (Sculpted exotic supercar silhouette)
    final carBody = Path();
    // Aerodynamic double-bubble roof
    carBody.moveTo(w * 0.35, h * 0.23);
    carBody.quadraticBezierTo(w * 0.50, h * 0.21, w * 0.65, h * 0.23);
    // Right pillar & aerodynamic side wing mirror
    carBody.lineTo(w * 0.76, h * 0.43);
    carBody.lineTo(w * 0.84, h * 0.42);
    carBody.lineTo(w * 0.81, h * 0.47);
    // Muscular right shoulder & wheel arch
    carBody.quadraticBezierTo(w * 0.93, h * 0.55, w * 0.89, h * 0.73);
    carBody.lineTo(w * 0.81, h * 0.77);
    // Front carbon-fiber chin splitter
    carBody.lineTo(w * 0.19, h * 0.77);
    // Muscular left shoulder & wheel arch
    carBody.lineTo(w * 0.11, h * 0.73);
    carBody.quadraticBezierTo(w * 0.07, h * 0.55, w * 0.19, h * 0.47);
    // Left mirror
    carBody.lineTo(w * 0.16, h * 0.42);
    carBody.lineTo(w * 0.24, h * 0.43);
    carBody.close();

    // Body Gradient Fill (Deep metallic charcoal & automotive gloss)
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2C3545), Color(0xFF181E29), Color(0xFF0F131A)],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;
    canvas.drawPath(carBody, bodyPaint);

    // Body Precision Edge Highlight
    final strokePaint = Paint()
      ..color = const Color(0xFF3F4D63)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..isAntiAlias = true;
    canvas.drawPath(carBody, strokePaint);

    // Tinted Curved Windshield
    final windshield = Path()
      ..moveTo(w * 0.37, h * 0.25)
      ..quadraticBezierTo(w * 0.50, h * 0.23, w * 0.63, h * 0.25)
      ..lineTo(w * 0.73, h * 0.43)
      ..quadraticBezierTo(w * 0.50, h * 0.46, w * 0.27, h * 0.43)
      ..close();

    final windshieldPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF0B0E14),
          const Color(0xFF1E2838).withValues(alpha: 0.75),
        ],
      ).createShader(Rect.fromLTWH(w * 0.27, h * 0.23, w * 0.46, h * 0.23))
      ..style = PaintingStyle.fill;
    canvas.drawPath(windshield, windshieldPaint);

    // Aerodynamic Hood Strakes & Power Ridges
    final hoodLinePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawLine(
      Offset(w * 0.40, h * 0.46),
      Offset(w * 0.43, h * 0.61),
      hoodLinePaint,
    );
    canvas.drawLine(
      Offset(w * 0.60, h * 0.46),
      Offset(w * 0.57, h * 0.61),
      hoodLinePaint,
    );

    // Front Hex Honeycomb Radiator Grille
    final grille = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.69),
        width: w * 0.38,
        height: h * 0.11,
      ),
      const Radius.circular(3),
    );
    final grillePaint = Paint()
      ..color = const Color(0xFF080A0E)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(grille, grillePaint);

    // Side Air Canards / Intake Vents
    final intakePaint = Paint()
      ..color = const Color(0xFF0C0F14)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.15, h * 0.66, w * 0.11, h * 0.08),
        const Radius.circular(2),
      ),
      intakePaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.74, h * 0.66, w * 0.11, h * 0.08),
        const Radius.circular(2),
      ),
      intakePaint,
    );

    // 3. DUAL MATRIX LED HEADLIGHTS
    final leftLampPos = Offset(w * 0.25, h * 0.58);
    final rightLampPos = Offset(w * 0.75, h * 0.58);

    // Angular aggressive L-cut headlight frames
    final leftLampShape = Path()
      ..moveTo(w * 0.18, h * 0.53)
      ..lineTo(w * 0.30, h * 0.56)
      ..lineTo(w * 0.27, h * 0.62)
      ..lineTo(w * 0.17, h * 0.59)
      ..close();

    final rightLampShape = Path()
      ..moveTo(w * 0.82, h * 0.53)
      ..lineTo(w * 0.70, h * 0.56)
      ..lineTo(w * 0.73, h * 0.62)
      ..lineTo(w * 0.83, h * 0.59)
      ..close();

    // Razor-sharp DRL Eyebrow Blades (Modern supercar daytime running lights)
    final drlPaint = Paint()
      ..color = headlightsIntensity > 0.05
          ? Color.lerp(
              const Color(0xFF4A5568),
              const Color(0xFFFFFFFF),
              headlightsIntensity,
            )!
          : const Color(0xFF384355)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;

    final leftDrl = Path()
      ..moveTo(w * 0.17, h * 0.53)
      ..lineTo(w * 0.30, h * 0.56);
    final rightDrl = Path()
      ..moveTo(w * 0.83, h * 0.53)
      ..lineTo(w * 0.70, h * 0.56);
    canvas.drawPath(leftDrl, drlPaint);
    canvas.drawPath(rightDrl, drlPaint);

    if (headlightsIntensity > 0.05) {
      // IGNITION ACTIVE: Brilliant Xenon Bloom & Halos
      final haloPaint = Paint()..style = PaintingStyle.fill;

      // Left Halo
      haloPaint.shader =
          RadialGradient(
            colors: [
              const Color(
                0xFFFFFDE7,
              ).withValues(alpha: 0.95 * headlightsIntensity),
              AppColors.roadikYellow.withValues(
                alpha: 0.65 * headlightsIntensity,
              ),
              Colors.transparent,
            ],
            stops: const [0.0, 0.40, 1.0],
          ).createShader(
            Rect.fromCircle(
              center: leftLampPos,
              radius: 26.0 * headlightsIntensity,
            ),
          );
      canvas.drawCircle(leftLampPos, 26.0 * headlightsIntensity, haloPaint);

      // Right Halo
      haloPaint.shader =
          RadialGradient(
            colors: [
              const Color(
                0xFFFFFDE7,
              ).withValues(alpha: 0.95 * headlightsIntensity),
              AppColors.roadikYellow.withValues(
                alpha: 0.65 * headlightsIntensity,
              ),
              Colors.transparent,
            ],
            stops: const [0.0, 0.40, 1.0],
          ).createShader(
            Rect.fromCircle(
              center: rightLampPos,
              radius: 26.0 * headlightsIntensity,
            ),
          );
      canvas.drawCircle(rightLampPos, 26.0 * headlightsIntensity, haloPaint);

      // Bright Core LED Fill
      final corePaint = Paint()
        ..color = Color.lerp(
          const Color(0xFF384355),
          const Color(0xFFFFFFFF),
          headlightsIntensity,
        )!
        ..style = PaintingStyle.fill;
      canvas.drawPath(leftLampShape, corePaint);
      canvas.drawPath(rightLampShape, corePaint);

      // Center Xenon Projector Sparkles
      final sparklePaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawCircle(leftLampPos, 3.0 * headlightsIntensity, sparklePaint);
      canvas.drawCircle(rightLampPos, 3.0 * headlightsIntensity, sparklePaint);
    } else {
      // OFF: Stealth dark lenses
      final offPaint = Paint()
        ..color = const Color(0xFF1E2633)
        ..style = PaintingStyle.fill;
      canvas.drawPath(leftLampShape, offPaint);
      canvas.drawPath(rightLampShape, offPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CarFrontSilhouettePainter oldDelegate) {
    return oldDelegate.headlightsIntensity != headlightsIntensity ||
        oldDelegate.speedProgress != speedProgress;
  }
}
