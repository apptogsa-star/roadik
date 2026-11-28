import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_colors.dart';

class SplashBottomBar extends StatelessWidget {
  const SplashBottomBar({
    super.key,
    required this.controller,
    required this.bottomBarOpacity,
  });

  final AnimationController controller;
  final Animation<double> bottomBarOpacity;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 28.w,
      right: 28.w,
      bottom: 44.h,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final percent = (controller.value * 100).toInt().clamp(0, 100);
          final isAr = Localizations.localeOf(context).languageCode == 'ar';
          final isReady = controller.value >= 0.88;

          return Opacity(
            opacity: bottomBarOpacity.value,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: const Color(0xFF0A0C10).withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: isReady
                      ? AppColors.roadikYellow.withValues(alpha: 0.45)
                      : Colors.white.withValues(alpha: 0.12),
                  width: 1.2.w,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.65),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                  if (isReady)
                    BoxShadow(
                      color: AppColors.roadikYellow.withValues(alpha: 0.25),
                      blurRadius: 16,
                      spreadRadius: 1,
                    ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Status Text & Live Speed Percentage
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 20.r,
                            height: 20.r,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isReady
                                  ? AppColors.roadikYellow.withValues(
                                      alpha: 0.20,
                                    )
                                  : Colors.white.withValues(alpha: 0.08),
                            ),
                            child: Icon(
                              isReady
                                  ? Icons.check_circle_rounded
                                  : Icons.bolt_rounded,
                              size: 13.r,
                              color: isReady
                                  ? AppColors.roadikYellow
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            isReady
                                ? (isAr ? 'جاهز للانطلاق' : 'SYSTEM READY')
                                : (isAr
                                      ? 'جاري تهيئة الطريق...'
                                      : 'STARTING ENGINE...'),
                            style: TextStyle(
                              fontSize: 11.5.sp,
                              color: isReady
                                  ? AppColors.roadikYellow
                                  : const Color(0xFFF1F5F9),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(6.r),
                          border: Border.all(
                            color: isReady
                                ? AppColors.roadikYellow.withValues(alpha: 0.3)
                                : Colors.white.withValues(alpha: 0.08),
                            width: 0.8.w,
                          ),
                        ),
                        child: Text(
                          '$percent%',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: isReady
                                ? AppColors.roadikYellow
                                : const Color(0xFFFACC15),
                            fontWeight: FontWeight.w800,
                            fontFamily: 'monospace',
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),

                  // High-Tech Turbo Progress Bar
                  Container(
                    height: 5.5.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF161922),
                      borderRadius: BorderRadius.circular(4.r),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.06),
                        width: 0.5,
                      ),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: controller.value.clamp(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.roadikRed,
                              AppColors.roadikYellow,
                              Color(0xFFFDE047),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(4.r),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.roadikYellow.withValues(
                                alpha: isReady ? 0.6 : 0.35,
                              ),
                              blurRadius: isReady ? 10 : 6,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
