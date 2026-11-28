import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';

class SignupAgreement extends StatelessWidget {
  const SignupAgreement({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text.rich(
        TextSpan(
          text: AppStringsCatalog10.byContinuingYouAgreeTo.tr(context),
          style: TextStyle(
            color: const Color(0xFF8E95A5),
            fontSize: 11.5.sp,
            height: 1.5,
          ),
          children: [
            const TextSpan(text: ' '),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: GestureDetector(
                onTap: () => Navigator.pushNamed(context, AppRoutes.termsOfUse),
                child: Text(
                  AppStringsCatalog02.termsOfUse.tr(context),
                  style: TextStyle(
                    color: AppColors.roadikYellow,
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.roadikYellow,
                  ),
                ),
              ),
            ),
            TextSpan(
              text: ' ${AppStringsCatalog02.and.tr(context)} ',
              style: TextStyle(
                color: const Color(0xFF8E95A5),
                fontSize: 11.5.sp,
              ),
            ),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: GestureDetector(
                onTap: () => Navigator.pushNamed(context, AppRoutes.privacyPolicy),
                child: Text(
                  AppStringsCatalog01.privacyPolicy.tr(context),
                  style: TextStyle(
                    color: AppColors.roadikYellow,
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.roadikYellow,
                  ),
                ),
              ),
            ),
            TextSpan(
              text: ' ${AppStringsCatalog10.ofRoadik.tr(context)}',
              style: TextStyle(
                color: const Color(0xFF8E95A5),
                fontSize: 11.5.sp,
              ),
            ),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
