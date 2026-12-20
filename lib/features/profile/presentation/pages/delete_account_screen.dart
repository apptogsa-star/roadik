import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/features/auth/data/account_deletion_api.dart';
import 'package:roadik/features/auth/presentation/widgets/account_session_actions.dart';
import 'package:roadik/injection_container.dart';

/// Two-step in-app account deletion screen compliant with backend & store specs:
/// - Step 1: Clear summary of what is removed vs retained + `POST /account/deletion/request-otp`
/// - Step 2: 6-digit OTP + literal `DELETE` confirmation + `DELETE /account`
/// - On confirmed `deleted: true`: full local cleanup -> Guest Shell (Home).
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({
    super.key,
    this.api,
    this.onAccountDeleted,
    this.onUnauthorized,
    this.rateLimitCooldown = const Duration(seconds: 30),
  });

  final AccountDeletionApi? api;
  final Future<void> Function(BuildContext context, String message)?
  onAccountDeleted;
  final Future<void> Function(BuildContext context)? onUnauthorized;
  final Duration rateLimitCooldown;

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  late final AccountDeletionApi _api =
      widget.api ?? AccountDeletionApi(apiClient: sl<ApiClient>());

  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  final FocusNode _otpFocus = FocusNode();
  final FocusNode _confirmFocus = FocusNode();

  AccountDeletionOtpResult? _otpSent;
  bool _requestingOtp = false;
  bool _submitting = false;
  String? _bannerError;
  String? _otpFieldError;
  String? _confirmFieldError;

  Timer? _cooldownTimer;
  int _cooldownSeconds = 0;

  bool get _isAr => Localizations.localeOf(context).languageCode == 'ar';
  bool get _isRateLimited => _cooldownSeconds > 0;

  bool get _canSubmitDeletion =>
      _otpSent != null &&
      !_submitting &&
      !_isRateLimited &&
      _otpController.text.trim().length == 6 &&
      _confirmController.text.trim() == 'DELETE';

  @override
  void initState() {
    super.initState();
    _otpController.addListener(_onInputChanged);
    _confirmController.addListener(_onInputChanged);
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _otpController.removeListener(_onInputChanged);
    _confirmController.removeListener(_onInputChanged);
    _otpController.dispose();
    _confirmController.dispose();
    _otpFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  void _onInputChanged() {
    if (!mounted) return;
    setState(() {
      if (_otpFieldError != null && _otpController.text.trim().isNotEmpty) {
        _otpFieldError = null;
      }
      if (_confirmFieldError != null &&
          _confirmController.text.trim().isNotEmpty) {
        _confirmFieldError = null;
      }
    });
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    final total = widget.rateLimitCooldown.inSeconds;
    if (total <= 0) return;
    setState(() => _cooldownSeconds = total);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldownSeconds <= 1) {
        timer.cancel();
        setState(() => _cooldownSeconds = 0);
      } else {
        setState(() => _cooldownSeconds -= 1);
      }
    });
  }

  Future<void> _handleUnauthorized() async {
    if (!mounted) return;
    if (widget.onUnauthorized != null) {
      await widget.onUnauthorized!(context);
      return;
    }
    await AccountSessionActions.clearExpiredSessionToLogin(context);
  }

  Future<void> _requestOtp() async {
    if (_requestingOtp || _submitting || _isRateLimited) return;
    setState(() {
      _requestingOtp = true;
      _bannerError = null;
      _otpFieldError = null;
      _confirmFieldError = null;
    });

    try {
      final result = await _api.requestOtp();
      if (!mounted) return;
      setState(() {
        _otpSent = result;
        _requestingOtp = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _otpFocus.requestFocus();
      });
    } on AccountDeletionApiException catch (error) {
      if (!mounted) return;
      setState(() => _requestingOtp = false);
      if (error.isUnauthorized) {
        await _handleUnauthorized();
        return;
      }
      if (error.isRateLimited) {
        _startCooldown();
      }
      setState(() {
        _bannerError = error.otpError ?? error.message;
      });
    }
  }

  Future<void> _confirmDelete() async {
    if (!_canSubmitDeletion) return;
    setState(() {
      _submitting = true;
      _bannerError = null;
      _otpFieldError = null;
      _confirmFieldError = null;
    });

    try {
      final result = await _api.confirmDelete(
        otp: _otpController.text.trim(),
        confirmation: _confirmController.text.trim(),
      );
      if (!mounted) return;
      final successMsg = result.message.isNotEmpty
          ? result.message
          : (_isAr
                ? 'تم حذف حسابك نهائيًا.'
                : 'Your account has been permanently deleted.');

      if (widget.onAccountDeleted != null) {
        await widget.onAccountDeleted!(context, successMsg);
        if (mounted) setState(() => _submitting = false);
        return;
      }
      await AccountSessionActions.completeAccountDeletionExit(
        context,
        successMessage: successMsg,
      );
    } on AccountDeletionApiException catch (error) {
      if (!mounted) return;
      setState(() => _submitting = false);
      if (error.isUnauthorized) {
        await _handleUnauthorized();
        return;
      }
      if (error.isRateLimited) {
        _startCooldown();
      }
      setState(() {
        _otpFieldError = error.otpError;
        _confirmFieldError = error.confirmationError;
        _bannerError =
            (error.otpError == null && error.confirmationError == null)
            ? error.message
            : null;
      });
      if (error.otpError != null) {
        _otpFocus.requestFocus();
      } else if (error.confirmationError != null) {
        _confirmFocus.requestFocus();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = c.isDark;
    final isAr = _isAr;

    return Scaffold(
      backgroundColor: c.bg,
      appBar: MainAppbar(
        title: isAr ? 'حذف الحساب' : 'Delete Account',
        backBtn: true,
        showBottomBorder: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 28.h),
          children: [
            _buildWarningHeader(isDark, isAr),
            SizedBox(height: 14.h),
            if (_bannerError != null) ...[
              _buildErrorBanner(_bannerError!, isDark),
              SizedBox(height: 14.h),
            ],
            if (_otpSent == null)
              ..._buildStepOneContent(c, isDark, isAr)
            else
              ..._buildStepTwoContent(c, isDark, isAr),
          ],
        ),
      ),
    );
  }

  Widget _buildWarningHeader(bool isDark, bool isAr) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.roadikRed.withValues(alpha: isDark ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: AppColors.roadikRed.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36.r,
            height: 36.r,
            decoration: BoxDecoration(
              color: AppColors.roadikRed.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.warning_amber_rounded,
              color: AppColors.roadikRed,
              size: 20.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAr
                      ? 'حذف فوري ونهائي للحساب'
                      : 'Immediate & Permanent Deletion',
                  style: TextStyle(
                    color: AppColors.roadikRed,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  isAr
                      ? 'بمجرد تأكيد الرمز وكلمة DELETE سيُحذف حسابك فورًا ولا يمكن التراجع أو استعادة الريلز أو الاشتراك لاحقًا.'
                      : 'Once confirmed with your verification code and DELETE, your account is removed immediately and your reels or subscription cannot be restored.',
                  style: TextStyle(
                    color: isDark ? Colors.white70 : const Color(0xFF3F3F46),
                    fontSize: 12.sp,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(String message, bool isDark) {
    return Container(
      key: const ValueKey('delete-account-error-banner'),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.roadikRed.withValues(alpha: isDark ? 0.18 : 0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.roadikRed.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: AppColors.roadikRed,
            size: 18.sp,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF991B1B),
                fontSize: 12.5.sp,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildStepOneContent(
    RoadikThemeColors c,
    bool isDark,
    bool isAr,
  ) {
    final removedItems = isAr
        ? const [
            'ملفك الشخصي وصورك وإمكانية تسجيل الدخول بهذا الحساب',
            'الريلز والتعليقات والمراجعات والمتابعات الخاصة بك',
            'ظهور بروفايل النشاط التجاري المرتبط بحسابك',
            'الإشعارات والتفضيلات المحفوظة على هذا الجهاز',
          ]
        : const [
            'Your profile, photos, and sign-in access for this account',
            'Your reels, comments, reviews, and follows',
            'Visibility of any business profile linked to your account',
            'Notifications and preferences stored on this device',
          ];

    final retainedItems = isAr
        ? const [
            'سجلات المدفوعات لأغراض التدقيق المالي دون إظهار بيانات اتصال',
            'سجلات التحقق أو المراجعة عند اللزوم القانوني',
          ]
        : const [
            'Payment records retained for financial audit without public contact details',
            'Verification or moderation logs when legally required',
          ];

    return [
      _buildInfoCard(
        c: c,
        isDark: isDark,
        icon: Icons.delete_sweep_outlined,
        iconColor: AppColors.roadikRed,
        title: isAr ? 'ما سيتم إزالته' : 'What will be removed',
        items: removedItems,
      ),
      SizedBox(height: 12.h),
      _buildInfoCard(
        c: c,
        isDark: isDark,
        icon: Icons.shield_outlined,
        iconColor: isDark ? AppColors.roadikYellow : const Color(0xFFD97706),
        title: isAr
            ? 'ما قد يُحتفظ به داخليًا'
            : 'What may be retained internally',
        items: retainedItems,
      ),
      SizedBox(height: 10.h),
      Text(
        isAr
            ? 'يمكنك التسجيل لاحقًا بنفس البريد الإلكتروني أو الهاتف كحساب جديد تمامًا.'
            : 'You can register later with the same email or phone as a brand-new account.',
        style: TextStyle(
          color: c.textSecondary,
          fontSize: 11.5.sp,
          height: 1.4,
        ),
      ),
      SizedBox(height: 20.h),
      SizedBox(
        width: double.infinity,
        height: 48.h,
        child: ElevatedButton.icon(
          key: const ValueKey('delete-account-request-otp-btn'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.roadikRed,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppColors.roadikRed.withValues(alpha: 0.4),
            disabledForegroundColor: Colors.white70,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            elevation: 0,
          ),
          onPressed: (_requestingOtp || _isRateLimited) ? null : _requestOtp,
          icon: _requestingOtp
              ? SizedBox(
                  width: 16.r,
                  height: 16.r,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Icon(Icons.mark_email_read_outlined, size: 18.sp),
          label: Text(
            _isRateLimited
                ? (isAr
                      ? 'يرجى الانتظار ($_cooldownSeconds ث)'
                      : 'Please wait (${_cooldownSeconds}s)')
                : (isAr ? 'إرسال رمز التأكيد' : 'Send Verification Code'),
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      SizedBox(height: 10.h),
      _buildKeepAccountButton(c, isDark, isAr),
    ];
  }

  List<Widget> _buildStepTwoContent(
    RoadikThemeColors c,
    bool isDark,
    bool isAr,
  ) {
    final sent = _otpSent!;
    final channelLabel = sent.isPhone
        ? (isAr ? 'الهاتف' : 'phone')
        : (isAr ? 'البريد الإلكتروني' : 'email');

    return [
      Container(
        key: const ValueKey('delete-account-destination-card'),
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF141720) : Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isDark ? const Color(0xFF262C3A) : c.border,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              sent.isPhone
                  ? Icons.sms_outlined
                  : Icons.mark_email_unread_outlined,
              color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
              size: 20.sp,
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAr
                        ? 'تم إرسال رمز تأكيد الحذف عبر $channelLabel'
                        : 'Deletion verification code sent via $channelLabel',
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (sent.maskedDestination.isNotEmpty) ...[
                    SizedBox(height: 4.h),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        sent.maskedDestination,
                        style: TextStyle(
                          color: isDark
                              ? AppColors.roadikYellow
                              : AppColors.roadikRed,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  SizedBox(height: 4.h),
                  Text(
                    isAr
                        ? 'هذا الرمز خاص بتأكيد حذف الحساب فقط ويختلف عن رمز تسجيل الدخول.'
                        : 'This code is dedicated to account deletion and is separate from your sign-in code.',
                    style: TextStyle(
                      color: c.textSecondary,
                      fontSize: 11.5.sp,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      SizedBox(height: 16.h),
      Text(
        isAr ? 'رمز التأكيد (6 أرقام)' : 'Verification Code (6 digits)',
        style: TextStyle(
          color: c.textPrimary,
          fontSize: 13.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
      SizedBox(height: 6.h),
      Directionality(
        textDirection: TextDirection.ltr,
        child: TextField(
          key: const ValueKey('delete-account-otp-field'),
          controller: _otpController,
          focusNode: _otpFocus,
          keyboardType: TextInputType.number,
          maxLength: 6,
          textAlign: TextAlign.center,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: TextStyle(
            color: c.textPrimary,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            letterSpacing: 6,
          ),
          decoration: InputDecoration(
            counterText: '',
            hintText: '000000',
            hintStyle: TextStyle(
              color: c.textSecondary.withValues(alpha: 0.45),
              letterSpacing: 6,
            ),
            errorText: _otpFieldError,
            filled: true,
            fillColor: isDark ? const Color(0xFF141720) : Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: isDark ? const Color(0xFF262C3A) : c.border,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: _otpFieldError != null
                    ? AppColors.roadikRed
                    : (isDark ? const Color(0xFF262C3A) : c.border),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: _otpFieldError != null
                    ? AppColors.roadikRed
                    : (isDark ? AppColors.roadikYellow : AppColors.roadikRed),
                width: 1.5,
              ),
            ),
          ),
        ),
      ),
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: TextButton(
          key: const ValueKey('delete-account-resend-otp-btn'),
          onPressed: (_requestingOtp || _submitting || _isRateLimited)
              ? null
              : _requestOtp,
          child: Text(
            _requestingOtp
                ? (isAr ? 'جاري الإرسال...' : 'Sending...')
                : _isRateLimited
                ? (isAr
                      ? 'إعادة الإرسال بعد $_cooldownSeconds ث'
                      : 'Resend in ${_cooldownSeconds}s')
                : (isAr ? 'إعادة إرسال الرمز' : 'Resend Code'),
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.roadikYellow : AppColors.roadikRed,
            ),
          ),
        ),
      ),
      SizedBox(height: 8.h),
      Text(
        isAr
            ? 'اكتب كلمة DELETE بالأحرف الإنجليزية الكبيرة للتأكيد'
            : 'Type DELETE in uppercase to confirm',
        style: TextStyle(
          color: c.textPrimary,
          fontSize: 13.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
      SizedBox(height: 6.h),
      Directionality(
        textDirection: TextDirection.ltr,
        child: TextField(
          key: const ValueKey('delete-account-confirm-field'),
          controller: _confirmController,
          focusNode: _confirmFocus,
          textCapitalization: TextCapitalization.characters,
          autocorrect: false,
          enableSuggestions: false,
          style: TextStyle(
            color: c.textPrimary,
            fontSize: 15.sp,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
          decoration: InputDecoration(
            hintText: 'DELETE',
            hintStyle: TextStyle(
              color: c.textSecondary.withValues(alpha: 0.45),
              letterSpacing: 1.5,
            ),
            errorText: _confirmFieldError,
            filled: true,
            fillColor: isDark ? const Color(0xFF141720) : Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: isDark ? const Color(0xFF262C3A) : c.border,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: _confirmFieldError != null
                    ? AppColors.roadikRed
                    : (isDark ? const Color(0xFF262C3A) : c.border),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: _confirmFieldError != null
                    ? AppColors.roadikRed
                    : AppColors.roadikRed,
                width: 1.5,
              ),
            ),
          ),
        ),
      ),
      SizedBox(height: 20.h),
      SizedBox(
        width: double.infinity,
        height: 48.h,
        child: ElevatedButton.icon(
          key: const ValueKey('delete-account-submit-btn'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.roadikRed,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppColors.roadikRed.withValues(
              alpha: 0.35,
            ),
            disabledForegroundColor: Colors.white60,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            elevation: 0,
          ),
          onPressed: _canSubmitDeletion ? _confirmDelete : null,
          icon: _submitting
              ? SizedBox(
                  width: 16.r,
                  height: 16.r,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Icon(Icons.delete_forever_rounded, size: 19.sp),
          label: Text(
            _isRateLimited
                ? (isAr
                      ? 'يرجى الانتظار ($_cooldownSeconds ث)'
                      : 'Please wait (${_cooldownSeconds}s)')
                : (isAr ? 'حذف حسابي نهائيًا' : 'Permanently Delete Account'),
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      SizedBox(height: 10.h),
      _buildKeepAccountButton(c, isDark, isAr),
    ];
  }

  Widget _buildKeepAccountButton(
    RoadikThemeColors c,
    bool isDark,
    bool isAr,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 46.h,
      child: OutlinedButton(
        key: const ValueKey('delete-account-keep-btn'),
        style: OutlinedButton.styleFrom(
          foregroundColor: c.textPrimary,
          side: BorderSide(
            color: isDark ? const Color(0xFF2E3545) : c.border,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        onPressed: _submitting ? null : () => Navigator.of(context).maybePop(),
        child: Text(
          isAr ? 'الإبقاء على حسابي' : 'Keep My Account',
          style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required RoadikThemeColors c,
    required bool isDark,
    required IconData icon,
    required Color iconColor,
    required String title,
    required List<String> items,
  }) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141720) : Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: isDark ? const Color(0xFF262C3A) : c.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 18.sp),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          for (final item in items) ...[
            Padding(
              padding: EdgeInsets.only(bottom: 6.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 6.h),
                    child: Container(
                      width: 5.r,
                      height: 5.r,
                      decoration: BoxDecoration(
                        color: iconColor.withValues(alpha: 0.8),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      item,
                      style: TextStyle(
                        color: c.textSecondary,
                        fontSize: 12.sp,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
