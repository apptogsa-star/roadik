import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../config/routes/app_routes.dart';
import '../../config/shared_preference/shared_preference.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/localization/localization_cubit.dart';
import '../../core/utils/app_colors.dart';
import '../../core/utils/app_strings.dart';
import '../auth/presentation/cubit/auth_cubit.dart';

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
    HapticFeedback.selectionClick();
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

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar' ||
        Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      backgroundColor: const Color(0xFF0E1116),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background ambient lights
          Positioned(
            top: -120.h,
            left: -80.w,
            child: Container(
              width: 350.r,
              height: 350.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.18),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 60.h,
            right: -60.w,
            child: Container(
              width: 300.r,
              height: 300.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.secondary.withValues(alpha: 0.12),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // 1. Official Roadik Brand Logo from side drawer (Far Right in RTL)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 32.r,
                            height: 32.r,
                            decoration: BoxDecoration(
                              color: AppColors.roadikYellow,
                              borderRadius: BorderRadius.circular(7.r),
                            ),
                            child: Center(
                              child: Text(
                                'R',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 20.sp,
                                  fontFamily: 'sans-serif',
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'روديك',
                                style: TextStyle(
                                  color: AppColors.roadikYellow,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.bold,
                                  height: 1.1,
                                ),
                              ),
                              Text(
                                'Roadik',
                                style: TextStyle(
                                  color: AppColors.roadikYellow,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                                  height: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      // 2. Language Switcher Pill (Far Left in RTL - NO Skip button)
                      InkWell(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          final nextLang = isArabic ? 'en' : 'ar';
                          context.read<LocalizationCubit>().changeLanguage(nextLang);
                        },
                        borderRadius: BorderRadius.circular(16.r),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 5.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF161920),
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.15),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.language_rounded,
                                color: AppColors.secondary,
                                size: 14.r,
                              ),
                              SizedBox(width: 5.w),
                              Text(
                                isArabic ? 'English' : 'عربي',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Page View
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
                        title: isArabic
                            ? 'كل ما تحتاجه لسيارتك في مكان واحد'
                            : 'Everything Your Car Needs in One Place',
                        description: isArabic
                            ? 'اكتشف الورش المعتمدة ومعارض السيارات بالقرب منك.'
                            : 'Discover trusted auto workshops and showrooms near you.',
                        illustration: _buildSlide1Illustration(isArabic),
                      ),
                      _buildPage(
                        context: context,
                        title: isArabic
                            ? 'مساعدة فورية على الطريق أينما كنت'
                            : 'Instant Roadside Assistance Anywhere',
                        description: isArabic
                            ? 'طلب أسرع ونش إنقاذ وصيانة متنقلة لسيارتك بلمسة واحدة.'
                            : 'Request fast tow trucks and mobile mechanics with one tap.',
                        illustration: _buildSlide2Illustration(isArabic),
                      ),
                      _buildPage(
                        context: context,
                        title: isArabic
                            ? 'شاهد ريلز السيارات وتواصل مباشرة'
                            : 'Watch Car Reels & Connect Directly',
                        description: isArabic
                            ? 'فيديوهات حصرية وتواصل مباشر مع مقدم الخدمة عبر الشات.'
                            : 'Short video clips and direct chat with verified providers.',
                        illustration: _buildSlide3Illustration(isArabic),
                      ),
                    ],
                  ),
                ),

                // Bottom Navigation & Controls
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Indicators on the RIGHT and Next Button on the LEFT in RTL
                      if (_currentIndex < 2)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // 1. Page Indicators (renders on the RIGHT in RTL)
                            Row(
                              children: List.generate(3, (index) {
                                final isActive = index == _currentIndex;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeOutCubic,
                                  margin: EdgeInsets.symmetric(horizontal: 4.w),
                                  width: isActive ? 34.w : 10.w,
                                  height: 6.h,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(4.r),
                                    gradient: isActive
                                        ? LinearGradient(
                                            colors: [
                                              AppColors.primary,
                                              AppColors.secondary,
                                            ],
                                          )
                                        : null,
                                    color: isActive
                                        ? null
                                        : Colors.white.withValues(alpha: 0.18),
                                  ),
                                );
                              }),
                            ),

                            // 2. Next Circular Button (renders on the LEFT in RTL)
                            GestureDetector(
                              onTap: _onNext,
                              child: Container(
                                width: 56.r,
                                height: 56.r,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.primary,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withValues(alpha: 0.35),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Icon(
                                      Icons.arrow_back_ios_new_rounded,
                                      color: Colors.white,
                                      size: 20.r,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        // Slide 2: Prominent CTA Buttons (Start Journey + Continue as Guest)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Indicators on slide 2
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(3, (index) {
                                final isActive = index == _currentIndex;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeOutCubic,
                                  margin: EdgeInsets.symmetric(horizontal: 4.w),
                                  width: isActive ? 34.w : 10.w,
                                  height: 6.h,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(4.r),
                                    gradient: isActive
                                        ? LinearGradient(
                                            colors: [
                                              AppColors.primary,
                                              AppColors.secondary,
                                            ],
                                          )
                                        : null,
                                    color: isActive
                                        ? null
                                        : Colors.white.withValues(alpha: 0.18),
                                  ),
                                );
                              }),
                            ),
                            SizedBox(height: 20.h),

                            // Primary CTA Button
                            SizedBox(
                              width: double.infinity,
                              height: 52.h,
                              child: ElevatedButton(
                                onPressed: () {
                                  HapticFeedback.mediumImpact();
                                  _finishOnboarding(navigateToLogin: true);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  elevation: 8,
                                  shadowColor: AppColors.primary.withValues(alpha: 0.5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16.r),
                                  ),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        isArabic
                                            ? 'ابدأ رحلتك مع روديك'
                                            : 'Start Your Journey with Roadik',
                                        style: TextStyle(
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      SizedBox(width: 8.w),
                                        Directionality(
                                          textDirection: TextDirection.ltr,
                                          child: Icon(
                                            Icons.arrow_back_rounded,
                                            size: 20.r,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 12.h),

                            // Guest Mode Button
                            TextButton(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                _finishOnboarding(navigateToLogin: false);
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.white70,
                              ),
                              child: Text(
                                AppStrings.continueAsGuest.tr(context),
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                  decorationColor: Colors.white38,
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Single Onboarding Page Content (Clean, uncluttered, focused)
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
          Expanded(
            flex: 6,
            child: Center(child: illustration),
          ),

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

                // Description (concise & punchy)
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

  // Slide 1 Visual: Automotive Hub & Workshop Grid
  Widget _buildSlide1Illustration(bool isArabic) {
    return ScaleTransition(
      scale: _pulseAnimation,
      child: Container(
        width: 270.r,
        height: 270.r,
        decoration: BoxDecoration(
          color: const Color(0xFF161920),
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.35),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.2),
              blurRadius: 30,
              spreadRadius: 4,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Center Big Car Icon
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(20.r),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.directions_car_filled_rounded,
                    color: Colors.white,
                    size: 54.r,
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    'ROADIK AUTO',
                    style: TextStyle(
                      color: const Color(0xFF0E1116),
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ],
            ),

            // Floating Satellite Pills
            Positioned(
              top: 24.h,
              right: 18.w,
              child: _buildFloatingPill(
                icon: Icons.build_circle_rounded,
                label: isArabic ? 'ورش ميكانيكا' : 'Auto Workshops',
                color: AppColors.primary,
              ),
            ),
            Positioned(
              bottom: 24.h,
              left: 18.w,
              child: _buildFloatingPill(
                icon: Icons.storefront_rounded,
                label: isArabic ? 'معارض سيارات' : 'Car Showrooms',
                color: AppColors.secondary,
              ),
            ),
            Positioned(
              bottom: 30.h,
              right: 20.w,
              child: _buildFloatingPill(
                icon: Icons.auto_awesome_rounded,
                label: isArabic ? 'نانو سيراميك' : 'Nano Ceramic',
                color: Colors.cyanAccent,
              ),
            ),
            Positioned(
              top: 30.h,
              left: 18.w,
              child: _buildFloatingPill(
                icon: Icons.electric_bolt_rounded,
                label: isArabic ? 'كهرباء وتكييف' : 'Electric & AC',
                color: Colors.orangeAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Slide 2 Visual: 24/7 Roadside Assistance & Emergency Towing
  Widget _buildSlide2Illustration(bool isArabic) {
    return ScaleTransition(
      scale: _pulseAnimation,
      child: Container(
        width: 270.r,
        height: 270.r,
        decoration: BoxDecoration(
          color: const Color(0xFF161920),
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.secondary.withValues(alpha: 0.45),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.secondary.withValues(alpha: 0.22),
              blurRadius: 30,
              spreadRadius: 4,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Center SOS Towing Emblem
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(20.r),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.secondary,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.minor_crash_rounded,
                    color: AppColors.secondary,
                    size: 54.r,
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    '24/7 RESCUE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ],
            ),

            // Floating Rescue Pills
            Positioned(
              top: 24.h,
              right: 18.w,
              child: _buildFloatingPill(
                icon: Icons.car_crash_rounded,
                label: isArabic ? 'ونش سطحة' : 'Flatbed Tow',
                color: AppColors.secondary,
              ),
            ),
            Positioned(
              bottom: 24.h,
              left: 18.w,
              child: _buildFloatingPill(
                icon: Icons.battery_charging_full_rounded,
                label: isArabic ? 'شحن بطارية' : 'Battery Jump',
                color: Colors.lightGreenAccent,
              ),
            ),
            Positioned(
              top: 30.h,
              left: 18.w,
              child: _buildFloatingPill(
                icon: Icons.tire_repair_rounded,
                label: isArabic ? 'إصلاح بنشر' : 'Tire Repair',
                color: Colors.amberAccent,
              ),
            ),
            Positioned(
              bottom: 30.h,
              right: 20.w,
              child: _buildFloatingPill(
                icon: Icons.local_gas_station_rounded,
                label: isArabic ? 'وقود طوارئ' : 'Emergency SOS',
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Slide 3 Visual: Reels, Map Pin & Direct Chat Confirmation
  Widget _buildSlide3Illustration(bool isArabic) {
    return ScaleTransition(
      scale: _pulseAnimation,
      child: Container(
        width: 270.r,
        height: 270.r,
        decoration: BoxDecoration(
          color: const Color(0xFF161920),
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.35),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.2),
              blurRadius: 30,
              spreadRadius: 4,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Center Media & Direct Chat Hub
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(20.r),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.video_collection_rounded,
                    color: Colors.white,
                    size: 54.r,
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    'REELS & CHAT',
                    style: TextStyle(
                      color: const Color(0xFF0E1116),
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ],
            ),

            // Floating Features
            Positioned(
              top: 24.h,
              right: 18.w,
              child: _buildFloatingPill(
                icon: Icons.play_arrow_rounded,
                label: isArabic ? 'استكشف ريلز' : 'Explore Reels',
                color: AppColors.primary,
              ),
            ),
            Positioned(
              bottom: 24.h,
              left: 18.w,
              child: _buildFloatingPill(
                icon: Icons.map_rounded,
                label: isArabic ? 'خريطة تفاعلية' : 'Interactive Map',
                color: Colors.lightBlueAccent,
              ),
            ),
            Positioned(
              top: 30.h,
              left: 18.w,
              child: _buildFloatingPill(
                icon: Icons.check_circle_rounded,
                label: isArabic ? 'تأكيد الطلب' : 'Confirm Order',
                color: Colors.greenAccent,
              ),
            ),
            Positioned(
              bottom: 30.h,
              right: 20.w,
              child: _buildFloatingPill(
                icon: Icons.chat_bubble_rounded,
                label: isArabic ? 'شات وتواصل' : 'Direct Chat',
                color: AppColors.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Floating Pill Widget Helper
  Widget _buildFloatingPill({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1116).withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: color.withValues(alpha: 0.5),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 6,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 12.r),
          SizedBox(width: 4.w),
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: 9.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
