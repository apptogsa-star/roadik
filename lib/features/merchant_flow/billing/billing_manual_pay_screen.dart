import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/injection_container.dart';
import 'package:url_launcher/url_launcher.dart';

import 'billing_api.dart';
import 'billing_checkout_flow.dart';
import 'billing_manual_pay_views.dart';

/// Native `billing_manual_pay` screen handling the live `flow=manual` lifecycle:
/// Method Selection -> Transfer & Receipt Image Upload -> Under Review (4s polling)
/// -> Approved (refreshes `GET /billing/subscription`) / Rejected / Expired.
class BillingManualPayScreen extends StatefulWidget {
  const BillingManualPayScreen({
    super.key,
    required this.paymentId,
    this.api,
    this.initialAmountFormatted,
    this.pickReceiptImage,
    this.pollInterval = const Duration(seconds: 4),
  });

  final int paymentId;
  final BillingApi? api;
  final String? initialAmountFormatted;
  final Future<PickedReceiptImage?> Function()? pickReceiptImage;
  final Duration pollInterval;

  @override
  State<BillingManualPayScreen> createState() => _BillingManualPayScreenState();
}

class _BillingManualPayScreenState extends State<BillingManualPayScreen>
    with WidgetsBindingObserver {
  static const int _maxReceiptBytes = 8 * 1024 * 1024; // 8 MB per billing.md §6.4
  static const Set<String> _allowedExtensions = {'jpg', 'jpeg', 'png', 'webp'};

  late final BillingApi _api =
      widget.api ?? BillingApi(apiClient: sl<ApiClient>());
  final ImagePicker _imagePicker = ImagePicker();

  ManualPaymentStatus? _status;
  List<ManualPaymentMethodGroup> _methods = const [];
  bool _methodsLoaded = false;
  bool _pickingMethodOverride = false;
  String? _expandedMethodType;
  PickedReceiptImage? _pickedReceipt;
  BillingSubscription? _activatedSubscription;

  bool _loading = true;
  bool _submitting = false;
  bool _expiredByError = false;
  String? _error;
  String? _bannerNotice;
  String? _copiedFieldKey;

  Timer? _pollTimer;
  Timer? _copiedResetTimer;
  bool _pollingInFlight = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInitial());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopPolling();
    _copiedResetTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_status?.isUnderReview == true) {
        _pollOnce();
        _startPolling();
      }
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _stopPolling();
    }
  }

  bool get _isAr => Localizations.localeOf(context).languageCode == 'ar';

  Future<void> _loadInitial() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
      _bannerNotice = null;
    });
    try {
      final status = await _api.getManualPaymentStatus(widget.paymentId);
      if (!mounted) return;
      await _applyStatus(status);
      if (status.needsMethodSelection) {
        await _ensureMethodsLoaded(force: false);
      }
      if (mounted) setState(() => _loading = false);
    } catch (error) {
      if (!mounted) return;
      _handleError(error, asFatal: _status == null);
    }
  }

  Future<void> _ensureMethodsLoaded({bool force = false}) async {
    if (_methodsLoaded && !force) return;
    final response = await _api.getManualMethods();
    if (!mounted) return;
    setState(() {
      _methods = response.methods;
      _methodsLoaded = true;
    });
  }

  Future<void> _applyStatus(ManualPaymentStatus status) async {
    final becameApproved = status.isApproved && _activatedSubscription == null;
    setState(() {
      _status = status;
      _expiredByError = false;
      if (!status.needsMethodSelection && !status.canSelectAccount) {
        _pickingMethodOverride = false;
      }
      if (status.isUnderReview || status.isApproved || status.isFailed) {
        _pickedReceipt = null;
      }
    });

    if (status.isUnderReview) {
      _startPolling();
    } else {
      _stopPolling();
    }

    if (becameApproved) {
      try {
        final subscription = await _api.getSubscription();
        if (mounted) {
          setState(() => _activatedSubscription = subscription);
        }
      } catch (_) {
        // Keep approved state even if immediate subscription refresh fails;
        // caller will refresh subscription upon pop.
      }
    }
  }

  void _startPolling() {
    if (_pollTimer != null) return;
    _pollTimer = Timer.periodic(widget.pollInterval, (_) => _pollOnce());
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  Future<void> _pollOnce() async {
    if (!mounted || _pollingInFlight || _status?.isUnderReview != true) return;
    _pollingInFlight = true;
    try {
      final fresh = await _api.getManualPaymentStatus(widget.paymentId);
      if (mounted) {
        await _applyStatus(fresh);
      }
    } catch (_) {
      // Transient polling errors stay silent and retry on next interval.
    } finally {
      _pollingInFlight = false;
    }
  }

  Future<void> _onSelectAccount(ManualPaymentAccount account) async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _bannerNotice = null;
    });
    try {
      final updated = await _api.selectManualAccount(
        paymentId: widget.paymentId,
        accountId: account.id,
      );
      if (!mounted) return;
      _pickingMethodOverride = false;
      await _applyStatus(updated);
    } catch (error) {
      if (mounted) await _handleManualMutationError(error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _onChangeMethod() async {
    if (_submitting) return;
    setState(() {
      _pickingMethodOverride = true;
      _bannerNotice = null;
    });
    if (!_methodsLoaded) {
      setState(() => _submitting = true);
      try {
        await _ensureMethodsLoaded(force: true);
      } catch (error) {
        if (mounted) _handleError(error, asFatal: false);
      } finally {
        if (mounted) setState(() => _submitting = false);
      }
    }
  }

  Future<void> _onPickReceipt() async {
    if (_submitting) return;
    setState(() => _bannerNotice = null);
    try {
      final PickedReceiptImage? picked;
      if (widget.pickReceiptImage != null) {
        picked = await widget.pickReceiptImage!();
      } else {
        picked = await _pickFromDevice();
      }
      if (!mounted || picked == null) return;

      final ext = _fileExtension(picked.name);
      if (ext.isNotEmpty && !_allowedExtensions.contains(ext)) {
        setState(() {
          _bannerNotice = _isAr
              ? 'يرجى اختيار صورة بصيغة JPEG أو PNG أو WebP فقط'
              : 'Please select a JPEG, PNG, or WebP image';
        });
        return;
      }

      int? sizeBytes = picked.sizeBytes ?? picked.bytes?.length;
      if (sizeBytes == null && picked.path != null) {
        final file = File(picked.path!);
        if (await file.exists()) {
          sizeBytes = await file.length();
        }
      }
      if (sizeBytes != null && sizeBytes > _maxReceiptBytes) {
        setState(() {
          _bannerNotice = _isAr
              ? 'حجم الصورة يتجاوز الحد الأقصى (8 ميجابايت)'
              : 'Image size exceeds the 8 MB limit';
        });
        return;
      }

      setState(() => _pickedReceipt = picked);
    } catch (error) {
      if (mounted) _handleError(error, asFatal: false);
    }
  }

  Future<PickedReceiptImage?> _pickFromDevice() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(
                _isAr ? 'اختيار من المعرض' : 'Choose from gallery',
              ),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text(_isAr ? 'التقاط صورة' : 'Take photo'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) return null;
    final xFile = await _imagePicker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1920,
    );
    if (xFile == null) return null;
    final size = await xFile.length();
    return PickedReceiptImage(
      name: xFile.name,
      path: xFile.path,
      sizeBytes: size,
    );
  }

  Future<void> _onSubmitReceipt() async {
    final receipt = _pickedReceipt;
    if (receipt == null || _submitting) return;
    setState(() {
      _submitting = true;
      _bannerNotice = null;
    });
    try {
      final updated = await _api.uploadManualReceipt(
        paymentId: widget.paymentId,
        filePath: receipt.path,
        fileBytes: receipt.bytes,
        fileName: receipt.name,
      );
      if (!mounted) return;
      await _applyStatus(updated);
    } catch (error) {
      if (mounted) await _handleManualMutationError(error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _handleManualMutationError(Object error) async {
    final apiError = _extractApiException(error);
    final code = apiError?.meta?['code']?.toString().trim().toLowerCase();
    final message = _messageOf(error);

    if (code == 'manual_account_unavailable') {
      setState(() {
        _bannerNotice = message;
        _pickingMethodOverride = true;
      });
      try {
        await _ensureMethodsLoaded(force: true);
      } catch (_) {}
      return;
    }

    if (code == 'manual_payment_expired') {
      _stopPolling();
      setState(() {
        _expiredByError = true;
        _bannerNotice = message;
      });
      return;
    }

    if (code == 'manual_receipt_attempts_exhausted' ||
        code == 'manual_not_awaiting_receipt') {
      setState(() => _bannerNotice = message);
      try {
        final fresh = await _api.getManualPaymentStatus(widget.paymentId);
        if (mounted) await _applyStatus(fresh);
      } catch (_) {}
      return;
    }

    setState(() => _bannerNotice = message);
  }

  void _handleError(Object error, {required bool asFatal}) {
    final message = _messageOf(error);
    setState(() {
      _loading = false;
      if (asFatal) {
        _error = message;
      } else {
        _bannerNotice = message;
      }
    });
  }

  ApiException? _extractApiException(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) {
      return ApiResponseParser.exceptionFromDio(error);
    }
    return null;
  }

  String _messageOf(Object error) {
    final api = _extractApiException(error);
    if (api != null && api.message.isNotEmpty) return api.message;
    if (error is FormatException) return error.message;
    if (error is StateError) return error.message;
    return _isAr
        ? 'تعذر إتمام الطلب، يرجى المحاولة مرة أخرى'
        : 'Unable to complete request. Please try again.';
  }

  Future<void> _copyValue(String fieldKey, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    HapticFeedback.lightImpact();
    _copiedResetTimer?.cancel();
    if (!mounted) return;
    setState(() => _copiedFieldKey = fieldKey);
    _copiedResetTimer = Timer(const Duration(seconds: 2), () {
      if (mounted && _copiedFieldKey == fieldKey) {
        setState(() => _copiedFieldKey = null);
      }
    });
  }

  Future<void> _openPaymentDeepLink(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  void _popWithOutcome({required bool activated, String message = ''}) {
    Navigator.of(context).pop(
      BillingCheckoutOutcome(
        activated: activated,
        subscription: _activatedSubscription,
        message: message,
      ),
    );
  }

  int _activeStepFor(ManualPaymentStatus? status) {
    if (status == null) return 0;
    if (status.isApproved) return 3;
    if (status.isUnderReview) return 2;
    if (_pickingMethodOverride || status.needsMethodSelection) return 0;
    return 1;
  }

  String _fileExtension(String name) {
    final dot = name.lastIndexOf('.');
    if (dot < 0 || dot >= name.length - 1) return '';
    return name.substring(dot + 1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isAr = _isAr;
    final status = _status;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _popWithOutcome(
          activated: status?.isApproved == true,
          message: status?.isApproved == true
              ? (isAr ? 'تم تفعيل الاشتراك بنجاح' : 'Subscription activated')
              : '',
        );
      },
      child: Scaffold(
        backgroundColor: c.surface,
        appBar: MainAppbar(
          title: isAr ? 'إتمام الدفع' : 'Complete payment',
          backBtn: true,
          showBottomBorder: true,
          onBack: () => _popWithOutcome(
            activated: status?.isApproved == true,
          ),
        ),
        body: _loading
            ? Center(
                child: CircularProgressIndicator(
                  color: c.isDark
                      ? AppColors.roadikYellow
                      : AppColors.roadikRed,
                ),
              )
            : _error != null && status == null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: c.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            key: const ValueKey('manual-pay-retry'),
                            onPressed: _loadInitial,
                            child: Text(isAr ? 'إعادة المحاولة' : 'Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                    children: [
                      ManualPaySummaryHeader(
                        amountFormatted: status?.amountFormatted.isNotEmpty == true
                            ? status!.amountFormatted
                            : (widget.initialAmountFormatted ?? ''),
                        purchaseSummary: status?.purchaseSummary ?? '',
                        activeStep: _activeStepFor(status),
                        isAr: isAr,
                      ),
                      if (_bannerNotice != null && !_expiredByError) ...[
                        const SizedBox(height: 12),
                        Container(
                          key: const ValueKey('manual-pay-notice'),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: c.isDark
                                ? AppColors.roadikCardDark
                                : c.surfaceSecondary,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.roadikRed.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            _bannerNotice!,
                            style: TextStyle(
                              color: c.textPrimary,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      _buildStageBody(status, isAr),
                    ],
                  ),
      ),
    );
  }

  Widget _buildStageBody(ManualPaymentStatus? status, bool isAr) {
    if (_expiredByError || status == null || status.isFailed) {
      return ManualPayOutcomeView(
        isSuccess: false,
        title: isAr ? 'انتهت صلاحية طلب الدفع' : 'Payment request expired',
        subtitle: _bannerNotice ??
            (isAr
                ? 'يرجى اختيار خطة والبدء في طلب دفع جديد.'
                : 'Please choose a plan to start a new checkout.'),
        ctaLabel: isAr ? 'العودة للخطط' : 'Back to plans',
        onCta: () => _popWithOutcome(
          activated: false,
          message: _bannerNotice ?? '',
        ),
      );
    }

    if (status.isApproved) {
      return ManualPayOutcomeView(
        isSuccess: true,
        title: isAr ? 'تم تأكيد الدفع بنجاح' : 'Payment confirmed',
        subtitle: status.purchaseSummary.isNotEmpty
            ? status.purchaseSummary
            : (isAr
                  ? 'تم تحديث اشتراكك بنجاح.'
                  : 'Your subscription has been updated.'),
        ctaLabel: isAr ? 'عرض الاشتراك' : 'View subscription',
        onCta: () => _popWithOutcome(
          activated: true,
          message: isAr ? 'تم تفعيل الاشتراك بنجاح' : 'Subscription activated',
        ),
      );
    }

    if (status.isUnderReview) {
      return ManualPayUnderReviewView(
        isAr: isAr,
        onRefreshNow: _pollOnce,
      );
    }

    if (_pickingMethodOverride || status.needsMethodSelection) {
      return ManualPayMethodSelectionView(
        methods: _methods,
        expandedType: _expandedMethodType,
        submitting: _submitting,
        isAr: isAr,
        onExpandType: (type) {
          setState(() {
            _expandedMethodType = _expandedMethodType == type ? null : type;
          });
        },
        onSelectAccount: _onSelectAccount,
        onReloadMethods: () async {
          setState(() => _submitting = true);
          try {
            await _ensureMethodsLoaded(force: true);
          } catch (error) {
            if (mounted) _handleError(error, asFatal: false);
          } finally {
            if (mounted) setState(() => _submitting = false);
          }
        },
      );
    }

    return ManualPayTransferView(
      status: status,
      pickedReceipt: _pickedReceipt,
      copiedFieldKey: _copiedFieldKey,
      submitting: _submitting,
      isAr: isAr,
      onCopyValue: _copyValue,
      onOpenDeepLink: _openPaymentDeepLink,
      onChangeMethod: _onChangeMethod,
      onPickReceipt: _onPickReceipt,
      onSubmitReceipt: _onSubmitReceipt,
      onStartNewCheckout: () => _popWithOutcome(activated: false),
    );
  }
}
