import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import '../../../../core/utils/app_assets.dart';
import '../../../../core/utils/app_strings.dart';

class SocialAuthSection extends StatelessWidget {
  final bool isLogin;
  final VoidCallback onGoogleTap;

  const SocialAuthSection({
    super.key,
    required this.isLogin,
    required this.onGoogleTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Divider(
                color: Colors.white.withValues(alpha: 0.12),
                thickness: 1,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              child: Text(
                AppStringsCatalog10.orContinueWith.tr(context),
                style: TextStyle(
                  color: const Color(0xFF8E95A5),
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Expanded(
              child: Divider(
                color: Colors.white.withValues(alpha: 0.12),
                thickness: 1,
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        InkWell(
          onTap: onGoogleTap,
          borderRadius: BorderRadius.circular(14.r),
          child: Container(
            width: double.infinity,
            height: 48.h,
            decoration: BoxDecoration(
              color: const Color(0xFF0E1117),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: const Color(0xFF262C3A),
                width: 1.2,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  AppAssets.googleLogo,
                  width: 20.r,
                  height: 20.r,
                ),
                SizedBox(width: 10.w),
                Flexible(
                  child: Text(
                    (isLogin ? AppStringsCatalog05.loginWithGoogle : AppStringsCatalog05.registerWithGoogle).tr(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
