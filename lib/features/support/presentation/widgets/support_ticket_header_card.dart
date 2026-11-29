import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/support/domain/entities/support_ticket.dart';

class SupportTicketHeaderCard extends StatelessWidget {
  const SupportTicketHeaderCard({
    super.key,
    required this.ticket,
    required this.isDark,
  });

  final SupportTicket ticket;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (ticket.parsedStatus) {
      SupportTicketStatus.open => const Color(0xFF3B82F6),
      SupportTicketStatus.awaitingAdmin => AppColors.secondary,
      SupportTicketStatus.awaitingUser => const Color(0xFFF97316),
      SupportTicketStatus.resolved => const Color(0xFF10B981),
      SupportTicketStatus.closed => Colors.grey,
    };
    final defaultStatusText = switch (ticket.parsedStatus) {
      SupportTicketStatus.open => AppStringsCatalog10.statusOpen.tr(context),
      SupportTicketStatus.awaitingAdmin =>
        AppStringsCatalog10.statusAwaitingAdmin.tr(context),
      SupportTicketStatus.awaitingUser =>
        AppStringsCatalog10.statusAwaitingUser.tr(context),
      SupportTicketStatus.resolved => AppStringsCatalog10.statusResolved.tr(
        context,
      ),
      SupportTicketStatus.closed => AppStringsCatalog10.statusClosed.tr(
        context,
      ),
    };
    final statusText = ticket.statusLabel?.isNotEmpty == true
        ? ticket.statusLabel!
        : defaultStatusText;
    final categoryText = switch (ticket.parsedCategory) {
      SupportTicketCategory.billing => AppStringsCatalog10.topicBilling.tr(
        context,
      ),
      SupportTicketCategory.account => AppStringsCatalog10.topicAccount.tr(
        context,
      ),
      SupportTicketCategory.verification =>
        AppStringsCatalog10.topicVerification.tr(context),
      SupportTicketCategory.report => AppStringsCatalog10.topicReport.tr(
        context,
      ),
      SupportTicketCategory.other => AppStringsCatalog10.topicOther.tr(context),
    };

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
              _TicketMetadataChip(
                text: ticket.reference,
                isDark: isDark,
                monospace: true,
                bold: true,
              ),
              _TicketMetadataChip(text: categoryText, isDark: isDark),
              _TicketMetadataChip(
                text: statusText,
                isDark: isDark,
                foreground: statusColor,
                background: statusColor.withValues(alpha: 0.15),
                bold: true,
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
}

class _TicketMetadataChip extends StatelessWidget {
  const _TicketMetadataChip({
    required this.text,
    required this.isDark,
    this.foreground,
    this.background,
    this.monospace = false,
    this.bold = false,
  });

  final String text;
  final bool isDark;
  final Color? foreground;
  final Color? background;
  final bool monospace;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color:
            background ??
            (isDark ? const Color(0xFF27272A) : const Color(0xFFF4F4F5)),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: monospace ? 11.sp : 10.5.sp,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          fontFamily: monospace ? 'monospace' : null,
          color: foreground ?? (isDark ? Colors.white60 : Colors.black54),
        ),
      ),
    );
  }
}
