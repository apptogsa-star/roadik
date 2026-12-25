import 'dart:async';
import 'package:roadik/core/sharing/presentation/map_share_readiness.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/navigation/app_navigator.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/features/chat/presentation/lead_contact_coordinator.dart';
import 'package:roadik/features/reels/presentation/reel_social_coordinator.dart';
import 'package:roadik/features/explore/presentation/business_follow_coordinator.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../../domain/entities/auth_challenge.dart';
import '../widgets/auth_brand_logo.dart';
import '../widgets/roadik_auth_background.dart';

import '../widgets/roadik_auth_field.dart';
import '../widgets/signup/signup_agreement.dart';
import '../widgets/login_app_bar.dart';
import '../widgets/login_submit_actions.dart';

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
  bool _appleAvailable = true;
  Timer? _cooldownTimer;
  int _cooldownSeconds = 0;

  @override
  void initState() {
    super.initState();
    final settings = AppBootstrapService.instance.settings;
    // Align with goroadik.com & platform guidelines: Email OTP, Google
    // (Android always when configured; iOS once `iosClientId` is provided),
    // and Sign in with Apple (iOS always; Android once `clientId` +
    // `redirectUri` Services ID config is provided).
    _emailOtpAvailable = settings.allowsAccountLogin;
    _googleAvailable =
        settings.isFeatureEnabled('auth_google', fallback: true) &&
        settings.integrations.googleSignIn.isAvailableForPlatform(
          isWeb: kIsWeb,
          platform: defaultTargetPlatform,
        );
    _appleAvailable =
        settings.isFeatureEnabled('auth_apple', fallback: true) &&
        settings.integrations.appleSignIn.isAvailableForPlatform(
          isWeb: kIsWeb,
          platform: defaultTargetPlatform,
        );
  }

  void _updateLoginState(VoidCallback update) => setState(update);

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
    AppNavigator.clearPendingDeepLinkAfterLogin();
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

  void _handleLoginState(BuildContext context, AuthState state) {
    if (state is Authenticated) {
      if (MapShareReadiness.returnAfterLogin) {
        Navigator.of(context).popUntil((route) => route.settings.name == '/share-location' || route.isFirst);
        return;
      }
      final pendingReel = ReelSocialCoordinator.instance.pendingReelSlug;
      final pendingBusiness =
          BusinessFollowCoordinator.instance.pendingBusinessSlug;
      Navigator.pushReplacementNamed(
        context,
        pendingBusiness == null ? AppRoutes.main : AppRoutes.sellerProfile,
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
    } else if (state is AuthNeedVerification) {
      Navigator.pushNamed(
        context,
        AppRoutes.verifyOtp,
        arguments: state.challenge,
      );
    } else if (state is AuthOperationSuccess &&
        state.message.contains('Guest')) {
      Navigator.pushReplacementNamed(context, AppRoutes.main);
    } else if (state is AuthError) {
      if (state.unavailableGoogle) {
        _updateLoginState(() => _googleAvailable = false);
      }
      if (state.unavailableApple) {
        _updateLoginState(() => _appleAvailable = false);
      }
      if (state.retryAfterSeconds != null) {
        _startCooldown(state.retryAfterSeconds!);
      }
      if (state.unavailableChannel != null) {
        _hideUnavailableChannel(state.unavailableChannel!);
      }
      AppToast.showError(context, state.message.tr(context));
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppBootstrapService.instance.settings;
    final showGoogleLogin =
        settings.allowsAccountLogin &&
        _googleAvailable &&
        settings.integrations.googleSignIn.isAvailableForPlatform(
          isWeb: kIsWeb,
          platform: defaultTargetPlatform,
        );
    final showAppleLogin =
        settings.allowsAccountLogin &&
        _appleAvailable &&
        settings.integrations.appleSignIn.isAvailableForPlatform(
          isWeb: kIsWeb,
          platform: defaultTargetPlatform,
        );
    final showSocialLogin = showGoogleLogin || showAppleLogin;
    final showOtpLogin = settings.allowsAccountLogin && _emailOtpAvailable;

    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: const Color(0xFF090A0E),
      extendBodyBehindAppBar: true,
      appBar: LoginAppBar(canPop: canPop),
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
                    const Center(child: AuthBrandLogo(size: 52)),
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
                                AppStringsCatalog09.startOrCompleteAccount.tr(
                                  context,
                                ),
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
                                label: AppStringsCatalog01.email.tr(context),
                                hintText: 'name@example.com',
                                controller: _identifierController,
                                keyboardType: TextInputType.emailAddress,
                                prefixIcon: Icon(
                                  Icons.mail_outline_rounded,
                                  color: Theme.of(context).colorScheme.primary,
                                  size: 19.r,
                                ),
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return AppStringsCatalog09.pleaseEnterEmail
                                        .tr(context);
                                  }
                                  if (!val.contains('@') ||
                                      !val.contains('.')) {
                                    return AppStringsCatalog01.invalidEmail.tr(
                                      context,
                                    );
                                  }
                                  return null;
                                },
                              ),
                              AppSizes.h(18),
                            ] else if (!showSocialLogin) ...[
                              Text(
                                AppStringsCatalog10.loginNotAvailable.tr(
                                  context,
                                ),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: const Color(0xFF9AA2B1),
                                  fontSize: 13.sp,
                                ),
                              ),
                              AppSizes.h(18),
                            ],

                            // Submit & Actions Bloc
                            LoginSubmitActions(
                              showOtpLogin: showOtpLogin,
                              showGoogleLogin: showGoogleLogin,
                              showAppleLogin: showAppleLogin,
                              cooldownSeconds: _cooldownSeconds,
                              onLogin: _login,
                              onContinueAsGuest: _onContinueAsGuest,
                              onGoogleTap: () =>
                                  context.read<AuthCubit>().signInWithGoogle(),
                              onAppleTap: () =>
                                  context.read<AuthCubit>().signInWithApple(),
                              onStateChanged: _handleLoginState,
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
