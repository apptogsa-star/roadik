import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../config/routes/app_routes.dart';
import '../../config/shared_preference/shared_preference.dart';
import '../../core/utils/app_assets.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_strings.dart';
import '../../core/localization/app_localizations.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../core/network/fcm_service.dart';
import '../../injection_container.dart' as di;

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _gaugeProgress;
  late Animation<double> _textOpacity;
  late Animation<Offset> _textSlide;
  late Animation<double> _bottomBarOpacity;
  late Animation<double> _headlightsProgress;
  late Animation<double> _sloganOpacity;
  late Animation<double> _sloganScale;
  late Animation<Offset> _sloganSlide;

  bool _ignitionHapticDone = false;
  bool _turboHapticDone = false;
  bool _headlightsHapticDone = false;
  bool _sessionCheckComplete = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    );

    // 1. Logo Scale & Fade (0.0 -> 0.45)
    _logoScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOutBack),
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.30, curve: Curves.easeOut),
      ),
    );

    // 2. Tachometer Gauge Sweep (0.25 -> 0.80)
    _gaugeProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.25, 0.80, curve: Curves.easeInOutCubic),
      ),
    );

    // 3. Brand Text Reveal (0.38 -> 0.70)
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.38, 0.70, curve: Curves.easeOut),
      ),
    );

    _textSlide = Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.38, 0.70, curve: Curves.easeOutCubic),
          ),
        );

    // 4. Car Headlights Ignition Beam (0.65 -> 0.90)
    _headlightsProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.65, 0.90, curve: Curves.easeOutCubic),
      ),
    );

    // 4b. Slogan Reveal: emerges from behind when headlights ignite (0.65 -> 0.92)
    _sloganOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.65, 0.88, curve: Curves.easeOut),
      ),
    );

    _sloganScale = Tween<double>(begin: 0.65, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.65, 0.92, curve: Curves.easeOutBack),
      ),
    );

    _sloganSlide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.65, 0.90, curve: Curves.easeOutCubic),
      ),
    );

    // 5. Bottom Loading Bar & Counter (0.45 -> 0.85)
    _bottomBarOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.45, 0.85, curve: Curves.easeIn),
      ),
    );

    _controller.addListener(() {
      final val = _controller.value;
      if (!_ignitionHapticDone && val >= 0.20) {
        _ignitionHapticDone = true;
        HapticFeedback.mediumImpact();
      }
      if (!_headlightsHapticDone && val >= 0.70) {
        _headlightsHapticDone = true;
        HapticFeedback.heavyImpact(); // Headlights ignite & engine revs!
      }
      if (!_turboHapticDone && val >= 0.88) {
        _turboHapticDone = true;
        HapticFeedback.lightImpact();
      }
    });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navigate();
      }
    });

    _controller.forward();
    _validateSavedSession();
  }

  Future<void> _validateSavedSession() async {
    final preferences = AppPreferences();
    if (preferences.token != null && preferences.token!.isNotEmpty) {
      try {
        await context.read<AuthCubit>().restoreSession();
      } catch (_) {
        // Continue with the cached session if the validation request cannot finish.
      }
    }

    if (!mounted) return;
    _sessionCheckComplete = true;
    if (_controller.status == AnimationStatus.completed) {
      _navigate();
    }
  }

  void _navigate() {
    if (!mounted || !_sessionCheckComplete) return;

    final prefs = AppPreferences();
    String targetRoute = AppRoutes.onBoarding;

    if (prefs.isLoggedIn || prefs.isGuest) {
      targetRoute = AppRoutes.main;
    } else if (prefs.isOnboardingCompleted) {
      targetRoute = AppRoutes.login;
    }

    Navigator.pushReplacementNamed(context, targetRoute);
    if (targetRoute == AppRoutes.main) {
      if (di.sl.isRegistered<FcmService>()) {
        di.sl<FcmService>().openPendingNotification();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E1116),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Main Animated Centerpiece
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final isAr = Localizations.localeOf(context).languageCode == 'ar';
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Automotive Tachometer Emblem
                    Transform.scale(
                      scale: _logoScale.value,
                      child: Opacity(
                        opacity: _logoOpacity.value,
                        child: SizedBox(
                          width: 176.r,
                          height: 176.r,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Speedometer Gauge Arc Painter
                              CustomPaint(
                                size: Size(176.r, 176.r),
                                painter: _SpeedometerArcPainter(
                                  progress: _gaugeProgress.value,
                                ),
                              ),

                              // Inner Emblem Badge
                              Container(
                                width: 104.r,
                                height: 104.r,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF161920),
                                  border: Border.all(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.5,
                                    ),
                                    width: 2.0.w,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withValues(
                                        alpha: 0.30,
                                      ),
                                      blurRadius: 20,
                                      spreadRadius: 1,
                                    ),
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.8,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Image.asset(
                                    AppAssets.roadikEmblemWhite,
                                    height: 50.r,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 32.h),

                    // Brand Typography (Official Roadik Identity)
                    SlideTransition(
                      position: _textSlide,
                      child: FadeTransition(
                        opacity: _textOpacity,
                        child: Column(
                          children: [
                            // Official Brand Typography: Arabic "روديك" + English "Roadik"
                            Image.asset(
                              AppAssets.roadikBilingualTextWhite,
                              height: 48.h,
                              fit: BoxFit.contain,
                            ),
                            SizedBox(height: 16.h),

                            // Official Slogan: Emerges from behind when headlights ignite
                            Transform.scale(
                              scale: _sloganScale.value,
                              child: Opacity(
                                opacity: _sloganOpacity.value,
                                child: SlideTransition(
                                  position: _sloganSlide,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 16.w,
                                        height: 1.2.h,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.transparent,
                                              AppColors.roadikYellow.withValues(
                                                alpha: 0.7 * _headlightsProgress.value,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                                        child: Text(
                                          AppStrings.roadikCompanionTagline.tr(context),
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 13.sp,
                                            color: Color.lerp(
                                              const Color(0xFF94A3B8),
                                              const Color(0xFFF8FAFC),
                                              _headlightsProgress.value,
                                            ),
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: isAr ? 0.0 : 0.5,
                                            shadows: [
                                              Shadow(
                                                color: AppColors.roadikYellow.withValues(
                                                  alpha: 0.4 * _headlightsProgress.value,
                                                ),
                                                blurRadius: 10,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Container(
                                        width: 16.w,
                                        height: 1.2.h,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              AppColors.roadikYellow.withValues(
                                                alpha: 0.7 * _headlightsProgress.value,
                                              ),
                                              Colors.transparent,
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(height: 20.h),

                            // Sports Car Silhouette with Dual Illuminating Headlights
                            _CarHeadlightsWidget(
                              headlightsIntensity: _headlightsProgress.value,
                              speedProgress: _gaugeProgress.value,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          // Bottom Rev Loading Bar & Tagline
          Positioned(
            left: 36.w,
            right: 36.w,
            bottom: 42.h,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final percent = (_controller.value * 100).toInt().clamp(0, 100);
                final isAr = Localizations.localeOf(context).languageCode == 'ar';
                final isReady = _controller.value >= 0.88;

                return Opacity(
                  opacity: _bottomBarOpacity.value,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Ignition Status & Live Speed Percentage
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.bolt_rounded,
                                  size: 14.r,
                                  color: isReady
                                      ? AppColors.roadikYellow
                                      : Colors.white38,
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  isReady
                                      ? (isAr ? 'جاهز للانطلاق' : 'SYSTEM READY')
                                      : (isAr ? 'جاري تهيئة النظام...' : 'STARTING ENGINE...'),
                                  style: TextStyle(
                                    fontSize: 10.5.sp,
                                    color: isReady
                                        ? AppColors.roadikYellow
                                        : Colors.white54,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '$percent%',
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                color: isReady ? AppColors.roadikYellow : Colors.white70,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 4.h),

                      // High-Tech Turbo Progress Bar
                      Container(
                        height: 4.0.h,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E232E),
                          borderRadius: BorderRadius.circular(3.r),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: _controller.value.clamp(0.0, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  AppColors.roadikRed,
                                  AppColors.roadikYellow,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(3.r),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter that creates a sports car speedometer gauge arc
class _SpeedometerArcPainter extends CustomPainter {
  final double progress;

  _SpeedometerArcPainter({required this.progress});

  static const List<String> _speedLabels = [
    '0',
    '40',
    '80',
    '120',
    '160',
    '200',
    '240',
  ];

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

      // Glowing Needle Head Indicator
      final headAngle = startAngle + activeSweep;
      final headX = center.dx + radius * math.cos(headAngle);
      final headY = center.dy + radius * math.sin(headAngle);

      final glowPaint = Paint()
        ..color = AppColors.secondary.withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

      final dotPaint = Paint()
        ..color = AppColors.secondary
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(headX, headY), 4.5.r, glowPaint);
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
            : Colors.white.withValues(alpha: isMajor ? 0.35 : (isMedium ? 0.20 : 0.10))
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
    for (int j = 0; j < _speedLabels.length; j++) {
      final t = j / (_speedLabels.length - 1);
      final angle = startAngle + (totalSweep * t);
      final numX = center.dx + numRadius * math.cos(angle);
      final numY = center.dy + numRadius * math.sin(angle);
      final isReached = progress >= t;

      final tp = TextPainter(
        text: TextSpan(
          text: _speedLabels[j],
          style: TextStyle(
            fontSize: 7.2.sp,
            fontFamily: 'monospace',
            fontWeight: FontWeight.w600,
            color: isReached
                ? AppColors.roadikYellow
                : Colors.white.withValues(alpha: 0.35),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      tp.paint(
        canvas,
        Offset(numX - tp.width / 2, numY - tp.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SpeedometerArcPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// Dynamic sports car front widget that casts twin headlight beams
class _CarHeadlightsWidget extends StatelessWidget {
  final double headlightsIntensity;
  final double speedProgress;

  const _CarHeadlightsWidget({
    required this.headlightsIntensity,
    required this.speedProgress,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 162.w,
      height: 72.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _CarFrontSilhouettePainter(
                headlightsIntensity: headlightsIntensity,
                speedProgress: speedProgress,
              ),
            ),
          ),
          // Official Roadik Emblem on Car Front (exact icon from tachometer gauge)
          Positioned(
            top: 40.h,
            child: Image.asset(
              AppAssets.roadikEmblemWhite,
              height: 11.h,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter for the futuristic luxury sports car and dynamic high-beam headlights
class _CarFrontSilhouettePainter extends CustomPainter {
  final double headlightsIntensity; // 0.0 to 1.0
  final double speedProgress; // 0.0 to 1.0

  _CarFrontSilhouettePainter({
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
        colors: [
          Color(0xFF2C3545),
          Color(0xFF181E29),
          Color(0xFF0F131A),
        ],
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
    canvas.drawLine(Offset(w * 0.40, h * 0.46), Offset(w * 0.43, h * 0.61), hoodLinePaint);
    canvas.drawLine(Offset(w * 0.60, h * 0.46), Offset(w * 0.57, h * 0.61), hoodLinePaint);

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
      haloPaint.shader = RadialGradient(
        colors: [
          const Color(0xFFFFFDE7).withValues(alpha: 0.95 * headlightsIntensity),
          AppColors.roadikYellow.withValues(alpha: 0.65 * headlightsIntensity),
          Colors.transparent,
        ],
        stops: const [0.0, 0.40, 1.0],
      ).createShader(Rect.fromCircle(center: leftLampPos, radius: 26.0 * headlightsIntensity));
      canvas.drawCircle(leftLampPos, 26.0 * headlightsIntensity, haloPaint);

      // Right Halo
      haloPaint.shader = RadialGradient(
        colors: [
          const Color(0xFFFFFDE7).withValues(alpha: 0.95 * headlightsIntensity),
          AppColors.roadikYellow.withValues(alpha: 0.65 * headlightsIntensity),
          Colors.transparent,
        ],
        stops: const [0.0, 0.40, 1.0],
      ).createShader(Rect.fromCircle(center: rightLampPos, radius: 26.0 * headlightsIntensity));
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
  bool shouldRepaint(covariant _CarFrontSilhouettePainter oldDelegate) {
    return oldDelegate.headlightsIntensity != headlightsIntensity ||
        oldDelegate.speedProgress != speedProgress;
  }
}
