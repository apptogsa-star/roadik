import 'package:flutter/material.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'auth_brand_logo.dart';
import 'roadik_auth_background.dart';

class AuthLayout extends StatelessWidget {
  final Widget child;
  final String title;

  const AuthLayout({super.key, required this.child, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090A0E),
      body: RoadikAuthBackground(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            children: [
              AppSizes.h(32),
              const AuthBrandLogo(size: 46),
              AppSizes.h(22),
              Container(
                padding: EdgeInsets.all(20.r),
                decoration: BoxDecoration(
                  color: const Color(0xFF161920),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                    width: 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.16),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    AppSizes.h(20),
                    child,
                  ],
                ),
              ),
              AppSizes.h(40),
            ],
          ),
        ),
      ),
    );
  }
}
