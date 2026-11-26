import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/injection_container.dart';
import '../../data/models/support_ticket_model.dart';
import '../../data/support_api.dart';

class SupportTicketDetailScreen extends StatefulWidget {
  final SupportTicket? initialTicket;
  final String? ticketReference;
  final SupportApi? api;

  const SupportTicketDetailScreen({
    super.key,
    this.initialTicket,
    this.ticketReference,
    this.api,
  });

  @override
  State<SupportTicketDetailScreen> createState() =>
      _SupportTicketDetailScreenState();
}

class _SupportTicketDetailScreenState extends State<SupportTicketDetailScreen> {
  late final SupportApi _api = widget.api ?? sl<SupportApi>();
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
    _reference = widget.ticketReference ?? widget.initialTicket?.reference ?? '';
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
      final updated = await _api.getTicket(_reference);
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
      final updated = await _api.replyToTicket(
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
          AppStrings.replySentSuccess.tr(context),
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
        title: _reference.isNotEmpty ? _reference : AppStrings.supportCenterTitle.tr(context),
        showBottomBorder: true,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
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
                      _buildTicketHeaderCard(_ticket!, isDark),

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
                              _buildMessageBubble(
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
                                  child: _buildMessageBubble(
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
                        _buildReplyComposer(isDark)
                      else
                        Container(
                          padding: EdgeInsets.all(12.r),
                          color: isDark ? const Color(0xFF1E222D) : Colors.grey.shade100,
                          child: Center(
                            child: Text(
                              AppLocalizations.of(context)?.translate('ticket_closed') ??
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

  Widget _buildTicketHeaderCard(SupportTicket ticket, bool isDark) {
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

    String categoryText;
    switch (ticket.parsedCategory) {
      case SupportTicketCategory.billing:
        categoryText = AppStrings.topicBilling.tr(context);
        break;
      case SupportTicketCategory.account:
        categoryText = AppStrings.topicAccount.tr(context);
        break;
      case SupportTicketCategory.verification:
        categoryText = AppStrings.topicVerification.tr(context);
        break;
      case SupportTicketCategory.report:
        categoryText = AppStrings.topicReport.tr(context);
        break;
      case SupportTicketCategory.other:
        categoryText = AppStrings.topicOther.tr(context);
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF18181B) : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6.w,
            runSpacing: 6.h,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF27272A) : const Color(0xFFF4F4F5),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  ticket.reference,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF27272A) : const Color(0xFFF4F4F5),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  categoryText,
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    color: isDark ? Colors.white60 : Colors.black54,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6.r),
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
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble({
    required bool isUser,
    required String authorName,
    required String body,
    required DateTime? date,
    required bool isDark,
    bool isInitialPost = false,
  }) {
    final bubbleColor = isUser
        ? (isDark ? const Color(0xFF27272A) : const Color(0xFFF4F4F5))
        : (isDark ? const Color(0xFF1E293B) : const Color(0xFFEFF6FF));
    final borderColor = isUser
        ? (isDark ? const Color(0xFF3F3F46) : const Color(0xFFE4E4E7))
        : (isDark ? const Color(0xFF334155) : const Color(0xFFBFDBFE));

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: 0.85.sw),
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FaIcon(
                  isUser ? FontAwesomeIcons.solidUser : FontAwesomeIcons.headset,
                  size: 11.sp,
                  color: isUser
                      ? (isDark ? AppColors.roadikYellow : Colors.grey.shade700)
                      : const Color(0xFF3B82F6),
                ),
                SizedBox(width: 6.w),
                Text(
                  authorName,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    color: isUser
                        ? (isDark ? Colors.white : Colors.black87)
                        : const Color(0xFF3B82F6),
                  ),
                ),
                if (isInitialPost) ...[
                  SizedBox(width: 6.w),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.black26 : Colors.white,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: Text(
                      'الطلب الأصلي',
                      style: TextStyle(fontSize: 9.sp, color: Colors.grey),
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: 6.h),
            SelectableText(
              body,
              style: TextStyle(
                fontSize: 12.5.sp,
                color: isDark ? Colors.white.withValues(alpha: 0.9) : Colors.black87,
                height: 1.4,
              ),
            ),
            if (date != null) ...[
              SizedBox(height: 6.h),
              Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}",
                  style: TextStyle(
                    fontSize: 9.5.sp,
                    color: isDark ? Colors.white38 : Colors.black38,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReplyComposer(bool isDark) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF18181B) : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: const ValueKey('support-reply-input'),
              controller: _replyController,
              maxLines: 4,
              minLines: 1,
              style: TextStyle(fontSize: 12.5.sp, color: isDark ? Colors.white : Colors.black87),
              decoration: InputDecoration(
                hintText: 'اكتب ردك لفريق الدعم هنا...',
                hintStyle: TextStyle(fontSize: 12.sp, color: Colors.grey),
                contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                filled: true,
                fillColor: isDark ? const Color(0xFF27272A) : const Color(0xFFF4F4F5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20.r),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          SizedBox(
            width: 44.r,
            height: 44.r,
            child: ElevatedButton(
              key: const ValueKey('support-send-reply-btn'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.roadikYellow,
                foregroundColor: const Color(0xFF18181B),
                padding: EdgeInsets.zero,
                shape: const CircleBorder(),
                elevation: 0,
              ),
              onPressed: _isReplying ? null : _sendReply,
              child: _isReplying
                  ? SizedBox(
                      width: 18.r,
                      height: 18.r,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF18181B),
                      ),
                    )
                  : Icon(Icons.send_rounded, size: 18.sp, color: const Color(0xFF18181B)),
            ),
          ),
        ],
      ),
    );
  }
}
