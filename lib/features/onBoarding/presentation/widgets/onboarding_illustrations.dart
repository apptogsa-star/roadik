import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_strings.dart';
import 'onboarding_floating_pill.dart';

class OnboardingSlide1Illustration extends StatelessWidget {
  const OnboardingSlide1Illustration({
    super.key,
    required this.pulseAnimation,
    required this.isArabic,
  });

  final Animation<double> pulseAnimation;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: pulseAnimation,
      child: SizedBox(
        width: 320.w,
        height: 260.h,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Center Big Car Icon Hub
            Container(
              width: 195.r,
              height: 195.r,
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
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.all(16.r),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 2),
                      ),
                      child: Icon(
                        Icons.directions_car_filled_rounded,
                        color: Colors.white,
                        size: 46.r,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        'ROADIK AUTO',
                        style: TextStyle(
                          color: const Color(0xFF0E1116),
                          fontSize: 8.5.sp,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Floating Satellite Pills
            Positioned(
              top: 10.h,
              right: 6.w,
              child: OnboardingFloatingPill(
                icon: Icons.build_circle_rounded,
                label: AppStringsCatalog10.mechanicWorkshops.tr(context),
                color: AppColors.primary,
              ),
            ),
            Positioned(
              top: 42.h,
              left: 6.w,
              child: OnboardingFloatingPill(
                icon: Icons.electric_bolt_rounded,
                label: AppStringsCatalog10.electricityAndAc.tr(context),
                color: Colors.orangeAccent,
              ),
            ),
            Positioned(
              bottom: 42.h,
              right: 6.w,
              child: OnboardingFloatingPill(
                icon: Icons.auto_awesome_rounded,
                label: AppStringsCatalog10.nanoCeramic.tr(context),
                color: Colors.cyanAccent,
              ),
            ),
            Positioned(
              bottom: 10.h,
              left: 6.w,
              child: OnboardingFloatingPill(
                icon: Icons.storefront_rounded,
                label: AppStringsCatalog09.carShowrooms.tr(context),
                color: AppColors.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingSlide2Illustration extends StatelessWidget {
  const OnboardingSlide2Illustration({
    super.key,
    required this.pulseAnimation,
    required this.isArabic,
  });

  final Animation<double> pulseAnimation;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: pulseAnimation,
      child: SizedBox(
        width: 320.w,
        height: 260.h,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Center SOS Towing Emblem
            Container(
              width: 195.r,
              height: 195.r,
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
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.all(16.r),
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
                        size: 46.r,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        '24/7 RESCUE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 8.5.sp,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Floating Rescue Pills
            Positioned(
              top: 10.h,
              right: 6.w,
              child: OnboardingFloatingPill(
                icon: Icons.car_crash_rounded,
                label: AppStringsCatalog10.flatbedTow.tr(context),
                color: AppColors.secondary,
              ),
            ),
            Positioned(
              top: 42.h,
              left: 6.w,
              child: OnboardingFloatingPill(
                icon: Icons.tire_repair_rounded,
                label: AppStringsCatalog10.tirePunctureRepair.tr(context),
                color: Colors.amberAccent,
              ),
            ),
            Positioned(
              bottom: 42.h,
              right: 6.w,
              child: OnboardingFloatingPill(
                icon: Icons.local_gas_station_rounded,
                label: AppStringsCatalog09.emergencyFuel.tr(context),
                color: AppColors.primary,
              ),
            ),
            Positioned(
              bottom: 10.h,
              left: 6.w,
              child: OnboardingFloatingPill(
                icon: Icons.battery_charging_full_rounded,
                label: AppStringsCatalog10.batteryCharging.tr(context),
                color: Colors.lightGreenAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingSlide3Illustration extends StatelessWidget {
  const OnboardingSlide3Illustration({
    super.key,
    required this.pulseAnimation,
    required this.isArabic,
  });

  final Animation<double> pulseAnimation;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: pulseAnimation,
      child: SizedBox(
        width: 320.w,
        height: 260.h,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Center Media & Direct Chat Hub
            Container(
              width: 195.r,
              height: 195.r,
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
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.all(16.r),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 2),
                      ),
                      child: Icon(
                        Icons.video_collection_rounded,
                        color: Colors.white,
                        size: 46.r,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        'REELS & CHAT',
                        style: TextStyle(
                          color: const Color(0xFF0E1116),
                          fontSize: 8.5.sp,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Floating Features
            Positioned(
              top: 10.h,
              right: 6.w,
              child: OnboardingFloatingPill(
                icon: Icons.play_arrow_rounded,
                label: AppStringsCatalog09.exploreReels.tr(context),
                color: AppColors.primary,
              ),
            ),
            Positioned(
              top: 42.h,
              left: 6.w,
              child: OnboardingFloatingPill(
                icon: Icons.map_rounded,
                label: AppStringsCatalog09.interactiveMap.tr(context),
                color: Colors.lightBlueAccent,
              ),
            ),
            Positioned(
              bottom: 42.h,
              right: 6.w,
              child: OnboardingFloatingPill(
                icon: Icons.chat_bubble_rounded,
                label: AppStringsCatalog09.directChat.tr(context),
                color: AppColors.secondary,
              ),
            ),
            Positioned(
              bottom: 10.h,
              left: 6.w,
              child: OnboardingFloatingPill(
                icon: Icons.check_circle_rounded,
                label: AppStringsCatalog01.confirmOrder.tr(context),
                color: Colors.greenAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
