import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_sizes.dart';

import '../widgets/auth_brand_logo.dart';
import '../widgets/roadik_auth_background.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accountLoginEnabled =
        AppBootstrapService.instance.settings.allowsAccountLogin;

    return Scaffold(
      backgroundColor: const Color(0xFF090A0E),
      body: RoadikAuthBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              children: [
                AppSizes.h(32),
                const AuthBrandLogo(size: 46),
                AppSizes.h(22),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: 22.w,
                    vertical: 26.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141720),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: const Color(0xFF262C3A)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'ابدأ حسابك كعميل',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      AppSizes.h(12),
                      Text(
                        'استخدم بريدك الإلكتروني أو رقم هاتفك لاستلام رمز التحقق. بعد التحقق، يُنشأ حسابك أو تُفتح جلستك الحالية مباشرة.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: const Color(0xFF9AA2B1),
                          fontSize: 13.sp,
                          height: 1.6,
                        ),
                      ),
                      AppSizes.h(12),
                      Text(
                        'إذا اخترت تقديم الخدمات، تُستكمل بيانات مزوّد الخدمة في خطوات لاحقة.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: const Color(0xFF9AA2B1),
                          fontSize: 12.sp,
                          height: 1.5,
                        ),
                      ),
                      AppSizes.h(24),
                      if (accountLoginEnabled)
                        ElevatedButton(
                          onPressed: () => Navigator.pushReplacementNamed(
                            context,
                            AppRoutes.login,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.roadikYellow,
                            foregroundColor: const Color(0xFF0F1115),
                            minimumSize: Size(double.infinity, 50.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                          ),
                          child: Text(
                            'المتابعة بالبريد أو الهاتف',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      else
                        Text(
                          'إنشاء الحساب غير متاح حاليًا.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: const Color(0xFF9AA2B1),
                            fontSize: 13.sp,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
