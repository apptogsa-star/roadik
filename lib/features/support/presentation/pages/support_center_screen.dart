import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/widgets/roadik_guest_placeholder.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../domain/entities/support_ticket.dart';
import '../../domain/repositories/support_repository.dart';
import 'package:roadik/injection_container.dart';
import 'new_support_request_screen.dart';
import 'support_ticket_detail_screen.dart';
import '../widgets/support_embedded_request_form.dart';
import '../widgets/support_center_header.dart';
import '../widgets/support_no_matching_filter_state.dart';
import '../widgets/support_status_filter_chips.dart';
import '../widgets/support_ticket_card.dart';

class SupportCenterScreen extends StatefulWidget {
  final SupportRepository? repository;

  const SupportCenterScreen({super.key, this.repository});

  @override
  State<SupportCenterScreen> createState() => _SupportCenterScreenState();
}

class _SupportCenterScreenState extends State<SupportCenterScreen> {
  late final SupportRepository _repository =
      widget.repository ?? sl<SupportRepository>();
  String _selectedStatus = '';
  String _selectedCategory = '';
  bool _isLoading = false;
  List<SupportTicket> _tickets = [];

  // Embedded Contact/Support Form controllers (shown when user has no tickets)
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();
  String _formCategory = 'billing';
  bool _isSubmitting = false;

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
      final result = await _repository.getTickets(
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
      AppToast.showWarning(
        context,
        AppStringsCatalog09.fieldRequired.tr(context),
      );
      return;
    }
    if (subject.length < 4) {
      AppToast.showWarning(
        context,
        AppStringsCatalog10.supportSubjectMin.tr(context),
      );
      return;
    }
    if (body.length < 10) {
      AppToast.showWarning(
        context,
        AppStringsCatalog10.supportMessageMin.tr(context),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await _repository.createTicket(
        category: _formCategory,
        subject: subject,
        body: body,
      );
      if (mounted) {
        _subjectController.clear();
        _bodyController.clear();
        AppToast.showSuccess(
          context,
          AppStringsCatalog10.requestSentSuccess.tr(context),
        );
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
        builder: (_) => NewSupportRequestScreen(repository: _repository),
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
          repository: _repository,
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
          title: AppStringsCatalog10.supportCenterTitle.tr(context),
          showBottomBorder: true,
        ),
        body: RoadikGuestPlaceholder(
          icon: Icons.support_agent_rounded,
          title: AppStringsCatalog10.supportCenterTitle.tr(context),
          message: AppStringsCatalog07.loginToViewChatsSubtitle.tr(context),
          onLoggedIn: _loadTickets,
        ),
      );
    }

    final hasTickets = _tickets.isNotEmpty;
    final isFiltering =
        _selectedStatus.isNotEmpty || _selectedCategory.isNotEmpty;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: MainAppbar(
        title: AppStringsCatalog10.supportCenterTitle.tr(context),
        showBottomBorder: true,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadTickets,
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            children: [
              SupportCenterHeader(
                isDark: isDark,
                showNewRequest: hasTickets,
                onNewRequest: _openNewRequest,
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
                SupportStatusFilterChips(
                  selectedStatus: _selectedStatus,
                  isDark: isDark,
                  onSelected: (status) {
                    setState(() => _selectedStatus = status);
                    _loadTickets();
                  },
                ),
                SizedBox(height: 14.h),
                if (_tickets.isEmpty)
                  SupportNoMatchingFilterState(
                    isDark: isDark,
                    onClear: () {
                      setState(() {
                        _selectedStatus = '';
                        _selectedCategory = '';
                      });
                      _loadTickets();
                    },
                  )
                else
                  ..._tickets.map(
                    (ticket) => SupportTicketCard(
                      ticket: ticket,
                      isDark: isDark,
                      onTap: () => _openTicketDetail(ticket),
                    ),
                  ),
              ]
              // 4. User has NO tickets yet: Show clean Web-style Support/Contact Form directly!
              else
                SupportEmbeddedRequestForm(
                  subjectController: _subjectController,
                  bodyController: _bodyController,
                  category: _formCategory,
                  isSubmitting: _isSubmitting,
                  isDark: isDark,
                  onCategoryChanged: (category) =>
                      setState(() => _formCategory = category),
                  onSubmit: _submitEmbeddedRequest,
                  onEmail: _launchEmail,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
