import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/widgets/main_appbar.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = AppBootstrapService.instance.settings;
    final raw = settings.raw;

    final dynamicAbout =
        raw['about_us']?.toString() ?? raw['about']?.toString();
    final aboutContent =
        (dynamicAbout != null && dynamicAbout.trim().isNotEmpty)
        ? dynamicAbout
        : AppStringsCatalog10.aboutUsPlatformIntro.tr(context);

    return Scaffold(
      appBar: MainAppbar(
        title: AppStringsCatalog09.aboutUsTitle.tr(context),
        backBtn: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Branding Card
            Container(
              padding: EdgeInsets.all(20.r),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1E2129)
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 72.r,
                    height: 72.r,
                    decoration: BoxDecoration(
                      color: AppColors.roadikRed.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        Icons.directions_car_filled_rounded,
                        size: 38.sp,
                        color: AppColors.roadikRed,
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),
                  Text(
                    AppStringsCatalog01.appName.tr(context),
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    AppStringsCatalog10.roadToCarWorldStartsHere.tr(context),
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    aboutContent,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: isDark ? Colors.white70 : Colors.black87,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),

            // Feature Highlights (Matching Homepage)
            Text(
              AppStringsCatalog10.topPlatformFeatures.tr(context),
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            SizedBox(height: 12.h),

            _buildPillarItem(
              context,
              icon: Icons.map_rounded,
              color: const Color(0xFF0284C7),
              title: AppStringsCatalog10.roadikSmartMap.tr(context),
              desc: AppStringsCatalog10.aboutUsFeature1Desc.tr(context),
              isDark: isDark,
            ),
            SizedBox(height: 10.h),

            _buildPillarItem(
              context,
              icon: Icons.video_collection_rounded,
              color: AppColors.roadikRed,
              title: AppStringsCatalog07.carWorldReels.tr(context),
              desc: AppStringsCatalog10.aboutUsFeature2Desc.tr(context),
              isDark: isDark,
            ),
            SizedBox(height: 10.h),

            _buildPillarItem(
              context,
              icon: Icons.support_agent_rounded,
              color: const Color(0xFFF97316),
              title: AppStringsCatalog10.instantRoadsideAssistance247.tr(
                context,
              ),
              desc: AppStringsCatalog10.aboutUsFeature3Desc.tr(context),
              isDark: isDark,
            ),
            SizedBox(height: 10.h),

            _buildPillarItem(
              context,
              icon: Icons.verified_user_rounded,
              color: const Color(0xFF16A34A),
              title: AppStringsCatalog10.verifiedTrustedBusinesses.tr(context),
              desc: AppStringsCatalog10.verifiedBusinessesDesc.tr(context),
              isDark: isDark,
            ),
            SizedBox(height: 24.h),

            // Quality Partners Link Card
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/our_partners'),
              child: Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? const [Color(0xFF1E2129), Color(0xFF282D3A)]
                        : const [Color(0xFFFFF5F5), Color(0xFFFEE2E2)],
                  ),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: (isDark ? AppColors.roadikYellow : AppColors.roadikRed)
                        .withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10.r),
                      decoration: BoxDecoration(
                        color: (isDark
                                ? AppColors.roadikYellow
                                : AppColors.roadikRed)
                            .withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.handshake_rounded,
                        color: isDark
                            ? AppColors.roadikYellow
                            : AppColors.roadikRed,
                        size: 24.sp,
                      ),
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStringsCatalog06.ourPartnersInQuality.tr(
                              context,
                            ),
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black87,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            AppStringsCatalog10.majorQualityBrands.tr(context),
                            style: TextStyle(
                              color: isDark ? Colors.white70 : Colors.black54,
                              fontSize: 10.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: isDark ? Colors.white70 : Colors.black54,
                      size: 16.sp,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24.h),

            // Footer copyright
            Center(
              child: Text(
                AppStringsCatalog09.copyrightNotice.tr(context),
                style: TextStyle(fontSize: 10.5.sp, color: Colors.grey),
              ),
            ),
            SizedBox(height: 16.h),
          ],
        ),
      ),
    );
  }

  Widget _buildPillarItem(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String desc,
    required bool isDark,
  }) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8.r),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(icon, color: color, size: 22.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    color: Colors.grey,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
