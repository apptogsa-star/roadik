import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/auth/domain/entities/auth_challenge.dart';
import 'package:roadik/features/auth/presentation/widgets/auth_brand_logo.dart';

class OtpVerificationHeader extends StatelessWidget {
  const OtpVerificationHeader({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      AppSizes.h(6),
      const AuthBrandLogo(size: 44),
      AppSizes.h(16),
    ],
  );
}

class OtpVerificationIntro extends StatelessWidget {
  const OtpVerificationIntro({super.key, required this.challenge});

  final AuthChallenge challenge;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: 80.r,
        height: 80.r,
        decoration: BoxDecoration(
          color: const Color(0xFF141720),
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.secondary.withValues(alpha: 0.5),
            width: 1.5,
          ),
        ),
        child: Center(
          child: Icon(
            challenge.isEmail
                ? Icons.mark_email_read_outlined
                : Icons.chat_outlined,
            color: AppColors.secondary,
            size: 36.r,
          ),
        ),
      ),
      AppSizes.h(20),
      Text(
        AppStringsCatalog09.confirmVerificationCode.tr(context),
        style: TextStyle(
          color: Colors.white,
          fontSize: 20.sp,
          fontWeight: FontWeight.bold,
        ),
        textAlign: TextAlign.center,
      ),
      AppSizes.h(8),
      Text(
        AppStringsCatalog09.enter6DigitCodeSentTo.tr(context),
        style: TextStyle(fontSize: 12.5.sp, color: const Color(0xFF8E95A5)),
        textAlign: TextAlign.center,
      ),
      AppSizes.h(10),
    ],
  );
}

class OtpVerificationRecipient extends StatelessWidget {
  const OtpVerificationRecipient({super.key, required this.challenge});

  final AuthChallenge challenge;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      InkWell(
        onTap: () => Navigator.pop(context),
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: const Color(0xFF141720),
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: const Color(0xFF262C3A)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                challenge.isEmail
                    ? Icons.verified_user_outlined
                    : Icons.chat_outlined,
                color: AppColors.secondary,
                size: 15.r,
              ),
              SizedBox(width: 8.w),
              Text(
                challenge.label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 8.w),
              Icon(Icons.edit_outlined, color: Color(0xFF8E95A5), size: 14.r),
            ],
          ),
        ),
      ),
      AppSizes.h(28),
    ],
  );
}

class OtpVerificationFooter extends StatelessWidget {
  const OtpVerificationFooter({super.key});

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: () => Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    ),
    icon: Icon(
      Directionality.of(context) == TextDirection.rtl
          ? Icons.arrow_forward_rounded
          : Icons.arrow_back_rounded,
      color: const Color(0xFF8E95A5),
      size: 16.r,
    ),
    label: Text(
      AppStringsCatalog09.returnToLogin.tr(context),
      style: TextStyle(color: const Color(0xFF8E95A5), fontSize: 12.5.sp),
    ),
  );
}
