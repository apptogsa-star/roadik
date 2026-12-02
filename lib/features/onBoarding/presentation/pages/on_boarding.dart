import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../config/routes/app_routes.dart';
import '../../../../config/shared_preference/shared_preference.dart';
import '../../../../core/localization/localization_cubit.dart';
import '../../../../core/utils/app_assets.dart';
import '../../../../core/utils/app_colors.dart';
import '../widgets/onboarding_hero_carousel.dart';

class _OnboardingMetrics {
  _OnboardingMetrics({
    required double height,
    required double width,
    required double bottomSafe,
  }) : isTinyHeight = height < 590,
       isCompactHeight = height < 700,
       isNarrow = width < 350,
       horizontalPadding = width < 350 ? 16.0 : 24.0,
       bottomPadding = bottomSafe + (height < 590 ? 12.0 : (height < 700 ? 16.0 : 24.0)),
       maxBottomSheetHeight = height * 0.68,
       heroOverlap = height < 590 ? 14.0 : (height < 700 ? 18.0 : 24.0),
       logoHeight = height < 590 ? 28.0 : (height < 700 ? 33.0 : 42.0),
       titleSize = height < 590 ? 16.5 : (height < 700 ? 18.0 : 19.5),
       descSize = height < 590 ? 11.4 : (height < 700 ? 12.0 : 13.0),
       buttonHeight = height < 590 ? 42.0 : (height < 700 ? 45.0 : 50.0),
       buttonTextSize = height < 590 ? 12.5 : (height < 700 ? 13.5 : 14.5),
       buttonGap = height < 590 ? 8.0 : (height < 700 ? 10.0 : 12.0);

  final bool isTinyHeight;
  final bool isCompactHeight;
  final bool isNarrow;
  final double horizontalPadding;
  final double bottomPadding;
  final double maxBottomSheetHeight;
  final double heroOverlap;
  final double logoHeight;
  final double titleSize;
  final double descSize;
  final double buttonHeight;
  final double buttonTextSize;
  final double buttonGap;
}

class _OnboardingSceneDelegate extends MultiChildLayoutDelegate {
  _OnboardingSceneDelegate({required this.heroOverlap});

  static const String heroId = 'hero';
  static const String panelId = 'panel';
  final double heroOverlap;

  @override
  void performLayout(Size size) {
    final panelSize = layoutChild(
      panelId,
      BoxConstraints(
        minWidth: size.width,
        maxWidth: size.width,
        minHeight: 0.0,
        maxHeight: size.height * 0.68,
      ),
    );

    final effectiveOverlap = math.min(heroOverlap, panelSize.height * 0.25);
    final heroHeight = math.max(
      110.0,
      size.height - panelSize.height + effectiveOverlap,
    );

    layoutChild(heroId, BoxConstraints.tight(Size(size.width, heroHeight)));

    positionChild(heroId, Offset.zero);
    positionChild(panelId, Offset(0.0, size.height - panelSize.height));
  }

  @override
  bool shouldRelayout(covariant _OnboardingSceneDelegate oldDelegate) {
    return oldDelegate.heroOverlap != heroOverlap;
  }
}

/// Single-page bilingual Roadik welcome screen with auto-crossfading hero visuals.
class OnBoardingScreen extends StatefulWidget {
  const OnBoardingScreen({super.key});

  @override
  State<OnBoardingScreen> createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnBoardingScreen> {
  static const Color _obsidianBg = Color(0xFF0B0D12);
  bool _isNavigating = false;

  Future<void> _selectLanguageAndContinue(String languageCode) async {
    if (_isNavigating) return;
    _isNavigating = true;

    context.read<LocalizationCubit>().changeLanguage(languageCode);
    await AppPreferences().setOnboardingCompleted(true);
    if (!mounted) return;

    Navigator.pushReplacementNamed(context, AppRoutes.login);
  }

  Widget _buildWelcomeCopy(BuildContext context, _OnboardingMetrics m) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final descBaseStyle = TextStyle(
      fontSize: m.descSize,
      color: const Color(0xFFB8C0CE),
      height: m.isCompactHeight ? 1.50 : 1.60,
      fontWeight: FontWeight.w400,
    );
    final highlightYellow = descBaseStyle.copyWith(
      color: AppColors.roadikYellow,
      fontWeight: FontWeight.w600,
    );
    final highlightWhite = descBaseStyle.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.w600,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          AppAssets.roadikBilingualTextWhite,
          height: m.logoHeight,
          fit: BoxFit.contain,
        ),
        SizedBox(height: m.isTinyHeight ? 8.0 : (m.isCompactHeight ? 10.0 : 14.0)),
        Text(
          isAr ? 'أهلاً بك في روديك' : 'Welcome to Roadik',
          textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: m.titleSize,
            fontWeight: FontWeight.w600,
            color: Colors.white,
            height: 1.25,
          ),
        ),
        SizedBox(height: m.isTinyHeight ? 6.0 : 8.0),
        Text.rich(
          TextSpan(
            style: descBaseStyle,
            children: isAr
                ? [
                    const TextSpan(text: 'المنصة الرقمية الأولى التي تجمع كل من '),
                    TextSpan(
                      text: 'المعارض والسيارات',
                      style: highlightYellow,
                    ),
                    const TextSpan(text: ' و'),
                    TextSpan(
                      text: 'خدمات الصيانة والحماية والعناية',
                      style: highlightWhite,
                    ),
                    const TextSpan(text: ' و'),
                    TextSpan(
                      text: 'الإطارات والبطاريات وقطع الغيار والإكسسوارات',
                      style: highlightWhite,
                    ),
                    const TextSpan(text: ' وكذلك '),
                    TextSpan(
                      text: 'المساعدة والإنقاذ على الطريق',
                      style: highlightYellow,
                    ),
                    const TextSpan(
                      text: ' وكل ما يخص عالم السيارات في مكان واحد.',
                    ),
                  ]
                : [
                    const TextSpan(
                      text: 'The first digital platform bringing together ',
                    ),
                    TextSpan(
                      text: 'car showrooms and vehicles',
                      style: highlightYellow,
                    ),
                    const TextSpan(text: ', '),
                    TextSpan(
                      text: 'maintenance, protection & detailing services',
                      style: highlightWhite,
                    ),
                    const TextSpan(text: ', '),
                    TextSpan(
                      text: 'tires, batteries, spare parts & accessories',
                      style: highlightWhite,
                    ),
                    const TextSpan(text: ', as well as '),
                    TextSpan(
                      text: 'roadside assistance & rescue',
                      style: highlightYellow,
                    ),
                    const TextSpan(
                      text: ', and everything automotive in one place.',
                    ),
                  ],
          ),
          textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildLanguageButtons(_OnboardingMetrics m) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          height: m.buttonHeight,
          child: ElevatedButton(
            key: const Key('onboarding_continue_ar_btn'),
            onPressed: () => _selectLanguageAndContinue('ar'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.roadikYellow,
              foregroundColor: Colors.black,
              elevation: 0,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.0),
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'استمرار باللغة العربية',
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontSize: m.buttonTextSize,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: m.buttonGap),
        SizedBox(
          width: double.infinity,
          height: m.buttonHeight,
          child: OutlinedButton(
            key: const Key('onboarding_continue_en_btn'),
            onPressed: () => _selectLanguageAndContinue('en'),
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFF131722),
              foregroundColor: Colors.white,
              elevation: 0,
              side: BorderSide(
                color: Colors.white.withValues(alpha: 0.24),
                width: 1.2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.0),
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Continue in English',
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  fontSize: m.buttonTextSize,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomSafe = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      backgroundColor: _obsidianBg,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final m = _OnboardingMetrics(
            height: constraints.maxHeight,
            width: constraints.maxWidth,
            bottomSafe: bottomSafe,
          );

          return CustomMultiChildLayout(
            delegate: _OnboardingSceneDelegate(heroOverlap: m.heroOverlap),
            children: [
              LayoutId(
                id: _OnboardingSceneDelegate.heroId,
                child: const OnboardingHeroCarousel(
                  bottomSurfaceColor: _obsidianBg,
                ),
              ),
              LayoutId(
                id: _OnboardingSceneDelegate.panelId,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: m.maxBottomSheetHeight,
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: IgnorePointer(
                          child: LayoutBuilder(
                            builder: (context, panelBox) {
                              final fadeStop =
                                  (m.heroOverlap / math.max(1.0, panelBox.maxHeight))
                                      .clamp(0.05, 0.35);
                              return DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    stops: [0.0, fadeStop * 0.55, fadeStop, 1.0],
                                    colors: [
                                      _obsidianBg.withValues(alpha: 0.0),
                                      _obsidianBg.withValues(alpha: 0.80),
                                      _obsidianBg,
                                      _obsidianBg,
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          m.horizontalPadding,
                          0.0,
                          m.horizontalPadding,
                          m.bottomPadding,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildWelcomeCopy(context, m),
                            SizedBox(
                              height: m.isTinyHeight
                                  ? 12.0
                                  : (m.isCompactHeight ? 14.0 : 20.0),
                            ),
                            _buildLanguageButtons(m),
                          ],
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
    );
  }
}
