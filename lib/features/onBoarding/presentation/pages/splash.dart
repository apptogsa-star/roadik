import 'dart:async';
import 'dart:math' as math;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../config/routes/app_routes.dart';
import '../../../../config/shared_preference/shared_preference.dart';
import '../../../../core/app_config/app_bootstrap_service.dart';
import '../../../../core/audio/data/asset_sound_player.dart';
import '../../../../core/audio/domain/app_sound_player.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/fcm_service.dart';
import '../../../../core/utils/app_assets.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_strings.dart';
import '../../../../injection_container.dart' as di;
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../reels/services/reel_thumbnail_service.dart';
import '../widgets/splash_bottom_bar.dart';
import '../widgets/splash_speedometer_painter.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.soundPlayer});

  final AppSoundPlayer? soundPlayer;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const Alignment _carAlignment = Alignment(0, 0.25);

  late final AnimationController _controller;
  late final AnimationController _barController;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _gaugeProgress;
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _sloganOpacity;
  late final Animation<double> _sloganScale;
  late final Animation<Offset> _sloganSlide;
  late final Animation<double> _headlightsProgress;
  late final Animation<double> _bottomBarOpacity;
  late final Animation<double> _bottomBarProgress;
  late final Listenable _wordmarkListenable;
  late final Listenable _sloganListenable;
  late final SpeedometerArcPainter _speedometerPainter;

  bool _navigated = false;
  bool _assetsPrecached = false;
  late final AppSoundPlayer _soundPlayer;
  bool _soundDisposed = false;

  @override
  void initState() {
    super.initState();
    _soundPlayer = widget.soundPlayer ?? AssetSoundPlayer();
    // Sound starts independently of the graphics timeline at Splash creation.
    unawaited(_playSplashSound());

    // Two-stage locked-60fps sequence:
    // Stage 1 (_controller, 1520ms):
    //   - 0 -> 120ms: Startup settle so all 4 splash textures decode cleanly
    //   - 120 -> 1081ms (961ms): Constant-speed linear tachometer sweep (0 -> 240)
    //   - 1081 -> 1520ms (439ms): Smooth headlight + wordmark ignition (easeInOutQuad)
    // Stage 2 (_barController, 1000ms):
    //   - Starts cleanly on its own fresh Ticker AFTER Stage 1 finishes so any
    //     cold-start or GPU warmup hitch never eats into the bar's wall-clock
    //     budget or makes it jump 0% -> 100% in an instant.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1520),
    );
    _barController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // 1. Tachometer Emblem Entrance (0 -> 360ms)
    _logoScale = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.237, curve: Curves.easeOutBack),
      ),
    );
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.197, curve: Curves.easeIn),
      ),
    );

    // 2. Tachometer Sweep 0 -> 240 (120 -> 1081ms = 961ms) at a true constant speed
    _gaugeProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.079, 0.711, curve: Curves.linear),
      ),
    );
    _speedometerPainter = SpeedometerArcPainter(progress: _gaugeProgress);

    // 3. Bilingual Wordmark Standby Entrance (290 -> 730ms), then ignites with headlights
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.191, 0.480, curve: Curves.easeOut),
      ),
    );
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.20), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.191, 0.480, curve: Curves.easeOutCubic),
          ),
        );

    // 4. Tagline Standby Entrance (430 -> 870ms), illuminates alongside headlights
    _sloganOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.283, 0.572, curve: Curves.easeOut),
      ),
    );
    _sloganScale = Tween<double>(begin: 0.96, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.283, 0.572, curve: Curves.easeOutCubic),
      ),
    );
    _sloganSlide = Tween<Offset>(begin: const Offset(0, 0.24), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.283, 0.572, curve: Curves.easeOutCubic),
          ),
        );

    // 5. Smooth, Noticeable Headlights + Wordmark/Slogan Ignition (1081 -> 1520ms = 439ms)
    // Fires right as the gauge reaches 240 with easeInOutQuad: clearly noticeable yet silky.
    _headlightsProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.711, 1.0, curve: Curves.easeInOutQuad),
      ),
    );

    // 6. Dedicated Post-Ignition Minimal Loading Bar (1000ms on its own fresh Ticker):
    // Smooth 160ms fade-in + uniform linear 1% -> 100% progress.
    _bottomBarOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _barController,
        curve: const Interval(0.0, 0.16, curve: Curves.easeOut),
      ),
    );
    _bottomBarProgress = _barController;

    _wordmarkListenable = Listenable.merge([_textOpacity, _headlightsProgress]);
    _sloganListenable = Listenable.merge([_sloganOpacity, _headlightsProgress]);

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed &&
          mounted &&
          !_barController.isAnimating &&
          !_barController.isCompleted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted &&
              !_barController.isAnimating &&
              !_barController.isCompleted) {
            _barController.forward();
          }
        });
      }
    });

    _barController.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_navigated) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _navigate();
        });
      }
    });

    // Start the timeline after Frame 1 lays out and paints so cold-start
    // shader/font work never steals frames from the tachometer sweep.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_controller.isAnimating && !_controller.isCompleted) {
        _controller.forward();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_assetsPrecached) {
      _assetsPrecached = true;
      precacheImage(const AssetImage(AppAssets.splashCarLightsOff), context);
      precacheImage(const AssetImage(AppAssets.splashCarLightsOn), context);
      precacheImage(const AssetImage(AppAssets.roadikEmblemWhite), context);
      precacheImage(
        const AssetImage(AppAssets.roadikBilingualTextWhite),
        context,
      );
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
    _stopSplashSound();

    // Kick off deferred background tasks right as Splash hands over to the app
    // so zero network, JSON parsing, disk indexing, or FCM channel work ran
    // during the splash animation.
    AppBootstrapService.instance.triggerRemoteRefresh();
    unawaited(ReelThumbnailService.instance.warmUp());
    _validateSavedSessionInBackground();

    final prefs = AppPreferences();
    final shouldShowOnboarding =
        !prefs.isOnboardingCompleted && !prefs.isLoggedIn && !prefs.isGuest;
    final targetRoute = shouldShowOnboarding
        ? AppRoutes.onBoarding
        : AppRoutes.main;

    Navigator.pushReplacementNamed(context, targetRoute);
    if (Firebase.apps.isNotEmpty && di.sl.isRegistered<FcmService>()) {
      final fcm = di.sl<FcmService>();
      unawaited(
        fcm.initialize().then((_) {
          if (targetRoute == AppRoutes.main) {
            fcm.openPendingNotification();
          }
        }),
      );
    }
  }

  @override
  void dispose() {
    _stopSplashSound();
    _barController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _playSplashSound() async {
    try {
      await _soundPlayer.playToCompletion(AppSound.splash);
    } catch (_) {
      // Playback failure or cancellation never changes the animation timeline.
    }
  }

  void _stopSplashSound() {
    if (_soundDisposed) return;
    _soundDisposed = true;
    unawaited(_soundPlayer.dispose());
  }

  /// Yellow accent dash beside the splash slogan that expands smoothly as headlights ignite.
  /// Alpha is baked directly into the gradient color so zero Opacity saveLayers are created.
  Widget _buildSloganDash(
    double lights,
    double alpha, {
    required bool fadeFromTransparent,
  }) {
    final effectiveAlpha = (0.95 * lights * alpha).clamp(0.0, 1.0);
    if (effectiveAlpha <= 0.005) {
      return const SizedBox.shrink();
    }
    final dashColor = AppColors.roadikYellow.withValues(alpha: effectiveAlpha);
    return Container(
      width: 18.w * lights,
      height: 1.6,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: fadeFromTransparent
              ? [Colors.transparent, dashColor]
              : [dashColor, Colors.transparent],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final sloganText = AppStringsCatalog11.splashSloganStartsHere.tr(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0C10),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Pixel-Locked Base Car Image (Headlights OFF) — static, never rebuilt.
          const Image(
            image: AssetImage(AppAssets.splashCarLightsOff),
            fit: BoxFit.cover,
            alignment: _carAlignment,
            width: double.infinity,
            height: double.infinity,
            gaplessPlayback: true,
          ),

          // 2. Pixel-Locked Illuminated Car Image (Headlights ON) — paints alpha directly
          //    via RenderImage.opacity with zero GPU saveLayer and zero widget rebuilds.
          Image(
            image: const AssetImage(AppAssets.splashCarLightsOn),
            opacity: _headlightsProgress,
            fit: BoxFit.cover,
            alignment: _carAlignment,
            width: double.infinity,
            height: double.infinity,
            gaplessPlayback: true,
          ),

          // 3. Subtle Ignition Flash Pulse across Headlight Axis — rebuilds only during
          //    the 439ms headlight ignition window and paints directly (zero saveLayer).
          AnimatedBuilder(
            animation: _headlightsProgress,
            builder: (context, _) {
              final lights = _headlightsProgress.value;
              final ignitionPulse = math.sin(lights * math.pi).clamp(0.0, 1.0);
              if (ignitionPulse <= 0.005) return const SizedBox.shrink();
              return IgnorePointer(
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
              );
            },
          ),

          // 4. Static Top & Bottom Atmospheric Scrim — never rebuilt.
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

          // 5. Responsive Upper Hero Zone — LayoutBuilder runs once, never per animation frame.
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
                final emblemChild = Center(
                  child: Image.asset(
                    AppAssets.roadikEmblemWhite,
                    height: emblemHeight,
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                  ),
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
                            ScaleTransition(
                              scale: _logoScale,
                              child: FadeTransition(
                                opacity: _logoOpacity,
                                child: SizedBox(
                                  width: gaugeSize,
                                  height: gaugeSize,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      RepaintBoundary(
                                        child: CustomPaint(
                                          size: Size(gaugeSize, gaugeSize),
                                          painter: _speedometerPainter,
                                        ),
                                      ),
                                      AnimatedBuilder(
                                        animation: _headlightsProgress,
                                        child: emblemChild,
                                        builder: (context, child) {
                                          final lights =
                                              _headlightsProgress.value;
                                          return Container(
                                            width: innerBadgeSize,
                                            height: innerBadgeSize,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: const Color(0xFF161920),
                                              border: Border.all(
                                                color: Color.lerp(
                                                  AppColors.primary.withValues(
                                                    alpha: 0.60,
                                                  ),
                                                  AppColors.roadikYellow
                                                      .withValues(alpha: 0.85),
                                                  lights,
                                                )!,
                                                width: 2.0,
                                              ),
                                              boxShadow: const [
                                                BoxShadow(
                                                  color: Color(0xCC000000),
                                                  blurRadius: 10,
                                                  offset: Offset(0, 4),
                                                ),
                                              ],
                                            ),
                                            child: child,
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 14.h),

                            // Bilingual Wordmark (standby dim until headlights ignite — zero saveLayer)
                            SlideTransition(
                              position: _textSlide,
                              child: AnimatedBuilder(
                                animation: _wordmarkListenable,
                                builder: (context, _) {
                                  final lights = _headlightsProgress.value;
                                  final wordmarkAlpha =
                                      (_textOpacity.value *
                                              (0.34 + 0.66 * lights))
                                          .clamp(0.0, 1.0);
                                  return Image.asset(
                                    AppAssets.roadikBilingualTextWhite,
                                    height: wordmarkHeight,
                                    fit: BoxFit.contain,
                                    gaplessPlayback: true,
                                    opacity: AlwaysStoppedAnimation<double>(
                                      wordmarkAlpha,
                                    ),
                                    color: Color.lerp(
                                      const Color(0xFF64748B),
                                      Colors.white,
                                      lights,
                                    ),
                                    colorBlendMode: BlendMode.modulate,
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: 10.h),

                            // Tagline (standby dim until headlights ignite — zero Opacity saveLayer)
                            ScaleTransition(
                              scale: _sloganScale,
                              child: SlideTransition(
                                position: _sloganSlide,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: (maxW - 36.w).clamp(180.0, 600.0),
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: AnimatedBuilder(
                                      animation: _sloganListenable,
                                      builder: (context, _) {
                                        final lights =
                                            _headlightsProgress.value;
                                        final sloganAlpha =
                                            (_sloganOpacity.value *
                                                    (0.42 + 0.58 * lights))
                                                .clamp(0.0, 1.0);
                                        final textColor = Color.lerp(
                                          const Color(0xFF64748B),
                                          Colors.white,
                                          lights,
                                        )!.withValues(alpha: sloganAlpha);

                                        return Row(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            _buildSloganDash(
                                              lights,
                                              sloganAlpha,
                                              fadeFromTransparent: true,
                                            ),
                                            Padding(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 8.w,
                                              ),
                                              child: Text(
                                                sloganText,
                                                maxLines: 1,
                                                softWrap: false,
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize:
                                                      (maxW < 360 ? 11.2 : 12.0)
                                                          .sp,
                                                  color: textColor,
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: isAr
                                                      ? 0.0
                                                      : 0.35,
                                                  shadows: [
                                                    Shadow(
                                                      color: Colors.black
                                                          .withValues(
                                                            alpha:
                                                                0.75 *
                                                                sloganAlpha,
                                                          ),
                                                      offset: const Offset(
                                                        0,
                                                        1,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            _buildSloganDash(
                                              lights,
                                              sloganAlpha,
                                              fadeFromTransparent: false,
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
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
      ),
    );
  }
}
