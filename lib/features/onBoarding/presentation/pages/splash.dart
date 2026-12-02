import 'dart:math' as math;
import 'package:flutter/material.dart';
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
import '../widgets/splash_speedometer_painter.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const Alignment _carAlignment = Alignment(0, 0.25);

  late AnimationController _controller;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _gaugeProgress;
  late Animation<double> _textOpacity;
  late Animation<Offset> _textSlide;
  late Animation<double> _sloganOpacity;
  late Animation<double> _sloganScale;
  late Animation<Offset> _sloganSlide;
  late Animation<double> _headlightsProgress;
  late Animation<double> _bottomBarOpacity;
  late Animation<double> _bottomBarProgress;

  bool _navigated = false;
  bool _assetsPrecached = false;

  @override
  void initState() {
    super.initState();

    // Balanced 2.45s stutter-free sequence:
    // - 0 -> 120ms: Startup breathing room so car images decode cleanly (zero stutter)
    // - 120 -> 1120ms (1000ms): Constant-speed linear tachometer sweep (0 -> 240)
    // - 1120 -> 1540ms (420ms): Crisp, smooth headlight + logo ignition (easeInOutQuad)
    // - 1550 -> 2450ms (900ms): Minimal linear 1% -> 100% bar; triggers navigation at 97%
    //                           so the next screen appears right as it touches 100% (0ms wait)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2450),
    );

    // 1. Tachometer Emblem Entrance (0 -> 390ms)
    _logoScale = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.159, curve: Curves.easeOutBack),
      ),
    );
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.130, curve: Curves.easeIn),
      ),
    );

    // 2. Tachometer Sweep 0 -> 240 (120 -> 1120ms = 1000ms) at a true constant speed
    _gaugeProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.049, 0.457, curve: Curves.linear),
      ),
    );

    // 3. Bilingual Wordmark Standby Entrance (320 -> 780ms), then ignites with headlights
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.131, 0.318, curve: Curves.easeOut),
      ),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.20),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.131, 0.318, curve: Curves.easeOutCubic),
      ),
    );

    // 4. Tagline Standby Entrance (480 -> 920ms), illuminates alongside headlights
    _sloganOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.196, 0.376, curve: Curves.easeOut),
      ),
    );
    _sloganScale = Tween<double>(begin: 0.96, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.196, 0.376, curve: Curves.easeOutCubic),
      ),
    );
    _sloganSlide = Tween<Offset>(
      begin: const Offset(0, 0.24),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.196, 0.376, curve: Curves.easeOutCubic),
      ),
    );

    // 5. Crisp, Noticeable Headlights + Wordmark/Slogan Ignition (1120 -> 1540ms = 420ms)
    // Fires right as the gauge reaches 240 with easeInOutQuad: clearly noticeable yet smooth.
    _headlightsProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.457, 0.629, curve: Curves.easeInOutQuad),
      ),
    );

    // 6. Post-Ignition Minimal Loading Bar (1550 -> 2450ms = 900ms):
    // Linear pacing; pre-triggers navigation at 97% so the route build & transition
    // overlap the final 3% with zero lingering pause at 100%.
    _bottomBarOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.633, 0.690, curve: Curves.easeOut),
      ),
    );
    _bottomBarProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.633, 1.0, curve: Curves.linear),
      ),
    );

    _bottomBarProgress.addListener(() {
      if (!_navigated && _bottomBarProgress.value >= 0.97) {
        _navigate();
      }
    });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_navigated) {
        _navigate();
      }
    });

    _controller.forward();
    _validateSavedSessionInBackground();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_assetsPrecached) {
      _assetsPrecached = true;
      precacheImage(const AssetImage(AppAssets.splashCarLightsOff), context);
      precacheImage(const AssetImage(AppAssets.splashCarLightsOn), context);
    }
  }

  void _validateSavedSessionInBackground() {
    final preferences = AppPreferences();
    if (preferences.token == null || preferences.token!.isEmpty) return;
    try {
      final authCubit = context.read<AuthCubit>();
      authCubit.restoreSession().catchError((_) => true);
    } catch (_) {
      // AuthCubit may not be mounted in isolated widget tests.
    }
  }

  void _navigate() {
    if (!mounted || _navigated) return;
    _navigated = true;

    final prefs = AppPreferences();
    final shouldShowOnboarding =
        !prefs.isOnboardingCompleted && !prefs.isLoggedIn && !prefs.isGuest;
    final targetRoute = shouldShowOnboarding
        ? AppRoutes.onBoarding
        : AppRoutes.main;

    Navigator.pushReplacementNamed(context, targetRoute);
    if (targetRoute == AppRoutes.main && di.sl.isRegistered<FcmService>()) {
      di.sl<FcmService>().openPendingNotification();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Yellow accent dash beside the splash slogan that expands only when headlights ignite.
  Widget _buildSloganDash(double lights, {required bool fadeFromTransparent}) {
    final dashColor = AppColors.roadikYellow.withValues(alpha: 0.95 * lights);
    return Opacity(
      opacity: lights.clamp(0.0, 1.0),
      child: Container(
        width: 18.w * lights,
        height: 1.6,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: fadeFromTransparent
                ? [Colors.transparent, dashColor]
                : [dashColor, Colors.transparent],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0C10),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final lights = _headlightsProgress.value;
          final ignitionPulse = math.sin(lights * math.pi).clamp(0.0, 1.0);
          final isAr = Localizations.localeOf(context).languageCode == 'ar';

          return Stack(
            fit: StackFit.expand,
            children: [
              // 1. Pixel-Locked Base Car Image (Headlights OFF)
              Image.asset(
                AppAssets.splashCarLightsOff,
                fit: BoxFit.cover,
                alignment: _carAlignment,
                width: double.infinity,
                height: double.infinity,
              ),

              // 2. Pixel-Locked Illuminated Car Image (Headlights ON — ignites as gauge finishes)
              Opacity(
                opacity: lights.clamp(0.0, 1.0),
                child: Image.asset(
                  AppAssets.splashCarLightsOn,
                  fit: BoxFit.cover,
                  alignment: _carAlignment,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),

              // 3. Subtle Ignition Flash Pulse across Headlight Axis
              if (ignitionPulse > 0.01)
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0.0, 0.28),
                        radius: 0.72,
                        colors: [
                          AppColors.roadikYellow.withValues(
                            alpha: 0.13 * ignitionPulse,
                          ),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),

              // 4. Clean Top & Bottom Atmospheric Scrim (keeps gauge, text, and bar legible on any screen)
              const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.0, 0.34, 0.56, 0.84, 1.0],
                      colors: [
                        Color(0x990A0C10),
                        Color(0x4D0A0C10),
                        Color(0x000A0C10),
                        Color(0x330A0C10),
                        Color(0xCC0A0C10),
                      ],
                    ),
                  ),
                ),
              ),

              // 5. Responsive Upper Hero Zone: Tachometer + Bilingual Roadik Wordmark + Glowing Slogan
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final maxH = constraints.maxHeight;
                    final maxW = constraints.maxWidth;
                    // Occupies the upper smoky sky above the Lamborghini on all screen aspect ratios
                    final upperZoneHeight = (maxH * 0.47).clamp(210.0, 420.0);
                    final gaugeSize = math
                        .min(maxW * 0.44, upperZoneHeight * 0.50)
                        .clamp(124.0, 178.0);
                    final innerBadgeSize = gaugeSize * 0.585;
                    final emblemHeight = gaugeSize * 0.28;
                    final wordmarkHeight = (upperZoneHeight * 0.14).clamp(
                      34.0,
                      50.0,
                    );

                    return Align(
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        height: upperZoneHeight,
                        width: maxW,
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: (maxH * 0.03).clamp(10.0, 28.0),
                            left: 20.w,
                            right: 20.w,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Automotive Tachometer Emblem
                                Transform.scale(
                                  scale: _logoScale.value,
                                  child: Opacity(
                                    opacity: _logoOpacity.value,
                                    child: SizedBox(
                                      width: gaugeSize,
                                      height: gaugeSize,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          RepaintBoundary(
                                            child: CustomPaint(
                                              size: Size(gaugeSize, gaugeSize),
                                              painter: SpeedometerArcPainter(
                                                progress: _gaugeProgress.value,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            width: innerBadgeSize,
                                            height: innerBadgeSize,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: const Color(0xFF161920),
                                              border: Border.all(
                                                color: Color.lerp(
                                                  AppColors.primary.withValues(
                                                    alpha: 0.55,
                                                  ),
                                                  AppColors.roadikYellow
                                                      .withValues(alpha: 0.75),
                                                  lights,
                                                )!,
                                                width: 2.0,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Color.lerp(
                                                    AppColors.primary
                                                        .withValues(
                                                          alpha: 0.30,
                                                        ),
                                                    AppColors.roadikYellow
                                                        .withValues(
                                                          alpha: 0.32,
                                                        ),
                                                    lights,
                                                  )!,
                                                  blurRadius: 18,
                                                  spreadRadius: 1,
                                                ),
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.8),
                                                  blurRadius: 10,
                                                  offset: const Offset(0, 4),
                                                ),
                                              ],
                                            ),
                                            child: Center(
                                              child: Image.asset(
                                                AppAssets.roadikEmblemWhite,
                                                height: emblemHeight,
                                                fit: BoxFit.contain,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 14.h),

                                // Bilingual Wordmark + Tagline (standby dim until headlights ignite)
                                SlideTransition(
                                  position: _textSlide,
                                  child: Opacity(
                                    opacity:
                                        _textOpacity.value *
                                        (0.34 + 0.66 * lights),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        DecoratedBox(
                                          decoration: BoxDecoration(
                                            boxShadow: lights > 0.05
                                                ? [
                                                    BoxShadow(
                                                      color: AppColors
                                                          .roadikYellow
                                                          .withValues(
                                                            alpha:
                                                                0.24 * lights,
                                                          ),
                                                      blurRadius: 24,
                                                      spreadRadius: 2,
                                                    ),
                                                  ]
                                                : null,
                                          ),
                                          child: Image.asset(
                                            AppAssets.roadikBilingualTextWhite,
                                            height: wordmarkHeight,
                                            fit: BoxFit.contain,
                                            color: Color.lerp(
                                              const Color(0xFF64748B),
                                              Colors.white,
                                              lights,
                                            ),
                                            colorBlendMode: BlendMode.modulate,
                                          ),
                                        ),
                                        SizedBox(height: 10.h),
                                        Transform.scale(
                                          scale: _sloganScale.value,
                                          child: Opacity(
                                            opacity:
                                                _sloganOpacity.value *
                                                (0.42 + 0.58 * lights),
                                            child: SlideTransition(
                                              position: _sloganSlide,
                                              child: ConstrainedBox(
                                                constraints: BoxConstraints(
                                                  maxWidth:
                                                      (maxW - 36.w).clamp(
                                                        180.0,
                                                        600.0,
                                                      ),
                                                ),
                                                child: FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      _buildSloganDash(
                                                        lights,
                                                        fadeFromTransparent:
                                                            true,
                                                      ),
                                                      Padding(
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              horizontal: 8.w,
                                                            ),
                                                        child: Text(
                                                          AppStringsCatalog11
                                                              .splashSloganStartsHere
                                                              .tr(context),
                                                          maxLines: 1,
                                                          softWrap: false,
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: TextStyle(
                                                            fontSize:
                                                                (maxW < 360
                                                                        ? 11.2
                                                                        : 12.0)
                                                                    .sp,
                                                            color: Color.lerp(
                                                              const Color(
                                                                0xFF64748B,
                                                              ),
                                                              Colors.white,
                                                              lights,
                                                            ),
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            letterSpacing: isAr
                                                                ? 0.0
                                                                : 0.35,
                                                            shadows: [
                                                              Shadow(
                                                                color: AppColors
                                                                    .roadikYellow
                                                                    .withValues(
                                                                      alpha:
                                                                          0.65 *
                                                                          lights,
                                                                    ),
                                                                blurRadius: 14,
                                                              ),
                                                              const Shadow(
                                                                color: Colors
                                                                    .black87,
                                                                blurRadius: 6,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                      _buildSloganDash(
                                                        lights,
                                                        fadeFromTransparent:
                                                            false,
                                                      ),
                                                    ],
                                                  ),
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
                        ),
                      ),
                    );
                  },
                ),
              ),

              // 6. Post-Ignition Bottom Loading Bar (1% -> 100% after car lights up)
              SplashBottomBar(
                progress: _bottomBarProgress,
                bottomBarOpacity: _bottomBarOpacity,
              ),
            ],
          );
        },
      ),
    );
  }
}
