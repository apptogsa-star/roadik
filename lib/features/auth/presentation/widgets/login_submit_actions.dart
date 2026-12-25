import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:roadik/features/auth/presentation/cubit/auth_state.dart';
import 'package:roadik/features/auth/presentation/widgets/social_auth_section.dart';

class LoginSubmitActions extends StatelessWidget {
  const LoginSubmitActions({
    super.key,
    required this.showOtpLogin,
    required this.showGoogleLogin,
    this.showAppleLogin = false,
    required this.cooldownSeconds,
    required this.onLogin,
    required this.onContinueAsGuest,
    required this.onGoogleTap,
    this.onAppleTap,
    required this.onStateChanged,
  });

  final bool showOtpLogin;
  final bool showGoogleLogin;
  final bool showAppleLogin;
  final int cooldownSeconds;
  final VoidCallback onLogin;
  final VoidCallback onContinueAsGuest;
  final VoidCallback onGoogleTap;
  final VoidCallback? onAppleTap;
  final void Function(BuildContext context, AuthState state) onStateChanged;

  @override
  Widget build(BuildContext context) => BlocConsumer<AuthCubit, AuthState>(
    listener: onStateChanged,
    builder: (context, state) {
      final isLoading = state is AuthLoading;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showOtpLogin)
            ElevatedButton(
              onPressed: isLoading || cooldownSeconds > 0 ? null : onLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: Colors.black,
                minimumSize: Size(double.infinity, 50.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
                elevation: 0,
              ),
              child: isLoading
                  ? SizedBox(
                      width: 22.r,
                      height: 22.r,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.black,
                        ),
                      ),
                    )
                  : Center(
                      child: Text(
                        cooldownSeconds > 0
                            ? '${AppStringsCatalog06.otpRateLimited.tr(context)} ($cooldownSeconds)'
                            : AppStringsCatalog10.sendOtpCode.tr(context),
                        style: TextStyle(
                          fontSize: 14.5.sp,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.2,
                          color: Colors.black,
                        ),
                      ),
                    ),
            ),
          AppSizes.h(12),
          OutlinedButton.icon(
            onPressed: isLoading ? null : onContinueAsGuest,
            icon: Icon(
              Icons.explore_outlined,
              color: Theme.of(context).colorScheme.primary,
              size: 18.r,
            ),
            label: Text(
              AppStringsCatalog06.continueAsGuest.tr(context),
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: Size(double.infinity, 46.h),
              side: const BorderSide(color: Color(0xFF262C3A), width: 1.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.r),
              ),
              backgroundColor: const Color(0xFF0F1218),
            ),
          ),
          if (showGoogleLogin || showAppleLogin) ...[
            AppSizes.h(16),
            SocialAuthSection(
              isLogin: true,
              showGoogle: showGoogleLogin,
              showApple: showAppleLogin,
              isLoading: isLoading,
              onGoogleTap: onGoogleTap,
              onAppleTap: onAppleTap,
            ),
          ],
        ],
      );
    },
  );
}
