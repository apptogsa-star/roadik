import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../config/routes/app_routes.dart';
import '../../config/shared_preference/shared_preference.dart';
import '../../core/utils/app_colors.dart';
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

  bool _ignitionHapticDone = false;
  bool _turboHapticDone = false;
  bool _sessionCheckComplete = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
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

    // 3. Brand Text Reveal (0.40 -> 0.75)
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.40, 0.70, curve: Curves.easeOut),
      ),
    );

    _textSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.40, 0.75, curve: Curves.easeOutCubic),
          ),
        );

    // 4. Bottom Loading Bar (0.50 -> 0.90)
    _bottomBarOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.50, 0.85, curve: Curves.easeIn),
      ),
    );

    _controller.addListener(() {
      final val = _controller.value;
      if (!_ignitionHapticDone && val >= 0.20) {
        _ignitionHapticDone = true;
        HapticFeedback.mediumImpact();
      }
      if (!_turboHapticDone && val >= 0.75) {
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
    if (preferences.isLoggedIn &&
        preferences.token != null &&
        preferences.token!.isNotEmpty) {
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
      di.sl<FcmService>().openPendingNotification();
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
          // Ambient Radial Light in top-right (Roadik Red)
          Positioned(
            top: -100.h,
            right: -80.w,
            child: Container(
              width: 320.r,
              height: 320.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.28),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Ambient Radial Light in bottom-left (Gold Accent)
          Positioned(
            bottom: -80.h,
            left: -60.w,
            child: Container(
              width: 280.r,
              height: 280.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.secondary.withValues(alpha: 0.16),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Main Animated Centerpiece
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Automotive Tachometer Emblem
                    Transform.scale(
                      scale: _logoScale.value,
                      child: Opacity(
                        opacity: _logoOpacity.value,
                        child: SizedBox(
                          width: 170.r,
                          height: 170.r,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Speedometer Gauge Arc Painter
                              CustomPaint(
                                size: Size(170.r, 170.r),
                                painter: _SpeedometerArcPainter(
                                  progress: _gaugeProgress.value,
                                ),
                              ),

                              // Inner Emblem Badge
                              Container(
                                width: 110.r,
                                height: 110.r,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF161920),
                                  border: Border.all(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.6,
                                    ),
                                    width: 2.2.w,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withValues(
                                        alpha: 0.35,
                                      ),
                                      blurRadius: 22,
                                      spreadRadius: 2,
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
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.directions_car_filled_rounded,
                                        size: 44.r,
                                        color: Colors.white,
                                      ),
                                      SizedBox(height: 2.h),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 6.w,
                                          vertical: 1.5.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.secondary,
                                          borderRadius: BorderRadius.circular(
                                            4.r,
                                          ),
                                        ),
                                        child: Text(
                                          'AUTO',
                                          style: TextStyle(
                                            color: const Color(0xFF0E1116),
                                            fontSize: 8.sp,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 1.5,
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
                      ),
                    ),

                    SizedBox(height: 36.h),

                    // Brand Typography
                    SlideTransition(
                      position: _textSlide,
                      child: FadeTransition(
                        opacity: _textOpacity,
                        child: Column(
                          children: [
                            // "ROADIK"
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'ROAD',
                                  style: TextStyle(
                                    fontSize: 32.sp,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 4.0,
                                    color: Colors.white,
                                    height: 1.1,
                                  ),
                                ),
                                Text(
                                  'IK',
                                  style: TextStyle(
                                    fontSize: 32.sp,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 4.0,
                                    color: AppColors.primary,
                                    height: 1.1,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 6.h),

                            // Arabic Title
                            Text(
                              'ر و د يـ ك',
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 3.0,
                                color: AppColors.secondary,
                              ),
                            ),
                            SizedBox(height: 10.h),

                            // Slogan
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 6.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.08),
                                ),
                              ),
                              child: Text(
                                'رفيقك لخدمات ومساعدات الطريق ... أينما كنت',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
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
            left: 40.w,
            right: 40.w,
            bottom: 48.h,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return Opacity(
                  opacity: _bottomBarOpacity.value,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // High-Tech Turbo Progress Bar
                      Container(
                        height: 4.h,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E232E),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: _controller.value.clamp(0.0, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.primary,
                                  AppColors.secondary,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(4.r),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.6,
                                  ),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 14.h),

                      // Version & Platform Badge
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'GOROADIK.COM',
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: Colors.white38,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Row(
                            children: [
                              Container(
                                width: 6.r,
                                height: 6.r,
                                decoration: BoxDecoration(
                                  color: AppColors.secondary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 6.w),
                              Text(
                                'ROADIK v1.0',
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color: Colors.white54,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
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

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8.w;

    // 135 deg to 405 deg = 270 deg (standard automotive tachometer sweep)
    const startAngle = 135 * (math.pi / 180);
    const totalSweep = 270 * (math.pi / 180);

    // Track Background Arc
    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5.w
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      totalSweep,
      false,
      trackPaint,
    );

    // Active Colored Rev Arc with Gradient
    if (progress > 0) {
      final activeSweep = totalSweep * progress;
      final rect = Rect.fromCircle(center: center, radius: radius);

      final activePaint = Paint()
        ..shader = SweepGradient(
          startAngle: startAngle,
          endAngle: startAngle + totalSweep,
          colors: [AppColors.primary, AppColors.secondary],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5.w
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, startAngle, activeSweep, false, activePaint);

      // Glowing Needle Head Dot
      final headAngle = startAngle + activeSweep;
      final headX = center.dx + radius * math.cos(headAngle);
      final headY = center.dy + radius * math.sin(headAngle);

      final dotPaint = Paint()
        ..color = AppColors.secondary
        ..style = PaintingStyle.fill;

      final glowPaint = Paint()
        ..color = AppColors.secondary.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

      canvas.drawCircle(Offset(headX, headY), 5.r, glowPaint);
      canvas.drawCircle(Offset(headX, headY), 3.r, dotPaint);
    }

    // Tick Marks around perimeter
    final tickPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..strokeWidth = 1.2.w
      ..strokeCap = StrokeCap.round;

    const tickCount = 18;
    for (int i = 0; i <= tickCount; i++) {
      final angle = startAngle + (totalSweep * (i / tickCount));
      final innerR = radius - (i % 3 == 0 ? 9.w : 5.w);
      final outerR = radius - 3.w;

      final x1 = center.dx + innerR * math.cos(angle);
      final y1 = center.dy + innerR * math.sin(angle);
      final x2 = center.dx + outerR * math.cos(angle);
      final y2 = center.dy + outerR * math.sin(angle);

      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SpeedometerArcPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
