import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/support/domain/entities/support_ticket.dart';

class SupportTicketCard extends StatelessWidget {
  const SupportTicketCard({
    super.key,
    required this.ticket,
    required this.isDark,
    required this.onTap,
  });

  final SupportTicket ticket;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = _statusPresentation(context);
    final category = _categoryPresentation(context);

    return InkWell(
      onTap: onTap,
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
                      FaIcon(category.$2, size: 13.sp, color: Colors.grey),
                      SizedBox(width: 6.w),
                      Flexible(
                        child: Text(
                          category.$1,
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
                    color: status.$1.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    status.$2,
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      fontWeight: FontWeight.bold,
                      color: status.$1,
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

  (Color, String) _statusPresentation(BuildContext context) {
    final status = switch (ticket.parsedStatus) {
      SupportTicketStatus.open => (
        const Color(0xFF3B82F6),
        AppStringsCatalog10.statusOpen.tr(context),
      ),
      SupportTicketStatus.awaitingAdmin => (
        AppColors.secondary,
        AppStringsCatalog10.statusAwaitingAdmin.tr(context),
      ),
      SupportTicketStatus.awaitingUser => (
        const Color(0xFFF97316),
        AppStringsCatalog10.statusAwaitingUser.tr(context),
      ),
      SupportTicketStatus.resolved => (
        const Color(0xFF10B981),
        AppStringsCatalog10.statusResolved.tr(context),
      ),
      SupportTicketStatus.closed => (
        Colors.grey,
        AppStringsCatalog10.statusClosed.tr(context),
      ),
    };
    return (
      status.$1,
      ticket.needsAttention
          ? AppStringsCatalog11.supportNeedsAttention.tr(context)
          : (ticket.statusLabel?.isNotEmpty == true
                ? ticket.statusLabel!
                : status.$2),
    );
  }

  (String, FaIconData) _categoryPresentation(BuildContext context) {
    return switch (ticket.parsedCategory) {
      SupportTicketCategory.billing => (
        AppStringsCatalog10.topicBilling.tr(context),
        FontAwesomeIcons.receipt,
      ),
      SupportTicketCategory.account => (
        AppStringsCatalog10.topicAccount.tr(context),
        FontAwesomeIcons.userGear,
      ),
      SupportTicketCategory.verification => (
        AppStringsCatalog10.topicVerification.tr(context),
        FontAwesomeIcons.certificate,
      ),
      SupportTicketCategory.report => (
        AppStringsCatalog10.topicReport.tr(context),
        FontAwesomeIcons.triangleExclamation,
      ),
      SupportTicketCategory.other => (
        AppStringsCatalog10.topicOther.tr(context),
        FontAwesomeIcons.circleQuestion,
      ),
    };
  }
}
