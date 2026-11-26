import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/features/explore/presentation/pages/explore_screen.dart';

class EmergencyQuickDialFab extends StatefulWidget {
  const EmergencyQuickDialFab({super.key});

  static void showEmergencySheet(BuildContext context) {
    _EmergencyQuickDialFabState.showEmergencySheet(context);
  }

  @override
  State<EmergencyQuickDialFab> createState() => _EmergencyQuickDialFabState();
}

class _EmergencyQuickDialFabState extends State<EmergencyQuickDialFab>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.96, end: 1.04).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _openNearestGasStation() async {
    HapticFeedback.mediumImpact();
    // Launch Google Maps for the nearest gas station
    final Uri googleMapsUrl = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=gas+station',
    );
    final Uri geoUrl = Uri.parse('geo:0,0?q=gas+station');

    try {
      if (await canLaunchUrl(geoUrl)) {
        await launchUrl(geoUrl, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(googleMapsUrl)) {
        await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      if (await canLaunchUrl(googleMapsUrl)) {
        await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(scale: _scaleAnimation.value, child: child);
      },
      child: GestureDetector(
        onTap: _openNearestGasStation,
        onLongPress: () => showEmergencySheet(context),
        child: Container(
          width: 48.r,
          height: 48.r,
          decoration: BoxDecoration(
            color: AppColors.roadikYellow,
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.black.withValues(alpha: 0.12),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Icon(
              Icons.local_gas_station_rounded,
              color: Colors.black87,
              size: 24.r,
            ),
          ),
        ),
      ),
    );
  }

  static void showEmergencySheet(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.88,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            border: Border.all(
              color: isDark
                  ? AppColors.borderDark
                  : Colors.grey.withValues(alpha: 0.2),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 25,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 14.h),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag Handle
                  Center(
                    child: Container(
                      width: 44.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),

                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(7.r),
                              decoration: BoxDecoration(
                                color: AppColors.roadikRed.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.emergency_rounded,
                                color: AppColors.roadikRed,
                                size: 22,
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppStrings.roadsideEmergency247.tr(context),
                                    style: context.text.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14.5.sp,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    AppStrings.roadsideEmergencySubtitle.tr(context),
                                    style: TextStyle(
                                      fontSize: 10.5.sp,
                                      color: Colors.grey,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 20),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  SizedBox(height: 14.h),

                  // 1. طلب وقود طوارئ
                  _buildQuickActionTile(
                    context,
                    icon: Icons.local_gas_station_rounded,
                    iconBg: AppColors.roadikYellow,
                    iconColor: Colors.black87,
                    title: AppStrings.requestEmergencyFuel.tr(context),
                    subtitle: AppStrings.requestEmergencyFuelSubtitle.tr(context),
                    badgeText: AppStrings.fastestResponse.tr(context),
                    badgeColor: AppColors.roadikRed,
                    isDark: isDark,
                    onTap: () {
                      Navigator.pop(ctx);
                      _showFuelDialog(context);
                    },
                  ),
                  SizedBox(height: 10.h),

                  // 2. طلب ونش إنقاذ
                  _buildQuickActionTile(
                    context,
                    icon: Icons.minor_crash_rounded,
                    iconBg: AppColors.roadikRed,
                    iconColor: Colors.white,
                    title: AppStrings.requestTowingTruck.tr(context),
                    subtitle: AppStrings.requestTowingTruckSubtitle.tr(context),
                    badgeText: AppStrings.available24Hours.tr(context),
                    badgeColor: AppColors.roadikYellow,
                    isDark: isDark,
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ExploreScreen(
                            initialCategorySlug: 'towing',
                            initialFocus: 'businesses',
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 10.h),

                  // 3. شحن أو تبديل بطارية
                  _buildQuickActionTile(
                    context,
                    icon: Icons.battery_charging_full_rounded,
                    iconBg: Colors.green,
                    iconColor: Colors.white,
                    title: AppStrings.batteryJumpOrReplace.tr(context),
                    subtitle: AppStrings.batteryJumpOrReplaceSubtitle.tr(context),
                    badgeText: AppStrings.instantCheck.tr(context),
                    badgeColor: Colors.green,
                    isDark: isDark,
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ExploreScreen(
                            initialCategorySlug: 'mobile-battery',
                            initialFocus: 'businesses',
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 10.h),

                  // 4. إصلاح وتغيير إطارات (بنشر متنقل)
                  _buildQuickActionTile(
                    context,
                    icon: Icons.tire_repair_rounded,
                    iconBg: Colors.orange,
                    iconColor: Colors.white,
                    title: AppStrings.tireRepairAndChange.tr(context),
                    subtitle: AppStrings.tireRepairAndChangeSubtitle.tr(context),
                    badgeText: AppStrings.quickService.tr(context),
                    badgeColor: Colors.orange,
                    isDark: isDark,
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ExploreScreen(
                            initialCategorySlug: 'flat-tire',
                            initialFocus: 'businesses',
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 14.h),

                  // Call Hotline Action
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: Colors.grey.withValues(alpha: 0.18)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.support_agent_rounded,
                              color: AppColors.roadikYellow,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              AppStrings.hotlineEmergencyNumber.tr(context),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            AppToast.showInfo(
                              context,
                              AppStrings.callingHotlineMsg.tr(context),
                            );
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.roadikRed,
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 4.h,
                            ),
                          ),
                          child: Text(
                            AppStrings.instantCall.tr(context),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static Widget _buildQuickActionTile(
    BuildContext context, {
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String badgeText,
    required Color badgeColor,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isDark
                ? AppColors.borderDark
                : Colors.grey.withValues(alpha: 0.18),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10.r),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: iconColor, size: 22.r),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13.sp,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(5.r),
                          border: Border.all(
                            color: badgeColor.withValues(alpha: 0.4),
                            width: 0.8,
                          ),
                        ),
                        child: Text(
                          badgeText,
                          style: TextStyle(
                            color: badgeColor,
                            fontSize: 9.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      color: Colors.grey,
                      height: 1.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            SizedBox(width: 6.w),
            Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? Icons.chevron_left_rounded
                  : Icons.chevron_right_rounded,
              size: 18.r,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  static void _showFuelDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          padding: EdgeInsets.all(20.r),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            border: Border.all(
              color: isDark ? AppColors.borderDark : Colors.grey.shade200,
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    margin: EdgeInsets.only(bottom: 16.h),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),
                Row(
                  children: [
                    const Icon(
                      Icons.local_gas_station_rounded,
                      color: AppColors.roadikYellow,
                      size: 26,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      AppStrings.requestEmergencyFuel.tr(context),
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  'اختر نوع خدمة الوقود التي تناسب حالتك الآن:',
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                ),
                SizedBox(height: 16.h),
                // Option 1: Nearest Gas Station on Map
                InkWell(
                  onTap: () {
                    Navigator.pop(ctx);
                    final Uri googleMapsUrl = Uri.parse(
                      'https://www.google.com/maps/search/?api=1&query=gas+station',
                    );
                    launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
                  },
                  borderRadius: BorderRadius.circular(14.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF14171E) : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: AppColors.roadikYellow.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8.r),
                          decoration: BoxDecoration(
                            color: AppColors.roadikYellow.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.map_rounded,
                            color: AppColors.roadikYellow,
                            size: 22,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'أقرب محطة وقود (خريطة مباشرة)',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.sp,
                                ),
                              ),
                              Text(
                                'افتح الخريطة للتوجه إلى أقرب بنزينة لموقعك',
                                style: TextStyle(fontSize: 11.sp, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_left_rounded, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                // Option 2: Fuel Delivery to your location
                InkWell(
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ExploreScreen(
                          initialCategorySlug: 'fuel-delivery',
                          initialFocus: 'businesses',
                        ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(14.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF14171E) : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: AppColors.roadikRed.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8.r),
                          decoration: BoxDecoration(
                            color: AppColors.roadikRed.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.delivery_dining_rounded,
                            color: AppColors.roadikRed,
                            size: 22,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'توصيل بنزين لموقعك (وقود في موقعك)',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.sp,
                                ),
                              ),
                              Text(
                                'سيارة طوارئ توصل البنزين حتى مكان سيارتك',
                                style: TextStyle(fontSize: 11.sp, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_left_rounded, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
