import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/features/chat/presentation/lead_contact_coordinator.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../../data/models/auth_challenge.dart';
import '../widgets/roadik_auth_background.dart';

class VerifyOtpScreen extends StatefulWidget {
  final AuthChallenge challenge;

  const VerifyOtpScreen({super.key, required this.challenge});

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final TextEditingController _otpController = TextEditingController();
  final FocusNode _otpFocusNode = FocusNode();
  final _formKey = GlobalKey<FormState>();

  Timer? _timer;
  int _timerCountdown = 120; // 2 minutes countdown
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startTimer(120);
  }

  void _startTimer([int seconds = 120]) {
    setState(() {
      _timerCountdown = seconds;
      _canResend = false;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_timerCountdown > 0) {
        setState(() {
          _timerCountdown--;
        });
      } else {
        setState(() {
          _canResend = true;
        });
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  void _onVerify() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().verifyOtp(
        widget.challenge,
        _otpController.text.trim(),
      );
    }
  }

  void _onResend() {
    if (!_canResend) return;
    context.read<AuthCubit>().resendOtp(widget.challenge);
  }

  @override
  Widget build(BuildContext context) {
    // Ultra-luxury Dark Pinput Themes
    final defaultPinTheme = PinTheme(
      width: 48.w,
      height: 56.h,
      textStyle: TextStyle(
        fontSize: 22.sp,
        color: AppColors.roadikYellow,
        fontWeight: FontWeight.bold,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF141720),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFF262C3A), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(color: AppColors.roadikYellow, width: 2.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.roadikYellow.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(
          color: AppColors.roadikYellow.withValues(alpha: 0.7),
          width: 1.5,
        ),
      ),
    );

    final errorPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(color: AppColors.roadikRed, width: 1.5),
      ),
    );

    final String minutes = (_timerCountdown ~/ 60).toString().padLeft(2, '0');
    final String seconds = (_timerCountdown % 60).toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: const Color(0xFF090A0E),
      body: RoadikAuthBackground(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            children: [
              AppSizes.h(20),

              // Top Bar with Back Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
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
                        Icons.arrow_forward_ios_rounded,
                        color: Colors.white,
                        size: 16.r,
                      ),
                    ),
                  ),
                  Text(
                    'تأكيد الحساب',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 44.w), // Balance spacer
                ],
              ),
              AppSizes.h(24),

              // Shield Check / Security Emblem
              Container(
                width: 82.r,
                height: 82.r,
                decoration: BoxDecoration(
                  color: const Color(0xFF141720),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.roadikYellow.withValues(alpha: 0.6),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.roadikYellow.withValues(alpha: 0.22),
                      blurRadius: 22,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    widget.challenge.isEmail
                        ? Icons.mark_email_read_outlined
                        : Icons.chat_outlined,
                    color: AppColors.roadikYellow,
                    size: 38.r,
                  ),
                ),
              ),
              AppSizes.h(20),

              // Title
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'تأكيد رمز ',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'التحقق',
                    style: TextStyle(
                      color: AppColors.roadikYellow,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              AppSizes.h(8),
              Text(
                'أدخل الرمز المكون من 6 أرقام المرسل إلى:',
                style: TextStyle(
                  fontSize: 12.5.sp,
                  color: const Color(0xFF8E95A5),
                ),
                textAlign: TextAlign.center,
              ),
              AppSizes.h(10),

              // Recipient Target Badge (with quick edit option)
              InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: BorderRadius.circular(20.r),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 6.h,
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
                        widget.challenge.isEmail
                            ? Icons.verified_user_outlined
                            : Icons.chat_outlined,
                        color: AppColors.roadikYellow,
                        size: 15.r,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        widget.challenge.label,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Icon(
                        Icons.edit_outlined,
                        color: const Color(0xFF8E95A5),
                        size: 14.r,
                      ),
                    ],
                  ),
                ),
              ),
              AppSizes.h(28),

              // Glass Card with OTP Input
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 26.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF141720),
                  borderRadius: BorderRadius.circular(22.r),
                  border: Border.all(
                    color: const Color(0xFF262C3A),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.5),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: BlocConsumer<AuthCubit, AuthState>(
                  listener: (context, state) {
                    if (state is Authenticated) {
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        AppRoutes.main,
                        (route) => false,
                      );
                      final hasPendingLeadAction =
                          LeadContactCoordinator.instance.hasPendingAction;
                      LeadContactCoordinator.instance
                          .resumePendingActionAfterLogin();
                      if (!hasPendingLeadAction) {
                        context
                            .read<AuthCubit>()
                            .fcmService
                            .openPendingNotification();
                      }
                    } else if (state is AuthOtpResent) {
                      _startTimer(120);
                      AppToast.showSuccess(
                        context,
                        'تمت إعادة إرسال رمز التحقق بنجاح',
                      );
                    } else if (state is AuthError) {
                      AppToast.showError(context, state.message.tr(context));
                      if (state.message.contains('الانتظار') ||
                          state.message.contains('wait')) {
                        _startTimer(60);
                      }
                    }
                  },
                  builder: (context, state) {
                    final isLoading = state is AuthLoading;

                    return Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 6-digit Pinput
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Pinput(
                              length: 6,
                              controller: _otpController,
                              focusNode: _otpFocusNode,
                              autofocus: true,
                              defaultPinTheme: defaultPinTheme,
                              focusedPinTheme: focusedPinTheme,
                              submittedPinTheme: submittedPinTheme,
                              errorPinTheme: errorPinTheme,
                              enableSuggestions: false,
                              autofillHints: null,
                              validator: (s) {
                                if (s == null || s.length < 6) {
                                  return AppStrings.incompleteCode.tr(context);
                                }
                                return null;
                              },
                              onCompleted: (_) => _onVerify(),
                            ),
                          ),
                          AppSizes.h(28),

                          // Verify Button
                          ElevatedButton(
                            onPressed: isLoading ? null : _onVerify,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.roadikYellow,
                              foregroundColor: const Color(0xFF0F1115),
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
                                        Color(0xFF0F1115),
                                      ),
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'تأكيد الرمز والمتابعة',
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

                          // Resend OTP Section
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                AppStrings.didNotReceiveCode.tr(context),
                                style: TextStyle(
                                  color: const Color(0xFF8E95A5),
                                  fontSize: 12.5.sp,
                                ),
                              ),
                              SizedBox(width: 4.w),
                              if (_canResend)
                                TextButton.icon(
                                  onPressed: _onResend,
                                  icon: Icon(
                                    Icons.refresh_rounded,
                                    size: 15.r,
                                    color: AppColors.roadikYellow,
                                  ),
                                  label: Text(
                                    AppStrings.resendCode.tr(context),
                                    style: TextStyle(
                                      color: AppColors.roadikYellow,
                                      fontSize: 12.5.sp,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                      decorationColor: AppColors.roadikYellow,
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
                                    children: [
                                      Icon(
                                        Icons.timer_outlined,
                                        color: AppColors.roadikYellow,
                                        size: 14.r,
                                      ),
                                      SizedBox(width: 4.w),
                                      Text(
                                        '$minutes:$seconds',
                                        style: TextStyle(
                                          color: AppColors.roadikYellow,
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

              AppSizes.h(24),

              // Return to login
              TextButton.icon(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.login,
                  (route) => false,
                ),
                icon: Icon(
                  Icons.arrow_back_rounded,
                  color: const Color(0xFF8E95A5),
                  size: 16.r,
                ),
                label: Text(
                  'العودة إلى شاشة تسجيل الدخول',
                  style: TextStyle(
                    color: const Color(0xFF8E95A5),
                    fontSize: 12.5.sp,
                  ),
                ),
              ),
              AppSizes.h(32),
            ],
          ),
        ),
      ),
    );
  }
}
