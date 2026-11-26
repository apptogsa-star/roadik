import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_colors.dart';
import '../widgets/roadik_top_header.dart';
import 'payment_history_screen.dart';
import 'plans_and_pricing_screen.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';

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
                    AppStrings.planAndLimits.tr(context),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    isBusiness
                        ? AppStrings.businessSubscriptionPlansDesc.tr(context)
                        : AppStrings.upgradeVehicleLimitsDesc.tr(context),
                    style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                  ),
                  SizedBox(height: 12.h),

                  // User Identifier Row (Screenshots 1, 2)
                  Text(
                    isBusiness
                        ? AppStrings.businessVerificationSubtitle.tr(context)
                        : AppStrings.personalAccountSubtitle.tr(context),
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
                              AppStrings.boostSpaces.tr(context),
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
                                  AppStrings.myAds.tr(context),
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
                          AppStrings.boostSpacesCount.tr(context),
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
                          AppStrings.includedPackage.tr(context),
                          style: TextStyle(color: Colors.grey, fontSize: 11.5.sp),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          isBusiness ? AppStrings.includedBusinessPlan.tr(context) : AppStrings.freeAd.tr(context),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          AppStrings.freeForever.tr(context),
                          style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          AppStrings.limitsExplanation.tr(context),
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 11.5.sp,
                            height: 1.4,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          isBusiness ? AppStrings.renewsOnDec2.tr(context) : AppStrings.renewsOnNov17.tr(context),
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Divider(color: Color(0xFF262C3A), height: 24),
                        // Benefits
                        if (isBusiness) ...[
                          _buildCheckBenefit(AppStrings.advancedBusinessDashboard.tr(context)),
                          SizedBox(height: 8.h),
                          _buildCheckBenefit(AppStrings.unlimitedActiveAds.tr(context)),
                          SizedBox(height: 8.h),
                          _buildCheckBenefit(AppStrings.upToTenPhotosPerAd.tr(context)),
                          SizedBox(height: 8.h),
                          _buildCheckBenefit(AppStrings.viewAdAnalytics.tr(context)),
                        ] else ...[
                          _buildCheckBenefit(AppStrings.upToOneActiveAd.tr(context)),
                          SizedBox(height: 8.h),
                          _buildCheckBenefit(AppStrings.upToTenPhotosPerAd.tr(context)),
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
                          isBusiness ? AppStrings.activeAdsServices.tr(context) : AppStrings.activeAdsVehicles.tr(context),
                          style: TextStyle(color: Colors.white70, fontSize: 12.5.sp),
                        ),
                        Text(
                          isBusiness ? AppStrings.zeroUnlimited.tr(context) : '0 / 1',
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
                              AppStrings.photosPerAd.tr(context),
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
                          AppStrings.photosPerAdLimitDesc.tr(context),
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
                                AppStrings.advancedDashboard.tr(context),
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
                        AppStrings.recentPayments.tr(context),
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
                            AppStrings.all.tr(context),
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

                  // Bottom 2 Action Buttons
                  Row(
                    children: [
                      // Button 1: سجل المدفوعات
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
                              AppStrings.paymentHistory.tr(context),
                              style: TextStyle(fontSize: 11.5.sp, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),

                      // Button 2: عرض الخطط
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
                              AppStrings.viewPlans.tr(context),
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
