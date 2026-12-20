import 'dart:async';
import 'package:roadik/core/sharing/presentation/map_share_readiness.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/navigation/app_navigator.dart';
import 'package:roadik/core/localization/localization_cubit.dart';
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
      if (MapShareReadiness.returnAfterLogin) {
        Navigator.of(context).popUntil((route) => route.settings.name == '/share-location' || route.isFirst);
        return;
      }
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
        final resumedDeepLink =
            pendingBusiness == null &&
            pendingReel == null &&
            AppNavigator.consumePendingDeepLinkAfterLogin();
        if (!resumedDeepLink) {
          context.read<AuthCubit>().fcmService.openPendingNotification();
        }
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
    // Ultra-luxury Flat Dark Pinput Themes (No excessive glow)
    final defaultPinTheme = PinTheme(
      width: 48.w,
      height: 56.h,
      textStyle: TextStyle(
        fontSize: 22.sp,
        color: AppColors.secondary,
        fontWeight: FontWeight.bold,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF141720),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFF262C3A), width: 1.2),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(color: AppColors.secondary, width: 2.0),
      ),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(
          color: AppColors.secondary.withValues(alpha: 0.7),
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
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: const Color(0xFF090A0E),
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
          AppStringsCatalog09.confirmAccount.tr(context),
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
                        Localizations.localeOf(context).languageCode == 'ar'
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
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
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
