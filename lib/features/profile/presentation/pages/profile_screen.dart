import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/reels/presentation/widgets/roadik_top_header.dart';
import 'package:roadik/features/reels/presentation/pages/reel_publish_screen.dart';
import 'package:roadik/features/reels/presentation/pages/plan_and_limits_screen.dart';
import 'package:roadik/features/reels/presentation/pages/leads_screen.dart';
import 'package:roadik/features/reels/presentation/pages/business_verification_screen.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0E12),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Bar
            const RoadikTopHeader(showBack: false),

            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                children: [
                  // 1. Profile Hero Card (Screenshot 1)
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF14171E),
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(
                        color: const Color(0xFF262C3A),
                        width: 1.0,
                      ),
                    ),
                    child: Column(
                      children: [
                        // Cover Banner Area
                        Container(
                          height: 100.h,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF28281E), Color(0xFF12141A)],
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                            ),
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(17.r),
                            ),
                          ),
                        ),

                        // Overlapping Avatar & User Info
                        Transform.translate(
                          offset: Offset(0, -38.h),
                          child: Column(
                            children: [
                              // Avatar circle with letter 'A'
                              Container(
                                width: 76.r,
                                height: 76.r,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFF14171E),
                                    width: 4,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.4,
                                      ),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    'A',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 32.sp,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 10.h),

                              // User Handle (Screenshot 1)
                              Text(
                                'aboyasser0102381',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'aboyasser0102381',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13.sp,
                                ),
                              ),
                              SizedBox(height: 10.h),

                              // Plan Pill Badge
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 5.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1B202B),
                                  borderRadius: BorderRadius.circular(20.r),
                                  border: Border.all(color: Colors.white12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 8.w,
                                        vertical: 2.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF0F3B2C),
                                        borderRadius: BorderRadius.circular(
                                          6.r,
                                        ),
                                      ),
                                      child: Text(
                                        'مجاني',
                                        style: TextStyle(
                                          color: const Color(0xFF34D399),
                                          fontSize: 10.5.sp,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      'مجاني • باقة الأعمال المضمنة   0 / غير محدود',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 11.sp,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 16.h),

                              // Stats Row: [الريلات] | [عملاء محتملون جدد] | [حفظ]
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 24.w),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    _buildStatItem('0', 'الريلات'),
                                    _buildStatItem('0', 'عملاء محتملون جدد'),
                                    _buildStatItem('2', 'حفظ'),
                                  ],
                                ),
                              ),
                              SizedBox(height: 16.h),

                              // Red Action Button: إعدادات الحساب (Screenshot 1)
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 42.h,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.roadikRed,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                      ),
                                      elevation: 0,
                                    ),
                                    onPressed: () => Navigator.pushNamed(
                                      context,
                                      '/settings',
                                    ),
                                    child: Text(
                                      'إعدادات الحساب',
                                      style: TextStyle(
                                        fontSize: 13.5.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 14.h),

                  // 2. Verification Alert Banner: أكمل التوثيق (Screenshot 1 & 2)
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BusinessVerificationScreen(
                            businessType: 'مركز تلميع وبوليش',
                            businessName: 'aboyasser0102381',
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.all(14.r),
                      decoration: BoxDecoration(
                        color: const Color(0xFF241510),
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: const Color(0xFF632B12),
                          width: 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.arrow_back_rounded,
                            color: const Color(0xFFFFB27D),
                            size: 16.sp,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'أكمل التوثيق',
                                  style: TextStyle(
                                    color: const Color(0xFFFFB27D),
                                    fontSize: 13.5.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  'أكمل التوثيق ليثق المشترون بنشاطك التجاري وتفتح جميع الميزات.',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    color: const Color(0xFFFFD4B8),
                                    fontSize: 11.sp,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),

                  // 3. Ad Usage Card: استخدام الإعلانات (Screenshot 2)
                  Container(
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: const Color(0xFF14171E),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: const Color(0xFF262C3A),
                        width: 1.0,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'استخدام الإعلانات',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 11.5.sp,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          '0 / غير محدود',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 12.h),

                        // Badges Row
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 3.h,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F3B2C),
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              child: Text(
                                'مجاني',
                                style: TextStyle(
                                  color: const Color(0xFF34D399),
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              'مجاني • باقة الأعمال المضمنة',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11.5.sp,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),

                        // Red Action Button: عرض الحدود (Screenshot 2)
                        SizedBox(
                          width: double.infinity,
                          height: 40.h,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.roadikRed,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              elevation: 0,
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const PlanAndLimitsScreen(),
                                ),
                              );
                            },
                            child: Text(
                              'عرض الحدود',
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // 4. Section: إجراءات سريعة (Screenshot 2)
                  Text(
                    'إجراءات سريعة',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12.h),

                  // Item 1: نشر الريل
                  _buildQuickActionTile(
                    title: 'نشر الريل',
                    subtitle: 'مشاركة قائمة أو تحديث مع المشترين.',
                    icon: Icons.add_rounded,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ReelPublishScreen(),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 10.h),

                  // Item 2: ريلاتي
                  _buildQuickActionTile(
                    title: AppStrings.myReels.tr(context),
                    subtitle: 'قم بتحرير أو نشر أو تعزيز ما قمت بنشره بالفعل.',
                    icon: Icons.play_circle_outline_rounded,
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.myReels),
                  ),
                  SizedBox(height: 10.h),

                  // Item 3: العملاء المحتملون
                  _buildQuickActionTile(
                    title: 'العملاء المحتملون',
                    subtitle: 'الرسائل والطلبات من المشترين المهتمين.',
                    icon: Icons.assignment_outlined,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LeadsScreen()),
                      );
                    },
                  ),
                  SizedBox(height: 10.h),
                  _buildQuickActionTile(
                    title: AppStrings.myServiceRequests.tr(context),
                    subtitle: AppStrings.demoDataNotice.tr(context),
                    icon: Icons.receipt_long_outlined,
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.myServiceRequests,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  _buildQuickActionTile(
                    title: AppStrings.merchantReports.tr(context),
                    subtitle: AppStrings.last30Days.tr(context),
                    icon: Icons.query_stats_rounded,
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.merchantReports),
                  ),
                  SizedBox(height: 24.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          label,
          style: TextStyle(color: Colors.grey, fontSize: 11.sp),
        ),
      ],
    );
  }

  Widget _buildQuickActionTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: const Color(0xFF14171E),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white70, size: 22.sp),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.grey, fontSize: 11.sp),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
