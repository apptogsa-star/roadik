import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/injection_container.dart';
import '../../domain/entities/support_ticket.dart';
import '../../domain/repositories/support_repository.dart';
import '../widgets/support_request_form_card.dart';

class NewSupportRequestScreen extends StatefulWidget {
  final SupportRepository? repository;

  const NewSupportRequestScreen({super.key, this.repository});

  @override
  State<NewSupportRequestScreen> createState() =>
      _NewSupportRequestScreenState();
}

class _NewSupportRequestScreenState extends State<NewSupportRequestScreen> {
  late final SupportRepository _repository =
      widget.repository ?? sl<SupportRepository>();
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
      final categories = await _repository.getCategories();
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
      final createdTicket = await _repository.createTicket(
        category: _selectedCategory,
        subject: _subjectController.text.trim(),
        body: _bodyController.text.trim(),
      );

      if (!mounted) return;
      AppToast.showSuccess(
        context,
        AppStringsCatalog10.requestSentSuccess.tr(context),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF18181B) : Colors.white;
    final borderColor = isDark
        ? const Color(0xFF2A2E39)
        : const Color(0xFFE2E8F0);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: MainAppbar(
        title: AppStringsCatalog10.newSupportRequestTitle.tr(context),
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
                            AppStringsCatalog10.newSupportRequestTitle.tr(
                              context,
                            ),
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            AppStringsCatalog10.newSupportRequestSubtitle.tr(
                              context,
                            ),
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

              SupportRequestFormCard(
                subjectController: _subjectController,
                bodyController: _bodyController,
                categories: _availableCategories,
                selectedCategory: _selectedCategory,
                isSubmitting: _isSubmitting,
                isDark: isDark,
                onCategoryChanged: (category) =>
                    setState(() => _selectedCategory = category),
                onSubmit: _submitRequest,
              ),
              SizedBox(height: 16.h),

              // Helpful concise tip card
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E2129)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 18.sp,
                      color: Colors.grey,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        'يقوم فريق الدعم بالرد ومتابعة التذكرة عبر التطبيق، ويمكنك استعراض الردود والرد عليها من مركز الدعم.',
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: Colors.grey,
                          height: 1.35,
                        ),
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
