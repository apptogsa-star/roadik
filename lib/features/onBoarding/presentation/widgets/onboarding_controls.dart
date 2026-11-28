import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_strings.dart';

class OnboardingControls extends StatelessWidget {
  const OnboardingControls({
    super.key,
    required this.currentIndex,
    required this.onNext,
    required this.onStartJourney,
    required this.onContinueAsGuest,
  });

  final int currentIndex;
  final VoidCallback onNext;
  final VoidCallback onStartJourney;
  final VoidCallback onContinueAsGuest;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Indicators on the RIGHT and Next Button on the LEFT in RTL
          if (currentIndex < 2)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 1. Page Indicators (renders on the RIGHT in RTL)
                Row(
                  children: List.generate(3, (index) {
                    final isActive = index == currentIndex;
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
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onNext();
                  },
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
                    final isActive = index == currentIndex;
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
                      onStartJourney();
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
                      child: Text(
                        AppStringsCatalog09.startYourJourneyWithRoadik.tr(
                          context,
                        ),
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),

                // Guest Mode Button
                TextButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    onContinueAsGuest();
                  },
                  style: TextButton.styleFrom(foregroundColor: Colors.white70),
                  child: Text(
                    AppStringsCatalog06.continueAsGuest.tr(context),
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
    );
  }
}
