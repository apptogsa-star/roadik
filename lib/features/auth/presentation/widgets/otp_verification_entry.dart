import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:roadik/features/auth/presentation/cubit/auth_state.dart';

class OtpVerificationEntry extends StatelessWidget {
  const OtpVerificationEntry({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.formKey,
    required this.defaultPinTheme,
    required this.focusedPinTheme,
    required this.submittedPinTheme,
    required this.errorPinTheme,
    required this.canResend,
    required this.minutes,
    required this.seconds,
    required this.onVerify,
    required this.onResend,
    required this.onStateChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final GlobalKey<FormState> formKey;
  final PinTheme defaultPinTheme;
  final PinTheme focusedPinTheme;
  final PinTheme submittedPinTheme;
  final PinTheme errorPinTheme;
  final bool canResend;
  final String minutes;
  final String seconds;
  final VoidCallback onVerify;
  final VoidCallback onResend;
  final void Function(BuildContext context, AuthState state) onStateChanged;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 26.h),
        decoration: BoxDecoration(
          color: const Color(0xFF141720),
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(color: const Color(0xFF262C3A), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: onStateChanged,
          builder: (context, state) {
            final isLoading = state is AuthLoading;
            return Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Pinput(
                      length: 6,
                      controller: controller,
                      focusNode: focusNode,
                      autofocus: true,
                      defaultPinTheme: defaultPinTheme,
                      focusedPinTheme: focusedPinTheme,
                      submittedPinTheme: submittedPinTheme,
                      errorPinTheme: errorPinTheme,
                      enableSuggestions: false,
                      autofillHints: null,
                      validator: (value) => value == null || value.length < 6
                          ? AppStringsCatalog06.incompleteCode.tr(context)
                          : null,
                      onCompleted: (_) => onVerify(),
                    ),
                  ),
                  AppSizes.h(28),
                  ElevatedButton(
                    onPressed:
                        isLoading ||
                            context
                                    .read<AuthCubit>()
                                    .otpCooldownRemainingSeconds >
                                0
                        ? null
                        : onVerify,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      minimumSize: Size(double.infinity, 50.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      elevation: 2,
                    ),
                    child: isLoading
                        ? SizedBox(
                            width: 22.r,
                            height: 22.r,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                AppStringsCatalog09.confirmCodeAndContinue.tr(
                                  context,
                                ),
                                style: TextStyle(
                                  fontSize: 14.5.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Icon(
                                Icons.check_circle_outline_rounded,
                                size: 19.r,
                                color: const Color(0xFF0F1115),
                              ),
                            ],
                          ),
                  ),
                  AppSizes.h(20),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6.w,
                    runSpacing: 4.h,
                    children: [
                      Text(
                        AppStringsCatalog01.didNotReceiveCode.tr(context),
                        style: TextStyle(
                          color: const Color(0xFF8E95A5),
                          fontSize: 12.5.sp,
                        ),
                      ),
                      if (canResend)
                        TextButton.icon(
                          onPressed: onResend,
                          icon: Icon(
                            Icons.refresh_rounded,
                            size: 15.r,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          label: Text(
                            AppStringsCatalog01.resendCode.tr(context),
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontSize: 12.5.sp,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline,
                              decorationColor: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        )
                      else
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0E1118),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.timer_outlined,
                                color: Theme.of(context).colorScheme.primary,
                                size: 14.r,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                '$minutes:$seconds',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontSize: 12.5.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
      AppSizes.h(20),
    ],
  );
}
