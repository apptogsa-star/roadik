import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../config/routes/app_routes.dart';
import '../../../../config/shared_preference/shared_preference.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/fcm_service.dart';
import '../../../../core/utils/app_assets.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_strings.dart';
import '../../../../injection_container.dart' as di;
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../widgets/splash_bottom_bar.dart';
import '../widgets/splash_headlights.dart';
import '../widgets/splash_speedometer_painter.dart';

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

    _sloganSlide = Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero)
        .animate(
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
                final isAr =
                    Localizations.localeOf(context).languageCode == 'ar';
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
                                painter: SpeedometerArcPainter(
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
                                                alpha:
                                                    0.7 *
                                                    _headlightsProgress.value,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 8.w,
                                        ),
                                        child: Text(
                                          AppStringsCatalog02
                                              .roadikCompanionTagline
                                              .tr(context),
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
                                                color: AppColors.roadikYellow
                                                    .withValues(
                                                      alpha:
                                                          0.4 *
                                                          _headlightsProgress
                                                              .value,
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
                                                alpha:
                                                    0.7 *
                                                    _headlightsProgress.value,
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
                            CarHeadlightsWidget(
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

          SplashBottomBar(
            controller: _controller,
            bottomBarOpacity: _bottomBarOpacity,
          ),
        ],
      ),
    );
  }
}
