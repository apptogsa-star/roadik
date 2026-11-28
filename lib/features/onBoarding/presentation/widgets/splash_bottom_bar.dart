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
      left: 36.w,
      right: 36.w,
      bottom: 42.h,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final percent = (controller.value * 100).toInt().clamp(0, 100);
          final isAr = Localizations.localeOf(context).languageCode == 'ar';
          final isReady = controller.value >= 0.88;

          return Opacity(
            opacity: bottomBarOpacity.value,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Ignition Status & Live Speed Percentage
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.bolt_rounded,
                            size: 14.r,
                            color: isReady
                                ? AppColors.roadikYellow
                                : Colors.white38,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            isReady
                                ? (isAr ? 'جاهز للانطلاق' : 'SYSTEM READY')
                                : (isAr
                                      ? 'جاري تهيئة النظام...'
                                      : 'STARTING ENGINE...'),
                            style: TextStyle(
                              fontSize: 10.5.sp,
                              color: isReady
                                  ? AppColors.roadikYellow
                                  : Colors.white54,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '$percent%',
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          color: isReady
                              ? AppColors.roadikYellow
                              : Colors.white70,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 4.h),

                // High-Tech Turbo Progress Bar
                Container(
                  height: 4.0.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E232E),
                    borderRadius: BorderRadius.circular(3.r),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: controller.value.clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.roadikRed, AppColors.roadikYellow],
                        ),
                        borderRadius: BorderRadius.circular(3.r),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
