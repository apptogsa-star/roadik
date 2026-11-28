import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../config/routes/app_routes.dart';
import '../../../../config/shared_preference/shared_preference.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/localization_cubit.dart';
import '../../../../core/utils/app_strings.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../widgets/onboarding_background_lights.dart';
import '../widgets/onboarding_controls.dart';
import '../widgets/onboarding_header.dart';
import '../widgets/onboarding_illustrations.dart';

class OnBoardingScreen extends StatefulWidget {
  const OnBoardingScreen({super.key});

  @override
  State<OnBoardingScreen> createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnBoardingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.96, end: 1.04).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_currentIndex < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finishOnboarding(navigateToLogin: true);
    }
  }

  Future<void> _finishOnboarding({required bool navigateToLogin}) async {
    await AppPreferences().setOnboardingCompleted(true);
    if (!mounted) return;

    if (navigateToLogin) {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    } else {
      // Guest mode entry
      await context.read<AuthCubit>().loginAsGuest();
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.main);
    }
  }

  Widget _buildPage({
    required BuildContext context,
    required String title,
    required String description,
    required Widget illustration,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Illustration / Visual Card
          Expanded(flex: 6, child: Center(child: illustration)),

          // Content section
          Expanded(
            flex: 4,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Main Title
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1.35,
                  ),
                ),
                SizedBox(height: 10.h),

                // Description
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    color: Colors.white60,
                    height: 1.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic =
        Localizations.localeOf(context).languageCode == 'ar' ||
        Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      backgroundColor: const Color(0xFF0E1116),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const OnboardingBackgroundLights(),
          SafeArea(
            child: Column(
              children: [
                OnboardingHeader(
                  isArabic: isArabic,
                  onLanguageTap: () {
                    HapticFeedback.lightImpact();
                    final nextLang = isArabic ? 'en' : 'ar';
                    context.read<LocalizationCubit>().changeLanguage(nextLang);
                  },
                ),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const BouncingScrollPhysics(),
                    onPageChanged: (index) {
                      setState(() => _currentIndex = index);
                    },
                    children: [
                      _buildPage(
                        context: context,
                        title: AppStringsCatalog09.onboardingTitle1.tr(context),
                        description: AppStringsCatalog09.onboardingDesc1.tr(
                          context,
                        ),
                        illustration: OnboardingSlide1Illustration(
                          pulseAnimation: _pulseAnimation,
                          isArabic: isArabic,
                        ),
                      ),
                      _buildPage(
                        context: context,
                        title: AppStringsCatalog09.onboardingTitle2.tr(context),
                        description: AppStringsCatalog09.onboardingDesc2.tr(
                          context,
                        ),
                        illustration: OnboardingSlide2Illustration(
                          pulseAnimation: _pulseAnimation,
                          isArabic: isArabic,
                        ),
                      ),
                      _buildPage(
                        context: context,
                        title: AppStringsCatalog09.onboardingTitle3.tr(context),
                        description: AppStringsCatalog09.onboardingDesc3.tr(
                          context,
                        ),
                        illustration: OnboardingSlide3Illustration(
                          pulseAnimation: _pulseAnimation,
                          isArabic: isArabic,
                        ),
                      ),
                    ],
                  ),
                ),
                OnboardingControls(
                  currentIndex: _currentIndex,
                  onNext: _onNext,
                  onStartJourney: () => _finishOnboarding(navigateToLogin: true),
                  onContinueAsGuest: () =>
                      _finishOnboarding(navigateToLogin: false),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
