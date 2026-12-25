import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/localization/localization_cubit.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';

import '../cubit/auth_cubit.dart';
import '../widgets/auth_brand_logo.dart';
import '../widgets/roadik_auth_background.dart';
import '../widgets/social_auth_section.dart';
import '../widgets/signup/signup_agreement.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppBootstrapService.instance.settings;
    final accountLoginEnabled = settings.allowsAccountLogin;
    final showGoogleLogin =
        settings.isFeatureEnabled('auth_google', fallback: true) &&
        settings.integrations.googleSignIn.isAvailableForPlatform(
          isWeb: kIsWeb,
          platform: defaultTargetPlatform,
        );
    final showAppleLogin =
        settings.isFeatureEnabled('auth_apple', fallback: true) &&
        settings.integrations.appleSignIn.isAvailableForPlatform(
          isWeb: kIsWeb,
          platform: defaultTargetPlatform,
        );

    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: const Color(0xFF090A0E),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: true,
        leading: canPop
            ? IconButton(
                onPressed: () => Navigator.maybePop(context),
                tooltip: AppStringsCatalog07.back.tr(context),
                padding: EdgeInsets.zero,
                icon: Container(
                  padding: EdgeInsets.all(8.r),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141720),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF262C3A),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 16.r,
                  ),
                ),
              )
            : null,
        title: Text(
          AppStringsCatalog01.createAccount.tr(context),
          style: TextStyle(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 16.w),
            child: Center(
              child: InkWell(
                onTap: () {
                  final currentLang =
                      Localizations.localeOf(context).languageCode;
                  final nextLang = currentLang == 'ar' ? 'en' : 'ar';
                  try {
                    context.read<LocalizationCubit>().changeLanguage(nextLang);
                  } catch (_) {}
                },
                borderRadius: BorderRadius.circular(20.r),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141720),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: const Color(0xFF262C3A),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.language_rounded,
                        size: 14.r,
                        color: AppColors.secondary,
                      ),
                      SizedBox(width: 5.w),
                      Text(
                        Localizations.localeOf(context)
                                    .languageCode ==
                                'ar'
                            ? 'English'
                            : 'العربية',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: RoadikAuthBackground(
        child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 420.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: 12.h),

                      // Official Roadik Brand Logo
                      const Center(
                        child: AuthBrandLogo(size: 52),
                      ),
                      SizedBox(height: 22.h),
                      // Main Card
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 24.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF13161F),
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: const Color(0xFF232836),
                            width: 1.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.35),
                              blurRadius: 18,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              AppStringsCatalog09.startAccountAsCustomer.tr(context),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            AppSizes.h(20),
                            if (accountLoginEnabled) ...[
                              ElevatedButton(
                                onPressed: () => Navigator.pushReplacementNamed(
                                  context,
                                  AppRoutes.login,
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.secondary,
                                  foregroundColor: Colors.black,
                                  minimumSize: Size(double.infinity, 48.h),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
                                ),
                                child: Text(
                                  AppStringsCatalog09.continueWithEmail.tr(context),
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              AppSizes.h(16),
                              SocialAuthSection(
                                isLogin: false,
                                showGoogle: showGoogleLogin,
                                showApple: showAppleLogin,
                                onGoogleTap: () => context
                                    .read<AuthCubit>()
                                    .signInWithGoogle(),
                                onAppleTap: () => context
                                    .read<AuthCubit>()
                                    .signInWithApple(),
                              ),
                            ] else ...[
                              Text(
                                AppStringsCatalog09.accountCreationUnavailable.tr(context),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: const Color(0xFF8E95A5),
                                  fontSize: 13.sp,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      AppSizes.h(20),

                      // Terms and Privacy policy agreement
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.0),
                        child: SignupAgreement(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
    );
  }
}
