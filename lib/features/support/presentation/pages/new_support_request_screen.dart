import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/injection_container.dart';
import '../../data/models/support_ticket_model.dart';
import '../../data/support_api.dart';

class NewSupportRequestScreen extends StatefulWidget {
  final SupportApi? api;

  const NewSupportRequestScreen({super.key, this.api});

  @override
  State<NewSupportRequestScreen> createState() =>
      _NewSupportRequestScreenState();
}

class _NewSupportRequestScreenState extends State<NewSupportRequestScreen> {
  late final SupportApi _api = widget.api ?? sl<SupportApi>();
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _bodyController = TextEditingController();

  String _selectedCategory = 'billing';
  bool _isSubmitting = false;
  List<String> _availableCategories = SupportTicketCategory.values
      .map((category) => category.value)
      .toList(growable: false);

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await _api.getCategories();
      if (!mounted || categories.isEmpty) return;
      setState(() {
        _availableCategories = categories;
        if (!_availableCategories.contains(_selectedCategory)) {
          _selectedCategory = _availableCategories.first;
        }
      });
    } catch (_) {
      // Keep defaults
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final createdTicket = await _api.createTicket(
        category: _selectedCategory,
        subject: _subjectController.text.trim(),
        body: _bodyController.text.trim(),
      );

      if (!mounted) return;
      AppToast.showSuccess(
        context,
        AppStrings.requestSentSuccess.tr(context),
      );
      if (Navigator.canPop(context)) {
        Navigator.pop(context, createdTicket);
      }
    } catch (e) {
      if (!mounted) return;
      AppToast.showError(context, e.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  String _categoryLabel(String category) {
    switch (category) {
      case 'billing':
        return AppStrings.topicBilling.tr(context);
      case 'account':
        return AppStrings.topicAccount.tr(context);
      case 'verification':
        return AppStrings.topicVerification.tr(context);
      case 'report':
        return AppStrings.topicReport.tr(context);
      case 'other':
      default:
        return AppStrings.topicOther.tr(context);
    }
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'billing':
        return Icons.receipt_long_rounded;
      case 'account':
        return Icons.manage_accounts_rounded;
      case 'verification':
        return Icons.verified_user_rounded;
      case 'report':
        return Icons.report_problem_rounded;
      case 'other':
      default:
        return Icons.help_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF18181B) : Colors.white;
    final inputBg = isDark ? const Color(0xFF1E2129) : const Color(0xFFF8FAFC);
    final borderColor = isDark ? const Color(0xFF2A2E39) : const Color(0xFFE2E8F0);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: MainAppbar(
        title: AppStrings.newSupportRequestTitle.tr(context),
        showBottomBorder: true,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            children: [
              // 1. Header Box (Matching goroadik.com Contact Style)
              Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12.r),
                      decoration: BoxDecoration(
                        color: AppColors.roadikYellow.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.headset_mic_rounded,
                        size: 26.sp,
                        color: AppColors.roadikYellow,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.newSupportRequestTitle.tr(context),
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            AppStrings.newSupportRequestSubtitle.tr(context),
                            style: TextStyle(
                              fontSize: 11.5.sp,
                              color: isDark ? Colors.white60 : Colors.black54,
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

              // 2. Interactive Form Container
              Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Topic Selection
                    Text(
                      AppStrings.chooseATopic.tr(context),
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white70 : Colors.black87,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 14.w),
                      decoration: BoxDecoration(
                        color: inputBg,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: borderColor),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedCategory,
                          isExpanded: true,
                          dropdownColor: isDark ? const Color(0xFF1E2129) : Colors.white,
                          icon: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 20.sp,
                            color: Colors.grey,
                          ),
                          items: _availableCategories.map((cat) {
                            return DropdownMenuItem<String>(
                              value: cat,
                              child: Row(
                                children: [
                                  Icon(_categoryIcon(cat), size: 16.sp, color: AppColors.roadikYellow),
                                  SizedBox(width: 10.w),
                                  Text(
                                    _categoryLabel(cat),
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      color: isDark ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedCategory = val);
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: 14.h),

                    // Subject Input
                    Text(
                      AppStrings.subjectLabel.tr(context),
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white70 : Colors.black87,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    TextFormField(
                      key: const ValueKey('support-subject-input'),
                      controller: _subjectController,
                      maxLength: 160,
                      decoration: InputDecoration(
                        hintText: AppStrings.subjectPlaceholder.tr(context),
                        counterText: '',
                        hintStyle: TextStyle(fontSize: 12.sp, color: Colors.grey),
                        filled: true,
                        fillColor: inputBg,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide(color: borderColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide(color: borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: const BorderSide(
                            color: AppColors.roadikYellow,
                            width: 1.5,
                          ),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 12.h,
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return AppStrings.fieldRequired.tr(context);
                        }
                        if (val.trim().length < 4) {
                          return AppStrings.supportSubjectMin.tr(context);
                        }
                        if (val.trim().length > 160) {
                          return AppStrings.supportSubjectMax.tr(context);
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 14.h),

                    // Message Body Input
                    Text(
                      AppStrings.messageLabel.tr(context),
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white70 : Colors.black87,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    TextFormField(
                      key: const ValueKey('support-body-input'),
                      controller: _bodyController,
                      maxLines: 5,
                      maxLength: 10000,
                      decoration: InputDecoration(
                        hintText: AppStrings.messagePlaceholder.tr(context),
                        counterText: '',
                        hintStyle: TextStyle(fontSize: 12.sp, color: Colors.grey),
                        filled: true,
                        fillColor: inputBg,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide(color: borderColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide(color: borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: const BorderSide(
                            color: AppColors.roadikYellow,
                            width: 1.5,
                          ),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 12.h,
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return AppStrings.fieldRequired.tr(context);
                        }
                        if (val.trim().length < 10) {
                          return AppStrings.supportMessageMin.tr(context);
                        }
                        if (val.trim().length > 10000) {
                          return AppStrings.supportMessageMax.tr(context);
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 18.h),

                    // Submit Button (Roadik Yellow)
                    SizedBox(
                      height: 48.h,
                      child: ElevatedButton(
                        key: const ValueKey('support-submit-btn'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.roadikYellow,
                          foregroundColor: const Color(0xFF18181B),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          elevation: 1,
                        ),
                        onPressed: _isSubmitting ? null : _submitRequest,
                        child: _isSubmitting
                            ? SizedBox(
                                width: 20.r,
                                height: 20.r,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF18181B),
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.send_rounded,
                                    size: 18.sp,
                                    color: const Color(0xFF18181B),
                                  ),
                                  SizedBox(width: 8.w),
                                  Text(
                                    'إرسال طلب الدعم',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF18181B),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),

              // Helpful concise tip card
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E2129) : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded, size: 18.sp, color: Colors.grey),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        'يقوم فريق الدعم بالرد ومتابعة التذكرة عبر التطبيق، ويمكنك استعراض الردود والرد عليها من مركز الدعم.',
                        style: TextStyle(fontSize: 11.sp, color: Colors.grey, height: 1.35),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
