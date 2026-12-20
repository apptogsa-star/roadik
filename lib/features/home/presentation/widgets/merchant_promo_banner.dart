import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/utils/app_colors.dart';

class MerchantPromoBanner extends StatelessWidget {
  const MerchantPromoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final activeCol = isDark ? AppColors.roadikYellow : c.primary;
    final activeFg = isDark ? Colors.black : Colors.white;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Column(
        children: [
          // Hero Promo Card (Screenshot 2 Batch 1)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 22.h),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color: c.border, width: 1.0),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? [const Color(0xFF1B212D), const Color(0xFF0F1218)]
                    : [Colors.white, const Color(0xFFF7F8FA)],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                // Text Description
                Text(
                  'منصه واحده تجمع كل مايخص السيارات .. عرض ريلز حقيقيه بالاعمال ، عرض اماكن النشاط التجاري علي الخريطة ، وتواصل مباشر مع العملاء ، وعملاء حقيقيين يبحثون عن الخدمه المقدمه',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 18.h),

                // Primary CTA Button: ابدأ نشاطك التجاري
                SizedBox(
                  width: double.infinity,
                  height: 46.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: activeCol,
                      foregroundColor: activeFg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      elevation: 2,
                    ),
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.createBusinessProfile,
                      );
                    },
                    child: Text(
                      'ابدأ نشاطك التجاري',
                      style: TextStyle(
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.bold,
                        color: activeFg,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),

          // 3 Feature Cards with Numbered Badges
          _buildNumberedCard(
            c: c,
            activeCol: activeCol,
            activeFg: activeFg,
            number: '1',
            title: 'زوّد ظهور نشاطك',
            description:
                'اعرض خدماتك ومنتجاتك وموقعك للعملاء الذين يبحثون عن حلول لاحتياجات مركباتهم.',
          ),
          SizedBox(height: 12.h),

          _buildNumberedCard(
            c: c,
            activeCol: activeCol,
            activeFg: activeFg,
            number: '2',
            title: 'اعرض شغلك بطريقة أفضل',
            description:
                'شارك الريلز والصور والعروض لتعرّف العملاء على خدماتك وجودة شغلك قبل التواصل.',
          ),
          SizedBox(height: 12.h),

          _buildNumberedCard(
            c: c,
            activeCol: activeCol,
            activeFg: activeFg,
            number: '3',
            title: 'تواصل مع عملاء جدد',
            description:
                'استقبل استفسارات العملاء وتواصل معهم مباشرة عبر الهاتف أو واتساب أو طلبات التواصل.',
          ),
        ],
      ),
    );
  }

  Widget _buildNumberedCard({
    required RoadikThemeColors c,
    required Color activeCol,
    required Color activeFg,
    required String number,
    required String title,
    required String description,
  }) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: c.border, width: 1.0),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: c.textPrimary,
                  ),
                ),
                SizedBox(height: 5.h),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    color: c.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 14.w),
          // Numbered Badge Circle
          Container(
            width: 38.r,
            height: 38.r,
            decoration: BoxDecoration(
              color: activeCol,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: TextStyle(
                  color: activeFg,
                  fontWeight: FontWeight.w900,
                  fontSize: 16.sp,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
