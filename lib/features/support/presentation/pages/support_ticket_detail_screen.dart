import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/injection_container.dart';
import '../../domain/entities/support_ticket.dart';
import '../../domain/repositories/support_repository.dart';
import '../widgets/support_message_bubble.dart';
import '../widgets/support_reply_composer.dart';
import '../widgets/support_shimmer.dart';
import '../widgets/support_ticket_header_card.dart';

class SupportTicketDetailScreen extends StatefulWidget {
  final SupportTicket? initialTicket;
  final String? ticketReference;
  final SupportRepository? repository;

  const SupportTicketDetailScreen({
    super.key,
    this.initialTicket,
    this.ticketReference,
    this.repository,
  });

  @override
  State<SupportTicketDetailScreen> createState() =>
      _SupportTicketDetailScreenState();
}

class _SupportTicketDetailScreenState extends State<SupportTicketDetailScreen> {
  late final SupportRepository _repository =
      widget.repository ?? sl<SupportRepository>();
  late String _reference;
  SupportTicket? _ticket;
  bool _isLoading = false;
  bool _isReplying = false;
  final TextEditingController _replyController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _ticket = widget.initialTicket;
    _reference =
        widget.ticketReference ?? widget.initialTicket?.reference ?? '';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadTicketDetails();
    });
  }

  @override
  void dispose() {
    _replyController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadTicketDetails() async {
    if (_reference.isEmpty) return;
    setState(() => _isLoading = _ticket == null);
    try {
      final updated = await _repository.getTicket(_reference);
      if (mounted) {
        setState(() {
          _ticket = updated;
          _isLoading = false;
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AppToast.showError(context, e.toString());
      }
    }
  }

  Future<void> _sendReply() async {
    final text = _replyController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isReplying = true);
    try {
      final updated = await _repository.replyToTicket(
        reference: _reference,
        body: text,
      );
      if (mounted) {
        _replyController.clear();
        setState(() {
          _ticket = updated;
          _isReplying = false;
        });
        AppToast.showSuccess(
          context,
          AppStringsCatalog10.replySentSuccess.tr(context),
        );
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isReplying = false);
        AppToast.showError(context, e.toString());
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: MainAppbar(
        title: _reference.isNotEmpty
            ? _reference
            : AppStringsCatalog10.supportCenterTitle.tr(context),
        showBottomBorder: true,
      ),
      body: SafeArea(
        child: _isLoading
            ? SupportTicketDetailShimmer(isDark: isDark)
            : _ticket == null
            ? Center(
                child: Text(
                  AppLocalizations.of(context)?.translate('ticket_not_found') ??
                      'تعذر تحميل بيانات التذكرة',
                  style: TextStyle(color: Colors.grey, fontSize: 13.sp),
                ),
              )
            : Column(
                children: [
                  // Header Ticket Summary Card
                  SupportTicketHeaderCard(ticket: _ticket!, isDark: isDark),

                  // Messages List
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _loadTicketDetails,
                      child: ListView(
                        controller: _scrollController,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 12.h,
                        ),
                        children: [
                          // Initial Ticket Description
                          SupportMessageBubble(
                            isUser: true,
                            authorName: 'أنت',
                            body: _ticket!.body,
                            date: _ticket!.createdAt,
                            isDark: isDark,
                            isInitialPost: true,
                          ),
                          SizedBox(height: 12.h),

                          // Subsequent Thread Messages
                          ..._ticket!.messages.map(
                            (msg) => Padding(
                              padding: EdgeInsets.only(bottom: 12.h),
                              child: SupportMessageBubble(
                                isUser: msg.authorRole == 'user',
                                authorName: msg.authorRole == 'user'
                                    ? 'أنت'
                                    : 'فريق دعم روديك',
                                body: msg.body,
                                date: msg.createdAt,
                                isDark: isDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Reply Input Composer
                  if (_ticket!.canReply)
                    SupportReplyComposer(
                      controller: _replyController,
                      isReplying: _isReplying,
                      onSend: _sendReply,
                    )
                  else
                    Container(
                      padding: EdgeInsets.all(12.r),
                      color: isDark
                          ? const Color(0xFF1E222D)
                          : Colors.grey.shade100,
                      child: Center(
                        child: Text(
                          AppLocalizations.of(
                                context,
                              )?.translate('ticket_closed') ??
                              'هذه التذكرة مغلقة حالياً',
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
