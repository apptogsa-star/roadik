import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/features/chat/presentation/lead_contact_coordinator.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../../data/models/auth_challenge.dart';
import '../widgets/auth_brand_logo.dart';
import '../widgets/roadik_auth_background.dart';
import '../widgets/roadik_auth_field.dart';
import '../widgets/social_auth_section.dart';

enum LoginMethod { email, phone }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _identifierController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  LoginMethod _selectedMethod = LoginMethod.email;

  @override
  void dispose() {
    _identifierController.dispose();
    super.dispose();
  }

  void _onMethodChanged(LoginMethod method) {
    if (_selectedMethod != method) {
      setState(() {
        _selectedMethod = method;
        _identifierController.clear();
      });
    }
  }

  void _login() {
    if (_formKey.currentState!.validate()) {
      final input = _identifierController.text.trim();
      final challenge = _selectedMethod == LoginMethod.email
          ? AuthChallenge.email(input)
          : AuthChallenge.phone(identifier: input, phoneCountryIso2: 'EG');
      context.read<AuthCubit>().requestOtp(challenge);
    }
  }

  void _onContinueAsGuest() {
    context.read<AuthCubit>().loginAsGuest();
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppBootstrapService.instance.settings;
    final showGoogleLogin =
        settings.allowsAccountLogin &&
        settings.integrations.googleSignIn.isConfigured;

    return Scaffold(
      backgroundColor: const Color(0xFF090A0E),
      body: RoadikAuthBackground(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            children: [
              AppSizes.h(36),

              // Official Roadik Brand Logo from side drawer
              const AuthBrandLogo(size: 46),
              AppSizes.h(22),

              // Main Auth Card (Clean, subtle shadow, no heavy glow)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 22.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF141720),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: const Color(0xFF262C3A),
                    width: 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.16),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (settings.allowsAccountLogin)
                        Text(
                          'ابدأ أو أكمل حسابك في روديك',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      AppSizes.h(20),

                      if (settings.allowsAccountLogin) ...[
                        // Input Method Selector (البريد الإلكتروني / رقم الهاتف)
                        Row(
                          children: [
                            Expanded(
                              child: _buildMethodPill(
                                label: 'البريد الإلكتروني',
                                icon: Icons.alternate_email_rounded,
                                isSelected:
                                    _selectedMethod == LoginMethod.email,
                                onTap: () =>
                                    _onMethodChanged(LoginMethod.email),
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: _buildMethodPill(
                                label: 'واتساب',
                                icon: Icons.phone_iphone_rounded,
                                isSelected:
                                    _selectedMethod == LoginMethod.phone,
                                onTap: () =>
                                    _onMethodChanged(LoginMethod.phone),
                              ),
                            ),
                          ],
                        ),
                        AppSizes.h(20),

                        // Input Field
                        if (_selectedMethod == LoginMethod.email)
                          RoadikAuthField(
                            label: 'البريد الإلكتروني',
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
                                return 'يرجى إدخال البريد الإلكتروني';
                              }
                              if (!val.contains('@') || !val.contains('.')) {
                                return AppStrings.invalidEmail.tr(context);
                              }
                              return null;
                            },
                          )
                        else
                          RoadikAuthField(
                            label: 'رقم الهاتف',
                            hintText: '010XXXXXXXX',
                            controller: _identifierController,
                            keyboardType: TextInputType.phone,
                            textDirection: TextDirection.ltr,
                            prefixIcon: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 6.w,
                                    vertical: 3.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1E2330),
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  child: Text(
                                    '🇪🇬 +20',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 8.w),
                              ],
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'يرجى إدخال رقم الهاتف';
                              }
                              final digits = val.replaceAll(RegExp(r'\D'), '');
                              if (digits.length < 10 || digits.length > 11) {
                                return AppStrings.invalidPhoneNumber.tr(
                                  context,
                                );
                              }
                              return null;
                            },
                          ),

                        AppSizes.h(12),
                        Text(
                          _selectedMethod == LoginMethod.email
                              ? 'يصلك رمز تحقق على بريدك. ينشئ لك حساب عميل جديدًا أو يفتح حسابك الحالي.'
                              : 'يصلك رمز تحقق عبر واتساب. ينشئ لك حساب عميل جديدًا أو يفتح حسابك الحالي.',
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            color: const Color(0xFF8E95A5),
                            fontSize: 11.5.sp,
                          ),
                        ),
                        AppSizes.h(18),
                      ] else ...[
                        Text(
                          'تسجيل الدخول غير متاح حاليًا.',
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
                            Navigator.pushReplacementNamed(
                              context,
                              AppRoutes.main,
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
                              if (settings.allowsAccountLogin)
                                ElevatedButton(
                                  onPressed: isLoading ? null : _login,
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
                                      : Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              'إرسال رمز التحقق',
                                              style: TextStyle(
                                                fontSize: 14.5.sp,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 0.2,
                                              ),
                                            ),
                                            SizedBox(width: 8.w),
                                            Directionality(
                                              textDirection: TextDirection.ltr,
                                              child: Icon(
                                                Icons.arrow_back_rounded,
                                                size: 18.r,
                                                color: const Color(0xFF0F1115),
                                              ),
                                            ),
                                          ],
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

              AppSizes.h(20),

              // New and returning customers use the same OTP flow.
              if (settings.allowsAccountLogin)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  child: Text(
                    'بعد التحقق، تُفتح جلستك مباشرة. بيانات مزوّد الخدمة تُستكمل لاحقًا عند اختيار هذا المسار.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xFF8E95A5),
                      fontSize: 12.sp,
                      height: 1.5,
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

  Widget _buildMethodPill({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.roadikYellow.withValues(alpha: 0.12)
              : const Color(0xFF0E1118),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected
                ? AppColors.roadikYellow
                : const Color(0xFF222736),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16.r,
              color: isSelected
                  ? AppColors.roadikYellow
                  : const Color(0xFF8E95A5),
            ),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF8E95A5),
                fontSize: 12.sp,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
