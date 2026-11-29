import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/utils/app_colors.dart';

class MerchantPromoBanner extends StatelessWidget {
  const MerchantPromoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Column(
        children: [
          // Hero Promo Card (Screenshot 2 Batch 1)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 22.h),
            decoration: BoxDecoration(
              color: const Color(0xFF14171E),
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [const Color(0xFF1B212D), const Color(0xFF0F1218)],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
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
                    color: Colors.white,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 18.h),

                // Yellow CTA Button: ابدأ نشاطك التجاري
                SizedBox(
                  width: double.infinity,
                  height: 46.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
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
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),

          // 3 Feature Cards with Yellow Numbered Badges (Screenshot 2 Batch 1)
          _buildNumberedCard(
            number: '1',
            title: 'زوّد ظهور نشاطك',
            description:
                'اعرض خدماتك ومنتجاتك وموقعك للعملاء الذين يبحثون عن حلول لاحتياجات مركباتهم.',
          ),
          SizedBox(height: 12.h),

          _buildNumberedCard(
            number: '2',
            title: 'اعرض شغلك بطريقة أفضل',
            description:
                'شارك الريلز والصور والعروض لتعرّف العملاء على خدماتك وجودة شغلك قبل التواصل.',
          ),
          SizedBox(height: 12.h),

          _buildNumberedCard(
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
    required String number,
    required String title,
    required String description,
  }) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: const Color(0xFF161922),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFF262C3A), width: 1.0),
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
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 5.h),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    color: Colors.white70,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 14.w),
          // Yellow Circle with Number
          Container(
            width: 38.r,
            height: 38.r,
            decoration: const BoxDecoration(
              color: AppColors.roadikYellow,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: TextStyle(
                  color: Colors.black,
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
