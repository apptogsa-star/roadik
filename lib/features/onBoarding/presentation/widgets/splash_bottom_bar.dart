import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_colors.dart';

/// Minimal, sleek post-ignition loading bar that floats cleanly over the
/// bottom atmospheric scrim without boxing out the illuminated car.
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
        bottomInset + (viewSize.height * 0.036).clamp(16.0, 34.0);
    final sidePadding = (viewSize.width * 0.085).clamp(22.0, 36.0);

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
          // Reaches 100% only at the exact final frame so navigation triggers
          // immediately with zero lingering pause at 100%.
          final percent = clampedProgress >= 0.999
              ? 100
              : (1 + (clampedProgress * 99).floor()).clamp(1, 99);
          final isAr = Localizations.localeOf(context).languageCode == 'ar';
          final isReady = percent >= 95;

          return Opacity(
            opacity: opacity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        isReady
                            ? (isAr ? 'جاهز للانطلاق' : 'SYSTEM READY')
                            : (isAr
                                  ? 'جاري تهيئة الطريق...'
                                  : 'PREPARING ROAD...'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: isReady
                              ? AppColors.secondary
                              : Colors.white.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w600,
                          letterSpacing: isAr ? 0.0 : 0.4,
                          shadows: const [
                            Shadow(color: Colors.black87, blurRadius: 6),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      '$percent%',
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'monospace',
                        shadows: const [
                          Shadow(color: Colors.black87, blurRadius: 6),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                Container(
                  height: 3.5.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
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
                        borderRadius: BorderRadius.circular(100.r),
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
