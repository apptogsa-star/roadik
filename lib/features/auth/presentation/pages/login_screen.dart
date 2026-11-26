import 'dart:async';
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
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/features/chat/presentation/lead_contact_coordinator.dart';
import 'package:roadik/features/reels/presentation/reel_social_coordinator.dart';
import 'package:roadik/features/explore/presentation/business_follow_coordinator.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../../data/models/auth_challenge.dart';
import '../widgets/auth_brand_logo.dart';
import '../widgets/roadik_auth_background.dart';
import '../widgets/roadik_auth_field.dart';
import '../widgets/social_auth_section.dart';
import '../widgets/signup/signup_agreement.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _identifierController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _emailOtpAvailable = true;
  bool _googleAvailable = true;
  Timer? _cooldownTimer;
  int _cooldownSeconds = 0;

  @override
  void initState() {
    super.initState();
    final settings = AppBootstrapService.instance.settings;
    // Align with goroadik.com & user requirement: Email OTP and Google only
    _emailOtpAvailable = settings.allowsAccountLogin;
    _googleAvailable = settings.isFeatureEnabled('auth_google', fallback: true);
  }

  void _startCooldown(int seconds) {
    _cooldownTimer?.cancel();
    setState(() => _cooldownSeconds = seconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      setState(() {
        _cooldownSeconds = context
            .read<AuthCubit>()
            .otpCooldownRemainingSeconds;
      });
      if (_cooldownSeconds == 0) timer.cancel();
    });
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _identifierController.dispose();
    super.dispose();
  }

  void _login() {
    if (_cooldownSeconds > 0) return;
    if (_formKey.currentState!.validate()) {
      final input = _identifierController.text.trim();
      final challenge = AuthChallenge.email(input.toLowerCase());
      context.read<AuthCubit>().requestOtp(challenge);
    }
  }

  void _onContinueAsGuest() {
    context.read<AuthCubit>().loginAsGuest();
  }

  void _hideUnavailableChannel(AuthChannel channel) {
    setState(() {
      if (channel == AuthChannel.email) {
        _emailOtpAvailable = false;
      }
      _identifierController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppBootstrapService.instance.settings;
    final showGoogleLogin =
        settings.allowsAccountLogin && _googleAvailable;
    final showOtpLogin =
        settings.allowsAccountLogin && _emailOtpAvailable;

    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: const Color(0xFF090A0E),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        leading: canPop
            ? IconButton(
                onPressed: () => Navigator.maybePop(context),
                tooltip: AppStrings.back.tr(context),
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
                        color: AppColors.roadikYellow,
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

                    // Official Roadik Brand Logo - Clean, prominent & sharp
                    const Center(
                      child: AuthBrandLogo(size: 52),
                    ),
                    SizedBox(height: 22.h),

                    // Main Auth Card (Clean modern border, zero shadow bleeding upwards)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                        vertical: 24.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF13161F),
                        borderRadius: BorderRadius.circular(22.r),
                        border: Border.all(
                          color: const Color(0xFF232836),
                          width: 1.0,
                        ),
                      ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (settings.allowsAccountLogin) ...[
                                Text(
                                  AppStrings.startOrCompleteAccount.tr(context),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 20.h),
                              ],

                      if (showOtpLogin) ...[
                        RoadikAuthField(
                          label: AppStrings.email.tr(context),
                          hintText: 'name@example.com',
                          controller: _identifierController,
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: Icon(
                            Icons.mail_outline_rounded,
                            color: AppColors.roadikYellow,
                            size: 19.r,
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return AppStrings.pleaseEnterEmail.tr(context);
                            }
                            if (!val.contains('@') || !val.contains('.')) {
                              return AppStrings.invalidEmail.tr(context);
                            }
                            return null;
                          },
                        ),
                        AppSizes.h(18),
                      ] else if (!showGoogleLogin) ...[
                        Text(
                          AppStrings.loginNotAvailable.tr(context),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: const Color(0xFF9AA2B1),
                            fontSize: 13.sp,
                          ),
                        ),
                        AppSizes.h(18),
                      ],

                      // Submit & Actions Bloc
                      BlocConsumer<AuthCubit, AuthState>(
                        listener: (context, state) {
                          if (state is Authenticated) {
                            final pendingReel =
                                ReelSocialCoordinator.instance.pendingReelSlug;
                            final pendingBusiness = BusinessFollowCoordinator
                                .instance
                                .pendingBusinessSlug;
                            Navigator.pushReplacementNamed(
                              context,
                              pendingBusiness == null
                                  ? AppRoutes.main
                                  : AppRoutes.sellerProfile,
                              arguments: pendingBusiness != null
                                  ? {
                                      'business_slug': pendingBusiness,
                                      'is_demo': false,
                                    }
                                  : pendingReel == null
                                  ? null
                                  : {
                                      'initialIndex': 3,
                                      'initialReelSlug': pendingReel,
                                    },
                            );
                            final hasPendingLeadAction = LeadContactCoordinator
                                .instance
                                .hasPendingAction;
                            LeadContactCoordinator.instance
                                .resumePendingActionAfterLogin();
                            if (!hasPendingLeadAction) {
                              context
                                  .read<AuthCubit>()
                                  .fcmService
                                  .openPendingNotification();
                            }
                          } else if (state is AuthNeedVerification) {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.verifyOtp,
                              arguments: state.challenge,
                            );
                          } else if (state is AuthOperationSuccess &&
                              state.message.contains('Guest')) {
                            Navigator.pushReplacementNamed(
                              context,
                              AppRoutes.main,
                            );
                          } else if (state is AuthError) {
                            if (state.unavailableGoogle) {
                              setState(() => _googleAvailable = false);
                            }
                            if (state.retryAfterSeconds != null) {
                              _startCooldown(state.retryAfterSeconds!);
                            }
                            if (state.unavailableChannel != null) {
                              _hideUnavailableChannel(
                                state.unavailableChannel!,
                              );
                            }
                            AppToast.showError(
                              context,
                              state.message.tr(context),
                            );
                          }
                        },
                        builder: (context, state) {
                          final isLoading = state is AuthLoading;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Primary Yellow Action Button
                              if (showOtpLogin)
                                ElevatedButton(
                                  onPressed: isLoading || _cooldownSeconds > 0
                                      ? null
                                      : _login,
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
                                          child:
                                              const CircularProgressIndicator(
                                                strokeWidth: 2.5,
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                      Color
                                                    >(Color(0xFF0F1115)),
                                              ),
                                        )
                                      : Center(
                                          child: Text(
                                            _cooldownSeconds > 0
                                                ? '${AppStrings.otpRateLimited.tr(context)} ($_cooldownSeconds)'
                                                : AppStrings.sendOtpCode.tr(
                                                    context,
                                                  ),
                                            style: TextStyle(
                                              fontSize: 14.5.sp,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 0.2,
                                            ),
                                          ),
                                        ),
                                ),
                              AppSizes.h(12),

                              // Continue as Guest Button
                              OutlinedButton.icon(
                                onPressed: isLoading
                                    ? null
                                    : _onContinueAsGuest,
                                icon: Icon(
                                  Icons.explore_outlined,
                                  color: AppColors.roadikYellow,
                                  size: 18.r,
                                ),
                                label: Text(
                                  AppStrings.continueAsGuest.tr(context),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.5.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: Size(double.infinity, 46.h),
                                  side: BorderSide(
                                    color: const Color(0xFF262C3A),
                                    width: 1.2,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
                                  backgroundColor: const Color(0xFF0F1218),
                                ),
                              ),

                              if (showGoogleLogin) ...[
                                AppSizes.h(16),
                                SocialAuthSection(
                                  isLogin: true,
                                  onGoogleTap: () => context
                                      .read<AuthCubit>()
                                      .signInWithGoogle(),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

                      AppSizes.h(16),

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
