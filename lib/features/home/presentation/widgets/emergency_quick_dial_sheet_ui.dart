import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/features/explore/presentation/pages/explore_screen.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'emergency_fuel_dialog.dart';
import 'emergency_quick_action_tile.dart';

class EmergencyQuickDialSheet {
  static void show(BuildContext context) {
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
                                color: AppColors.roadikRed.withValues(
                                  alpha: 0.12,
                                ),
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
                                    AppStringsCatalog07.roadsideEmergency247.tr(
                                      context,
                                    ),
                                    style: context.text.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14.5.sp,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    AppStringsCatalog07
                                        .roadsideEmergencySubtitle
                                        .tr(context),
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

                  // 1. ط·ظ„ط¨ ظˆظ‚ظˆط¯ ط·ظˆط§ط±ط¦
                  EmergencyQuickActionTile.build(
                    context,
                    icon: Icons.local_gas_station_rounded,
                    iconBg: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
                    iconColor: isDark ? Colors.black87 : Colors.white,
                    title: AppStringsCatalog07.requestEmergencyFuel.tr(context),
                    subtitle: AppStringsCatalog07.requestEmergencyFuelSubtitle
                        .tr(context),
                    badgeText: AppStringsCatalog07.fastestResponse.tr(context),
                    badgeColor: AppColors.roadikRed,
                    isDark: isDark,
                    onTap: () {
                      Navigator.pop(ctx);
                      EmergencyFuelDialog.show(context);
                    },
                  ),
                  SizedBox(height: 10.h),

                  // 2. طلب ونش إنقاذ
                  EmergencyQuickActionTile.build(
                    context,
                    icon: Icons.minor_crash_rounded,
                    iconBg: AppColors.roadikRed,
                    iconColor: Colors.white,
                    title: AppStringsCatalog07.requestTowingTruck.tr(context),
                    subtitle: AppStringsCatalog07.requestTowingTruckSubtitle.tr(
                      context,
                    ),
                    badgeText: AppStringsCatalog07.available24Hours.tr(context),
                    badgeColor: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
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
                  EmergencyQuickActionTile.build(
                    context,
                    icon: Icons.battery_charging_full_rounded,
                    iconBg: Colors.green,
                    iconColor: Colors.white,
                    title: AppStringsCatalog07.batteryJumpOrReplace.tr(context),
                    subtitle: AppStringsCatalog07.batteryJumpOrReplaceSubtitle
                        .tr(context),
                    badgeText: AppStringsCatalog07.instantCheck.tr(context),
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
                  EmergencyQuickActionTile.build(
                    context,
                    icon: Icons.tire_repair_rounded,
                    iconBg: Colors.orange,
                    iconColor: Colors.white,
                    title: AppStringsCatalog07.tireRepairAndChange.tr(context),
                    subtitle: AppStringsCatalog07.tireRepairAndChangeSubtitle
                        .tr(context),
                    badgeText: AppStringsCatalog07.quickService.tr(context),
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
                      border: Border.all(
                        color: Colors.grey.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.support_agent_rounded,
                              color: isDark
                                  ? AppColors.roadikYellow
                                  : AppColors.roadikRed,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              AppStringsCatalog07.hotlineEmergencyNumber.tr(
                                context,
                              ),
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
                              AppStringsCatalog07.callingHotlineMsg.tr(context),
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
                            AppStringsCatalog07.instantCall.tr(context),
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
}
