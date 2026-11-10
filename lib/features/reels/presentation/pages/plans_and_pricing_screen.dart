import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import '../widgets/roadik_top_header.dart';
import 'create_business_profile_screen.dart';

class PlansAndPricingScreen extends StatefulWidget {
  const PlansAndPricingScreen({super.key});

  @override
  State<PlansAndPricingScreen> createState() => _PlansAndPricingScreenState();
}

class _PlansAndPricingScreenState extends State<PlansAndPricingScreen> {
  int _selectedTab = 0; // 0: أفراد (Personal), 1: تجاري (Business)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0E12),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Bar
            const RoadikTopHeader(showBack: true),

            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                children: [
                  // Breadcrumb Navigation
                  Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.maybePop(context),
                          child: Text(
                            'الخطة والحدود',
                            style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 6.w),
                          child: Icon(Icons.chevron_left_rounded, color: Colors.grey, size: 16.sp),
                        ),
                        Text(
                          'الخطط والأسعار',
                          style: TextStyle(color: Colors.white70, fontSize: 12.sp, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12.h),

                  // Title & Subtitle (Screenshot 3)
                  Text(
                    'الخطط والأسعار',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'باقات اشتراك لإعلانات الخدمات وظهور النشاط التجاري.',
                    style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Aboud Yasser • توثيق النشاط التجاري',
                    style: TextStyle(color: Colors.grey, fontSize: 11.5.sp, fontWeight: FontWeight.w500),
                  ),
                  SizedBox(height: 16.h),

                  // Business Profile Upsell Banner Card
                  Container(
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E2129), Color(0xFF161922)],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: const Color(0xFF2E3547), width: 1.0),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(8.r),
                              decoration: BoxDecoration(
                                color: AppColors.roadikYellow.withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.storefront_rounded,
                                color: AppColors.roadikYellow,
                                size: 24.sp,
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Text(
                                'هل تحتاج إلى باقات معارض سيارات أو خدمات؟',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.5.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          'أنشئ ملفًا تجاريًا لفتح باقات وخصائص احترافية متقدمة لشركتك أو معرضك.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11.5.sp,
                            height: 1.4,
                          ),
                        ),
                        SizedBox(height: 14.h),
                        SizedBox(
                          width: double.infinity,
                          height: 40.h,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.roadikRed,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                              elevation: 0,
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const CreateBusinessProfileScreen()),
                              );
                            },
                            child: Text(
                              'إنشاء الملف التجاري',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // Plans Selector Tabs
                  Container(
                    padding: EdgeInsets.all(4.r),
                    decoration: BoxDecoration(
                      color: const Color(0xFF14171E),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: const Color(0xFF262C3A)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedTab = 0),
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 8.h),
                              decoration: BoxDecoration(
                                color: _selectedTab == 0 ? AppColors.roadikYellow : Colors.transparent,
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Text(
                                'حساب أفراد',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _selectedTab == 0 ? Colors.black : Colors.white70,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12.5.sp,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedTab = 1),
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 8.h),
                              decoration: BoxDecoration(
                                color: _selectedTab == 1 ? AppColors.roadikYellow : Colors.transparent,
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Text(
                                'حساب تجاري',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _selectedTab == 1 ? Colors.black : Colors.white70,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12.5.sp,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 18.h),

                  // Active Plan Card: إعلان مجاني
                  Container(
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: const Color(0xFF14171E),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: const Color(0xFF262C3A)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                              decoration: BoxDecoration(
                                color: const Color(0xFF143826),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Text(
                                'خطتك الحالية',
                                style: TextStyle(color: const Color(0xFF4ADE80), fontSize: 11.sp, fontWeight: FontWeight.bold),
                              ),
                            ),
                            Text(
                              'مجاني',
                              style: TextStyle(color: AppColors.roadikYellow, fontSize: 18.sp, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          'باقة الانطلاق للأفراد',
                          style: TextStyle(color: Colors.white, fontSize: 15.sp, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          'تتيح لك نشر إعلان سيارة أو ريلز والتواصل المباشر مع المهتمين.',
                          style: TextStyle(color: Colors.grey, fontSize: 11.5.sp),
                        ),
                        const Divider(color: Color(0xFF262C3A), height: 24),
                        _buildFeatureRow('حتى 1 إعلان نشط مجاني للأبد'),
                        _buildFeatureRow('حتى 10 صورة عالية الدقة لكل إعلان'),
                        _buildFeatureRow('ظهور في نتائج البحث العامة'),
                      ],
                    ),
                  ),
                  SizedBox(height: 14.h),

                  // Empty Notice matching goroadik.com: "لا توجد باقات متاحة لحسابك بعد. يُرجى المحاولة لاحقًا."
                  Container(
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10131A),
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline_rounded, color: Colors.grey, size: 20.sp),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Text(
                            'لا توجد باقات مدفوعة إضافية متاحة لحسابك حالياً. يُرجى المحاولة لاحقًا أو إنشاء ملف تجاري.',
                            style: TextStyle(color: Colors.grey, fontSize: 11.5.sp, height: 1.35),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureRow(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        children: [
          Icon(Icons.check_circle_rounded, color: const Color(0xFF10B981), size: 16.sp),
          SizedBox(width: 8.w),
          Text(text, style: TextStyle(color: Colors.white70, fontSize: 12.sp)),
        ],
      ),
    );
  }
}
