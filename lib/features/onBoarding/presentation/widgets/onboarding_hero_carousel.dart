import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/utils/app_assets.dart';

class _HeroSlideSpec {
  const _HeroSlideSpec(this.assetPath, this.alignment);

  final String assetPath;
  final Alignment alignment;
}

/// Auto-crossfading showcase of Roadik automotive photography with clean bottom fade.
class OnboardingHeroCarousel extends StatefulWidget {
  const OnboardingHeroCarousel({
    super.key,
    required this.bottomSurfaceColor,
    this.slideDuration = const Duration(milliseconds: 2800),
  });

  final Color bottomSurfaceColor;
  final Duration slideDuration;

  static const List<String> heroAssets = [
    AppAssets.onboardingHeroReelsMap,
    AppAssets.onboardingHeroShowroom,
    AppAssets.onboardingHeroWorkshop,
    AppAssets.onboardingHeroPpf,
    AppAssets.onboardingHeroTowing,
    AppAssets.onboardingHeroParts,
  ];

  @override
  State<OnboardingHeroCarousel> createState() => _OnboardingHeroCarouselState();
}

class _OnboardingHeroCarouselState extends State<OnboardingHeroCarousel> {
  static const List<_HeroSlideSpec> _slides = [
    _HeroSlideSpec(AppAssets.onboardingHeroReelsMap, Alignment(0.0, -0.05)),
    _HeroSlideSpec(AppAssets.onboardingHeroShowroom, Alignment(0.0, 0.12)),
    _HeroSlideSpec(AppAssets.onboardingHeroWorkshop, Alignment(0.0, 0.06)),
    _HeroSlideSpec(AppAssets.onboardingHeroPpf, Alignment(0.0, 0.0)),
    _HeroSlideSpec(AppAssets.onboardingHeroTowing, Alignment(0.0, 0.14)),
    _HeroSlideSpec(AppAssets.onboardingHeroParts, Alignment(0.0, 0.10)),
  ];

  int _currentIndex = 0;
  Timer? _timer;
  bool _precached = false;

  @override
  void initState() {
    super.initState();
    _startAutoAdvance();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      for (final slide in _slides) {
        precacheImage(AssetImage(slide.assetPath), context);
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startAutoAdvance() {
    _timer?.cancel();
    _timer = Timer.periodic(widget.slideDuration, (_) {
      if (!mounted) return;
      setState(() {
        _currentIndex = (_currentIndex + 1) % _slides.length;
      });
    });
  }

  void _stepSlide(int delta) {
    setState(() {
      _currentIndex = (_currentIndex + delta) % _slides.length;
    });
    _startAutoAdvance();
  }

  @override
  Widget build(BuildContext context) {
    final fadeColor = widget.bottomSurfaceColor;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity.abs() < 150) return;
        _stepSlide(velocity < 0 ? 1 : -1);
      },
      child: ClipRect(
        child: ColoredBox(
          color: fadeColor,
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.hardEdge,
            children: [
              for (int i = 0; i < _slides.length; i++)
                AnimatedOpacity(
                  opacity: i == _currentIndex ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 850),
                  curve: Curves.easeInOut,
                  child: AnimatedScale(
                    scale: i == _currentIndex ? 1.0 : 1.04,
                    duration: widget.slideDuration,
                    curve: Curves.easeOut,
                    child: Image.asset(
                      _slides[i].assetPath,
                      fit: BoxFit.cover,
                      alignment: _slides[i].alignment,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                ),

              // Smooth bottom feather painted edge-to-edge so photos melt cleanly into the dark canvas.
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.66, 0.84, 1.0],
                        colors: [
                          fadeColor.withValues(alpha: 0.0),
                          fadeColor.withValues(alpha: 0.58),
                          fadeColor,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
