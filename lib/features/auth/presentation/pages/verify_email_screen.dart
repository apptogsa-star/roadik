import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/features/chat/presentation/lead_contact_coordinator.dart';
import 'package:roadik/features/reels/presentation/reel_social_coordinator.dart';
import 'package:roadik/features/explore/presentation/business_follow_coordinator.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../../domain/entities/auth_challenge.dart';
import '../widgets/roadik_auth_background.dart';
import '../widgets/otp_verification_entry.dart';
import '../widgets/otp_verification_sections.dart';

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

  void _handleOtpState(BuildContext context, AuthState state) {
    if (state is Authenticated) {
      final pendingReel = ReelSocialCoordinator.instance.pendingReelSlug;
      final pendingBusiness =
          BusinessFollowCoordinator.instance.pendingBusinessSlug;
      Navigator.pushNamedAndRemoveUntil(
        context,
        pendingBusiness == null ? AppRoutes.main : AppRoutes.sellerProfile,
        (route) => false,
        arguments: pendingBusiness != null
            ? {'business_slug': pendingBusiness, 'is_demo': false}
            : pendingReel == null
            ? null
            : {'initialIndex': 3, 'initialReelSlug': pendingReel},
      );
      final hasPendingLeadAction =
          LeadContactCoordinator.instance.hasPendingAction;
      LeadContactCoordinator.instance.resumePendingActionAfterLogin();
      if (!hasPendingLeadAction) {
        context.read<AuthCubit>().fcmService.openPendingNotification();
      }
    } else if (state is AuthOtpResent) {
      _startTimer(120);
      AppToast.showSuccess(
        context,
        AppStringsCatalog09.resendOtpSuccess.tr(context),
      );
    } else if (state is AuthError) {
      AppToast.showError(context, state.message.tr(context));
      if (state.retryAfterSeconds != null) {
        _startTimer(state.retryAfterSeconds!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Ultra-luxury Dark Pinput Themes
    final defaultPinTheme = PinTheme(
      width: 48.w,
      height: 56.h,
      textStyle: TextStyle(
        fontSize: 22.sp,
        color: Theme.of(context).colorScheme.primary,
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
        border: Border.all(color: Theme.of(context).colorScheme.primary, width: 2.0),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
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
                  children: [
                    const OtpVerificationHeader(),
                    OtpVerificationIntro(challenge: widget.challenge),
                    OtpVerificationRecipient(challenge: widget.challenge),
                    OtpVerificationEntry(
                      controller: _otpController,
                      focusNode: _otpFocusNode,
                      formKey: _formKey,
                      defaultPinTheme: defaultPinTheme,
                      focusedPinTheme: focusedPinTheme,
                      submittedPinTheme: submittedPinTheme,
                      errorPinTheme: errorPinTheme,
                      canResend: _canResend,
                      minutes: minutes,
                      seconds: seconds,
                      onVerify: _onVerify,
                      onResend: _onResend,
                      onStateChanged: _handleOtpState,
                    ),
                    const OtpVerificationFooter(),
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
