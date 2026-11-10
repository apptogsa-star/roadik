import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import '../widgets/roadik_top_header.dart';
import 'payment_history_screen.dart';
import 'plans_and_pricing_screen.dart';

class PlanAndLimitsScreen extends StatelessWidget {
  final bool isBusiness;

  const PlanAndLimitsScreen({
    super.key,
    this.isBusiness = true,
  });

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
                  // Screen Title & Subtitle (Screenshots 1, 2, 3)
                  Text(
                    'الخطة والحدود',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    isBusiness
                        ? 'باقات اشتراك لإعلانات الخدمات وظهور النشاط التجاري.'
                        : 'رقّ حدود الإعلانات والظهور والترويج لمركباتك الخاصة.',
                    style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                  ),
                  SizedBox(height: 12.h),

                  // User Identifier Row (Screenshots 1, 2)
                  Text(
                    isBusiness
                        ? 'Aboud Yasser • توثيق النشاط التجاري'
                        : 'aboyasser0102381 aboyasser0102381 • حساب شخصي',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 16.h),

                  // Card 1: مساحات التعزيز (Screenshots 1, 2)
                  Container(
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: const Color(0xFF14171E),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'مساحات التعزيز',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            // Red Action Button: إعلاناتي
                            GestureDetector(
                              onTap: () => Navigator.maybePop(context),
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 5.h),
                                decoration: BoxDecoration(
                                  color: AppColors.roadikRed,
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Text(
                                  'إعلاناتي',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          '0 من 3 إعلانات مُعزّزة • بقيت 3 مساحة',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        // Progress Bar (0%)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6.r),
                          child: LinearProgressIndicator(
                            value: 0.0,
                            minHeight: 6.h,
                            backgroundColor: const Color(0xFF262C3A),
                            color: AppColors.roadikYellow,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16.h),

                  // Card 2: باقة مشمولة (باقة الأعمال المضمّنة / إعلان مجاني) (Screenshots 1, 2)
                  Container(
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: const Color(0xFF14171E),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'باقة مشمولة',
                          style: TextStyle(color: Colors.grey, fontSize: 11.5.sp),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          isBusiness ? 'باقة الأعمال المضمّنة' : 'إعلان مجاني',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'مجاني للأبد',
                          style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          'تأتي هذه الحدود مع حسابك. تاريخ التجديد يعيد فقط ضبط ساعة الدورة — ولا يمنحك فتحات إعلانات جديدة. ألغِ نشر إعلان لتحرير فتحة.',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 11.5.sp,
                            height: 1.4,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          isBusiness ? 'يتجدد في 02-12-2026' : 'يتجدد في 17-11-2026',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Divider(color: Color(0xFF262C3A), height: 24),
                        // Benefits
                        if (isBusiness) ...[
                          _buildCheckBenefit('لوحة تحكم متقدمة للأعمال'),
                          SizedBox(height: 8.h),
                          _buildCheckBenefit('إعلانات نشطة غير محدودة'),
                          SizedBox(height: 8.h),
                          _buildCheckBenefit('حتى 10 صورة لكل إعلان'),
                          SizedBox(height: 8.h),
                          _buildCheckBenefit('عرض الإحصاءات على إعلاناتك'),
                        ] else ...[
                          _buildCheckBenefit('حتى 1 إعلان نشط'),
                          SizedBox(height: 8.h),
                          _buildCheckBenefit('حتى 10 صورة لكل إعلان'),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: 16.h),

                  // Card 3: الإعلانات النشطة إعلانات الخدمات (Screenshots 2 & 3)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFF14171E),
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: const Color(0xFF262C3A)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isBusiness ? 'الإعلانات النشطة إعلانات الخدمات' : 'الإعلانات النشطة إعلانات المركبات',
                          style: TextStyle(color: Colors.white70, fontSize: 12.5.sp),
                        ),
                        Text(
                          isBusiness ? '0 / غير محدود' : '0 / 1',
                          style: TextStyle(color: Colors.white, fontSize: 14.sp, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10.h),

                  // Card 4: الصور لكل إعلان (Screenshots 2 & 3)
                  Container(
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: const Color(0xFF14171E),
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: const Color(0xFF262C3A)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'الصور لكل إعلان',
                              style: TextStyle(color: Colors.white70, fontSize: 12.5.sp),
                            ),
                            Text(
                              '10',
                              style: TextStyle(color: Colors.white, fontSize: 14.sp, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          'الحد الأقصى للصور في كل إعلان منشور ضمن باقتك الحالية.',
                          style: TextStyle(color: Colors.grey, fontSize: 11.sp),
                        ),
                        if (isBusiness) ...[
                          SizedBox(height: 10.h),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
                              decoration: BoxDecoration(
                                color: const Color(0xFF3B125E),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Text(
                                'لوحة تحكم متقدمة',
                                style: TextStyle(
                                  color: const Color(0xFFC084FC),
                                  fontSize: 10.5.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // Section: المدفوعات الأخيرة (Screenshots 2 & 3)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'المدفوعات الأخيرة',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      // Red Action Button: عرض الكل (Screenshots 2 & 3)
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const PaymentHistoryScreen()),
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: AppColors.roadikRed,
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            'عرض الكل',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),

                  // Recent Payment Row Card (Screenshot 3)
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PaymentHistoryScreen()),
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.all(14.r),
                      decoration: BoxDecoration(
                        color: const Color(0xFF14171E),
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(color: const Color(0xFF262C3A)),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Boost Post',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.5.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '300.00',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.5.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '13:27 2026-09-18',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 10.5.sp,
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF381618),
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                                child: Text(
                                  'Failed',
                                  style: TextStyle(
                                    color: const Color(0xFFF87171),
                                    fontSize: 10.5.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Bottom 3 Action Buttons (Screenshot 3)
                  Row(
                    children: [
                      // Red Button 1: ريلاتي
                      Expanded(
                        child: SizedBox(
                          height: 42.h,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.roadikRed,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                              elevation: 0,
                            ),
                            onPressed: () => Navigator.maybePop(context),
                            child: Text(
                              'ريلاتي',
                              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),

                      // Red Button 2: سجل المدفوعات
                      Expanded(
                        child: SizedBox(
                          height: 42.h,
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
                                MaterialPageRoute(builder: (_) => const PaymentHistoryScreen()),
                              );
                            },
                            child: Text(
                              'سجل المدفوعات',
                              style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),

                      // Yellow Button 3: عرض الخطط
                      Expanded(
                        child: SizedBox(
                          height: 42.h,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.roadikYellow,
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                              elevation: 0,
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const PlansAndPricingScreen()),
                              );
                            },
                            child: Text(
                              'عرض الخطط',
                              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckBenefit(String text) {
    return Row(
      children: [
        Icon(Icons.check_rounded, color: const Color(0xFF10B981), size: 18.sp),
        SizedBox(width: 8.w),
        Text(
          text,
          style: TextStyle(color: Colors.white, fontSize: 12.5.sp),
        ),
      ],
    );
  }
}
