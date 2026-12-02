import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_colors.dart';

class SplashBottomBar extends StatelessWidget {
  const SplashBottomBar({
    super.key,
    required this.progress,
    required this.bottomBarOpacity,
  });

  final Animation<double> progress;
  final Animation<double> bottomBarOpacity;

  @override
  Widget build(BuildContext context) {
    final viewSize = MediaQuery.sizeOf(context);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final bottomOffset =
        bottomInset + (viewSize.height * 0.032).clamp(14.0, 32.0);
    final sidePadding = (viewSize.width * 0.065).clamp(16.0, 28.0);

    return Positioned(
      left: sidePadding,
      right: sidePadding,
      bottom: bottomOffset,
      child: AnimatedBuilder(
        animation: Listenable.merge([progress, bottomBarOpacity]),
        builder: (context, _) {
          final opacity = bottomBarOpacity.value.clamp(0.0, 1.0);
          if (opacity <= 0.005) return const SizedBox.shrink();

          final clampedProgress = progress.value.clamp(0.0, 1.0);
          final percent = (1 + (clampedProgress * 99)).round().clamp(1, 100);
          final isAr = Localizations.localeOf(context).languageCode == 'ar';
          final isReady = clampedProgress >= 0.92;

          return Opacity(
            opacity: opacity,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: const Color(0xFF0A0C10).withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: isReady
                      ? AppColors.roadikYellow.withValues(alpha: 0.45)
                      : Colors.white.withValues(alpha: 0.12),
                  width: 1.0,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Status Text & Live Speed Percentage
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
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
                            Flexible(
                              child: Text(
                                isReady
                                    ? (isAr ? 'جاهز للانطلاق' : 'SYSTEM READY')
                                    : (isAr
                                          ? 'جاري تهيئة الطريق...'
                                          : 'STARTING ENGINE...'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  color: isReady
                                      ? AppColors.roadikYellow
                                      : const Color(0xFFF1F5F9),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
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
                            color: AppColors.secondary,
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
                      widthFactor: (0.01 + clampedProgress * 0.99).clamp(
                        0.01,
                        1.0,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primary,
                              AppColors.secondary,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(4.r),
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
