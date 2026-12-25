import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import '../../../../core/utils/app_assets.dart';
import '../../../../core/utils/app_strings.dart';

class SocialAuthSection extends StatelessWidget {
  final bool isLogin;
  final bool showGoogle;
  final bool showApple;
  final bool isLoading;
  final VoidCallback? onGoogleTap;
  final VoidCallback? onAppleTap;

  const SocialAuthSection({
    super.key,
    required this.isLogin,
    this.showGoogle = true,
    this.showApple = false,
    this.isLoading = false,
    this.onGoogleTap,
    this.onAppleTap,
  });

  @override
  Widget build(BuildContext context) {
    final renderGoogle = showGoogle && onGoogleTap != null;
    final renderApple = showApple && onAppleTap != null;
    if (!renderGoogle && !renderApple) {
      return const SizedBox.shrink();
    }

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
        if (renderApple) ...[
          InkWell(
            onTap: isLoading ? null : onAppleTap,
            borderRadius: BorderRadius.circular(14.r),
            child: Container(
              width: double.infinity,
              height: 48.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.9),
                  width: 1.0,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.apple, color: Colors.black, size: 22.r),
                  SizedBox(width: 8.w),
                  Flexible(
                    child: Text(
                      AppStringsCatalog11.continueWithApple.tr(context),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (renderGoogle) SizedBox(height: 12.h),
        ],
        if (renderGoogle)
          InkWell(
            onTap: isLoading ? null : onGoogleTap,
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
                      (isLogin
                              ? AppStringsCatalog05.loginWithGoogle
                              : AppStringsCatalog05.registerWithGoogle)
                          .tr(context),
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
