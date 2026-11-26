import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/widgets/roadik_guest_placeholder.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/support_ticket_model.dart';
import '../../data/support_api.dart';
import 'package:roadik/injection_container.dart';
import 'new_support_request_screen.dart';
import 'support_ticket_detail_screen.dart';

class SupportCenterScreen extends StatefulWidget {
  final SupportApi? api;

  const SupportCenterScreen({super.key, this.api});

  @override
  State<SupportCenterScreen> createState() => _SupportCenterScreenState();
}

class _SupportCenterScreenState extends State<SupportCenterScreen> {
  late final SupportApi _api = widget.api ?? sl<SupportApi>();
  String _selectedStatus = '';
  String _selectedCategory = '';
  bool _isLoading = false;
  List<SupportTicket> _tickets = [];

  // Embedded Contact/Support Form controllers (shown when user has no tickets)
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();
  String _formCategory = 'billing';
  bool _isSubmitting = false;

  static const String officialEmail = 'support@goroadik.com';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadTickets();
    });
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _loadTickets() async {
    if (!AppPreferences().isLoggedIn) return;
    setState(() => _isLoading = true);
    try {
      final result = await _api.getTickets(
        status: _selectedStatus.isNotEmpty ? _selectedStatus : null,
        category: _selectedCategory.isNotEmpty ? _selectedCategory : null,
      );
      if (mounted) {
        setState(() => _tickets = result.tickets);
      }
    } catch (error) {
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) AppToast.showError(context, error.toString());
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _submitEmbeddedRequest() async {
    final subject = _subjectController.text.trim();
    final body = _bodyController.text.trim();

    if (subject.isEmpty || body.isEmpty) {
      AppToast.showWarning(context, AppStrings.fieldRequired.tr(context));
      return;
    }
    if (subject.length < 4) {
      AppToast.showWarning(context, AppStrings.supportSubjectMin.tr(context));
      return;
    }
    if (body.length < 10) {
      AppToast.showWarning(context, AppStrings.supportMessageMin.tr(context));
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await _api.createTicket(
        category: _formCategory,
        subject: subject,
        body: body,
      );
      if (mounted) {
        _subjectController.clear();
        _bodyController.clear();
        AppToast.showSuccess(context, AppStrings.requestSentSuccess.tr(context));
        await _loadTickets();
      }
    } catch (e) {
      if (mounted) {
        AppToast.showError(context, e.toString());
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _openNewRequest() async {
    final result = await Navigator.push<Object?>(
      context,
      MaterialPageRoute(
        builder: (_) => NewSupportRequestScreen(api: _api),
      ),
    );
    if (result == true || result is SupportTicket) {
      _loadTickets();
    }
  }

  Future<void> _openTicketDetail(SupportTicket ticket) async {
    await Navigator.push<Object?>(
      context,
      MaterialPageRoute(
        builder: (_) => SupportTicketDetailScreen(
          initialTicket: ticket,
          api: _api,
        ),
      ),
    );
    _loadTickets();
  }

  Future<void> _launchEmail(String email) async {
    final uri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (!AppPreferences().isLoggedIn) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: MainAppbar(
          title: AppStrings.supportCenterTitle.tr(context),
          showBottomBorder: true,
        ),
        body: RoadikGuestPlaceholder(
          icon: Icons.support_agent_rounded,
          title: AppStrings.supportCenterTitle.tr(context),
          message: AppStrings.loginToViewChatsSubtitle.tr(context),
          onLoggedIn: _loadTickets,
        ),
      );
    }

    final hasTickets = _tickets.isNotEmpty;
    final isFiltering = _selectedStatus.isNotEmpty || _selectedCategory.isNotEmpty;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: MainAppbar(
        title: AppStrings.supportCenterTitle.tr(context),
        showBottomBorder: true,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadTickets,
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            children: [
              // 1. Header Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.supportCenterTitle.tr(context),
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          AppStrings.supportSubtitle.tr(context),
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            color: isDark ? Colors.white60 : Colors.black54,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (hasTickets) ...[
                    SizedBox(width: 10.w),
                    ElevatedButton.icon(
                      key: const ValueKey('open-new-request-btn'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.roadikYellow,
                        foregroundColor: const Color(0xFF18181B),
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 10.h,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        elevation: 0,
                      ),
                      onPressed: _openNewRequest,
                      icon: Icon(Icons.add_rounded, size: 18.sp, color: const Color(0xFF18181B)),
                      label: Text(
                        AppStrings.newRequest.tr(context),
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF18181B),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              SizedBox(height: 16.h),

              // 2. Loading Indicator
              if (_isLoading)
                Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40.h),
                    child: const CircularProgressIndicator(),
                  ),
                )
              // 3. User has tickets (or is actively filtering): Show Filter Chips and Tickets
              else if (hasTickets || isFiltering) ...[
                _buildStatusFilterChips(isDark),
                SizedBox(height: 14.h),
                if (_tickets.isEmpty)
                  _buildNoMatchingFilterState(isDark)
                else
                  ..._tickets.map((t) => _buildTicketCard(t, isDark)),
              ]
              // 4. User has NO tickets yet: Show clean Web-style Support/Contact Form directly!
              else
                _buildEmbeddedSupportForm(isDark),
            ],
          ),
        ),
      ),
    );
  }

  // Modern horizontal status filter chips
  Widget _buildStatusFilterChips(bool isDark) {
    final statuses = [
      {'key': '', 'label': AppStrings.allStatuses.tr(context)},
      {'key': 'open', 'label': AppStrings.statusOpen.tr(context)},
      {'key': 'awaiting_admin', 'label': AppStrings.statusAwaitingAdmin.tr(context)},
      {'key': 'awaiting_user', 'label': AppStrings.statusAwaitingUser.tr(context)},
      {'key': 'resolved', 'label': AppStrings.statusResolved.tr(context)},
      {'key': 'closed', 'label': AppStrings.statusClosed.tr(context)},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: statuses.map((item) {
          final isSelected = _selectedStatus == item['key'];
          return Padding(
            padding: EdgeInsets.only(left: 6.w),
            child: ChoiceChip(
              label: Text(
                item['label']!,
                style: TextStyle(
                  fontSize: 11.5.sp,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected
                      ? const Color(0xFF18181B)
                      : (isDark ? Colors.white70 : Colors.black87),
                ),
              ),
              selected: isSelected,
              selectedColor: AppColors.roadikYellow,
              backgroundColor: isDark ? const Color(0xFF1E2129) : const Color(0xFFF1F5F9),
              side: BorderSide(
                color: isSelected
                    ? AppColors.roadikYellow
                    : (isDark ? const Color(0xFF2A2E39) : const Color(0xFFE2E8F0)),
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
              onSelected: (selected) {
                if (selected) {
                  setState(() => _selectedStatus = item['key']!);
                  _loadTickets();
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildNoMatchingFilterState(bool isDark) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 32.h),
      margin: EdgeInsets.only(top: 8.h),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF18181B) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isDark ? const Color(0xFF27272A) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        children: [
          Icon(Icons.filter_list_off_rounded, size: 38.sp, color: Colors.grey),
          SizedBox(height: 10.h),
          Text(
            'لا توجد تذاكر تطابق هذه الحالة',
            style: TextStyle(fontSize: 13.sp, color: isDark ? Colors.white70 : Colors.black54),
          ),
          SizedBox(height: 12.h),
          TextButton(
            onPressed: () {
              setState(() {
                _selectedStatus = '';
                _selectedCategory = '';
              });
              _loadTickets();
            },
            child: Text(
              'عرض جميع التذاكر',
              style: TextStyle(fontSize: 12.sp, color: AppColors.roadikYellow, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // Embedded Web-Style Support & Contact Form (Matching goroadik.com/contact-us)
  Widget _buildEmbeddedSupportForm(bool isDark) {
    final inputBg = isDark ? const Color(0xFF1E2129) : const Color(0xFFF8FAFC);
    final borderColor = isDark ? const Color(0xFF2A2E39) : const Color(0xFFE2E8F0);

    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF18181B) : Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Friendly icon & title
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: AppColors.roadikYellow.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.headset_mic_rounded, size: 26.sp, color: AppColors.roadikYellow),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.messageRoadikTeam.tr(context),
                      style: TextStyle(
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'أخبرنا بما تحتاجه وسنتابع معك ونرد على طلبك مباشرة',
                      style: TextStyle(fontSize: 11.sp, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 18.h),

          // Topic / Category Selector Dropdown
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
                value: _formCategory,
                isExpanded: true,
                dropdownColor: isDark ? const Color(0xFF1E2129) : Colors.white,
                icon: Icon(Icons.keyboard_arrow_down_rounded, size: 20.sp, color: Colors.grey),
                items: [
                  DropdownMenuItem(
                    value: 'billing',
                    child: Text(AppStrings.topicBilling.tr(context), style: TextStyle(fontSize: 12.5.sp)),
                  ),
                  DropdownMenuItem(
                    value: 'account',
                    child: Text(AppStrings.topicAccount.tr(context), style: TextStyle(fontSize: 12.5.sp)),
                  ),
                  DropdownMenuItem(
                    value: 'verification',
                    child: Text(AppStrings.topicVerification.tr(context), style: TextStyle(fontSize: 12.5.sp)),
                  ),
                  DropdownMenuItem(
                    value: 'report',
                    child: Text(AppStrings.topicReport.tr(context), style: TextStyle(fontSize: 12.5.sp)),
                  ),
                  DropdownMenuItem(
                    value: 'other',
                    child: Text(AppStrings.topicOther.tr(context), style: TextStyle(fontSize: 12.5.sp)),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _formCategory = val);
                },
              ),
            ),
          ),
          SizedBox(height: 14.h),

          // Subject Field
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
                borderSide: const BorderSide(color: AppColors.roadikYellow, width: 1.5),
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            ),
          ),
          SizedBox(height: 14.h),

          // Message Body Field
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
            maxLines: 4,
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
                borderSide: const BorderSide(color: AppColors.roadikYellow, width: 1.5),
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            ),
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
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                elevation: 1,
              ),
              onPressed: _isSubmitting ? null : _submitEmbeddedRequest,
              child: _isSubmitting
                  ? SizedBox(
                      width: 20.r,
                      height: 20.r,
                      child: const CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF18181B)),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.send_rounded, size: 18.sp, color: const Color(0xFF18181B)),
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
          SizedBox(height: 18.h),

          // Direct email fallback channel
          Center(
            child: InkWell(
              onTap: () => _launchEmail(officialEmail),
              borderRadius: BorderRadius.circular(10.r),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                child: Text.rich(
                  TextSpan(
                    children: [
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Icon(Icons.email_outlined, size: 16.sp, color: Colors.grey),
                      ),
                      const WidgetSpan(child: SizedBox(width: 6)),
                      TextSpan(
                        text: 'أو راسلنا عبر الإيميل: $officialEmail',
                        style: TextStyle(fontSize: 11.5.sp, color: Colors.grey),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketCard(SupportTicket ticket, bool isDark) {
    Color statusColor;
    String statusText;

    switch (ticket.parsedStatus) {
      case SupportTicketStatus.open:
        statusColor = const Color(0xFF3B82F6);
        statusText = AppStrings.statusOpen.tr(context);
        break;
      case SupportTicketStatus.awaitingAdmin:
        statusColor = const Color(0xFFEAB308);
        statusText = AppStrings.statusAwaitingAdmin.tr(context);
        break;
      case SupportTicketStatus.awaitingUser:
        statusColor = const Color(0xFFF97316);
        statusText = AppStrings.statusAwaitingUser.tr(context);
        break;
      case SupportTicketStatus.resolved:
        statusColor = const Color(0xFF10B981);
        statusText = AppStrings.statusResolved.tr(context);
        break;
      case SupportTicketStatus.closed:
        statusColor = Colors.grey;
        statusText = AppStrings.statusClosed.tr(context);
        break;
    }
    if (ticket.statusLabel?.isNotEmpty == true) {
      statusText = ticket.statusLabel!;
    }
    if (ticket.needsAttention) {
      statusText = AppStrings.supportNeedsAttention.tr(context);
    }

    String categoryText;
    dynamic categoryIcon;
    switch (ticket.parsedCategory) {
      case SupportTicketCategory.billing:
        categoryText = AppStrings.topicBilling.tr(context);
        categoryIcon = FontAwesomeIcons.receipt;
        break;
      case SupportTicketCategory.account:
        categoryText = AppStrings.topicAccount.tr(context);
        categoryIcon = FontAwesomeIcons.userGear;
        break;
      case SupportTicketCategory.verification:
        categoryText = AppStrings.topicVerification.tr(context);
        categoryIcon = FontAwesomeIcons.certificate;
        break;
      case SupportTicketCategory.report:
        categoryText = AppStrings.topicReport.tr(context);
        categoryIcon = FontAwesomeIcons.triangleExclamation;
        break;
      case SupportTicketCategory.other:
        categoryText = AppStrings.topicOther.tr(context);
        categoryIcon = FontAwesomeIcons.circleQuestion;
        break;
    }

    return InkWell(
      onTap: () => _openTicketDetail(ticket),
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF18181B) : Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      FaIcon(categoryIcon, size: 13.sp, color: Colors.grey),
                      SizedBox(width: 6.w),
                      Flexible(
                        child: Text(
                          categoryText,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              ticket.subject,
              style: TextStyle(
                fontSize: 13.5.sp,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              ticket.preview ?? ticket.body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5.sp,
                color: isDark ? Colors.white70 : Colors.black54,
                height: 1.3,
              ),
            ),
            SizedBox(height: 10.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  ticket.reference,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontFamily: 'monospace',
                    color: Colors.grey,
                  ),
                ),
                Text(
                  ticket.createdAt == null
                      ? ''
                      : "${ticket.createdAt!.year}-${ticket.createdAt!.month.toString().padLeft(2, '0')}-${ticket.createdAt!.day.toString().padLeft(2, '0')}",
                  style: TextStyle(fontSize: 10.sp, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
