import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';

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
                                    'طوارئ الطريق السريعة (24/7)',
                                    style: context.text.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14.5.sp,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    'اختر الخدمة الفورية لتوجيه أقرب فريق لموقعك',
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
                    title: 'طلب وقود طوارئ',
                    subtitle: 'توصيل بنزين 92 أو 95 حتى موقعك فوراً',
                    badgeText: 'أسرع استجابة',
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
                    title: 'طلب ونش إنقاذ',
                    subtitle: 'سحب آمن لسيارتك لأقرب ورشة أو مركز صيانة',
                    badgeText: 'متاح 24 ساعة',
                    badgeColor: AppColors.roadikYellow,
                    isDark: isDark,
                    onTap: () {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'جاري تحديد موقعك وتوجيه أقرب ونش إنقاذ...',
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
                    title: 'شحن أو تبديل بطارية',
                    subtitle: 'وصلة شحن سريعة أو بطارية جديدة بضمان معتمد',
                    badgeText: 'فحص فوري',
                    badgeColor: Colors.green,
                    isDark: isDark,
                    onTap: () {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('جاري إرسال فني فحص وشحن البطارية...'),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 10.h),

                  // 4. إصلاح وتغيير إطارات
                  _buildQuickActionTile(
                    context,
                    icon: Icons.tire_repair_rounded,
                    iconBg: Colors.orange,
                    iconColor: Colors.white,
                    title: 'إصلاح وتغيير إطارات',
                    subtitle: 'تركيب الاستبن أو إصلاح ونفخ في مكانك',
                    badgeText: 'خدمة سريعة',
                    badgeColor: Colors.orange,
                    isDark: isDark,
                    onTap: () {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('جاري إرسال فني إصلاح الإطارات...'),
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
                              'طوارئ الخط الساخن: 19888',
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
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'جاري الاتصال بخط الطوارئ المباشر...',
                                ),
                              ),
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
                            'اتصال فوري',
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
    showDialog(
      context: context,
      builder: (ctx) {
        String fuelType = 'بنزين 92';
        int liters = 10;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),
              title: Row(
                children: [
                  const Icon(
                    Icons.local_gas_station_rounded,
                    color: AppColors.roadikYellow,
                  ),
                  SizedBox(width: 8.w),
                  const Text('طلب وقود طوارئ'),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('اختر نوع البنزين:'),
                    SizedBox(height: 8.h),
                    Row(
                      children: ['بنزين 92', 'بنزين 95'].map((type) {
                        final isSelected = fuelType == type;
                        return Padding(
                          padding: EdgeInsets.only(left: 8.w),
                          child: ChoiceChip(
                            label: Text(type),
                            selected: isSelected,
                            selectedColor: AppColors.roadikYellow,
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.black87 : null,
                              fontWeight: FontWeight.bold,
                            ),
                            onSelected: (_) {
                              setDialogState(() => fuelType = type);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                    SizedBox(height: 14.h),
                    Text('الكمية المطلوبة: $liters لتر'),
                    Slider(
                      value: liters.toDouble(),
                      min: 5,
                      max: 30,
                      divisions: 5,
                      activeColor: AppColors.roadikRed,
                      label: '$liters لتر',
                      onChanged: (v) {
                        setDialogState(() => liters = v.round());
                      },
                    ),
                    Text(
                      'سيتم تحديد إحداثيات موقعك عبر الـ GPS وتوجيه أقرب سيارة إمداد وقود.',
                      style: TextStyle(fontSize: 10.sp, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'تم تأكيد طلب $liters لتر ($fuelType). جاري الوصول إليك...',
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.roadikRed,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('تأكيد الطلب السريع'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
