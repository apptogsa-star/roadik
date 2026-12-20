import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/custom_shimmer.dart';

class NotificationsLoadingState extends StatelessWidget {
  const NotificationsLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 20.h),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 5,
      itemBuilder: (context, index) => Container(
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF141720) : Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isDark
                ? const Color(0xFF202532)
                : Colors.grey.withValues(alpha: 0.15),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomShimmer.circular(radius: 20.r),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomShimmer.rectangular(height: 14.h, width: 140.w),
                      CustomShimmer.rectangular(height: 10.h, width: 50.w),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  CustomShimmer.rectangular(
                    height: 12.h,
                    width: double.infinity,
                  ),
                  SizedBox(height: 6.h),
                  CustomShimmer.rectangular(height: 12.h, width: 200.w),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationsUnavailableState extends StatelessWidget {
  const NotificationsUnavailableState({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(28.r),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _StateIcon(
              isDark: isDark,
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 34,
                color: AppColors.roadikRed,
              ),
            ),
            SizedBox(height: 18.h),
            Text(
              AppStringsCatalog10.notificationsUnavailable.tr(context),
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              Localizations.localeOf(context).languageCode == 'ar'
                  ? 'تعذر الاتصال بخدمة الإشعارات مؤقتاً، يرجى المحاولة لاحقاً'
                  : 'Unable to reach notifications service right now, please try again later',
              style: TextStyle(fontSize: 12.sp, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: isDark
                    ? AppColors.roadikYellow
                    : AppColors.roadikRed,
                side: BorderSide(
                  color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(
                Localizations.localeOf(context).languageCode == 'ar'
                    ? 'إعادة المحاولة'
                    : 'Retry',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationsEmptyState extends StatelessWidget {
  const NotificationsEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(28.r),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _StateIcon(
              isDark: isDark,
              child: const FaIcon(
                FontAwesomeIcons.bellSlash,
                size: 32,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 18.h),
            Text(
              AppStringsCatalog07.noNotificationsCurrently.tr(context),
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              AppStringsCatalog07.noNotificationsSubtitle.tr(context),
              style: TextStyle(
                fontSize: 11.5.sp,
                color: Colors.grey,
                height: 1.3,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _StateIcon extends StatelessWidget {
  const _StateIcon({required this.isDark, required this.child});

  final bool isDark;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: 80.r,
    height: 80.r,
    decoration: BoxDecoration(
      color: isDark ? const Color(0xFF161A24) : Colors.grey.shade100,
      shape: BoxShape.circle,
      border: Border.all(
        color: isDark ? const Color(0xFF272D3D) : Colors.grey.shade300,
      ),
    ),
    child: Center(child: child),
  );
}
