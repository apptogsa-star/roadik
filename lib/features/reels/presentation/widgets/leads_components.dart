import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/merchant_flow/domain/entities/merchant_demo_models.dart';

class LeadMessageBubble extends StatelessWidget {
  const LeadMessageBubble({
    super.key,
    required this.label,
    required this.message,
    required this.isBusiness,
  });

  final String label;
  final String message;
  final bool isBusiness;

  @override
  Widget build(BuildContext context) => Align(
    alignment: isBusiness
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 0.86.sw),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isBusiness ? const Color(0xFF292719) : const Color(0xFF1B202B),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(color: Colors.white54, fontSize: 10.sp),
            ),
            SizedBox(height: 4.h),
            Text(
              message,
              style: const TextStyle(color: Colors.white, height: 1.35),
            ),
          ],
        ),
      ),
    ),
  );
}

class LeadCard extends StatelessWidget {
  const LeadCard({super.key, required this.lead, required this.onTap});

  final DemoLead lead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusLabel = switch (lead.status) {
      DemoLeadStatus.waiting => AppStringsCatalog02.leadStatusWaiting,
      DemoLeadStatus.replied => AppStringsCatalog02.leadStatusReplied,
      DemoLeadStatus.negotiating => AppStringsCatalog02.leadStatusNegotiating,
      DemoLeadStatus.done => AppStringsCatalog02.leadStatusDone,
    };
    final sourceLabel = lead.source == DemoLeadSource.reel
        ? AppStringsCatalog02.leadSourceReel
        : AppStringsCatalog02.leadSourceProfile;
    final statusColor = lead.status == DemoLeadStatus.done
        ? const Color(0xFF34D399)
        : lead.status == DemoLeadStatus.waiting
        ? AppColors.roadikYellow
        : Colors.lightBlueAccent;
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Material(
        color: const Color(0xFF14171E),
        borderRadius: BorderRadius.circular(14.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(14.r),
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.all(14.r),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: const Color(0xFF262C3A)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 19.r,
                      backgroundColor: const Color(0xFF252B37),
                      child: Icon(
                        Icons.person_outline,
                        color: Colors.white70,
                        size: 20.sp,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lead.customerName.tr(context),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            lead.contextLabel.tr(context),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white60,
                              fontSize: 10.5.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white54,
                      size: 20.sp,
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Text(
                  lead.message.tr(context),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.sp,
                    height: 1.35,
                  ),
                ),
                SizedBox(height: 12.h),
                Wrap(
                  spacing: 7.w,
                  runSpacing: 6.h,
                  children: [
                    LeadTag(label: statusLabel, color: statusColor),
                    LeadTag(label: sourceLabel, color: Colors.white70),
                    LeadTag(
                      label: AppStringsCatalog02.leadChannelChat,
                      color: Colors.white70,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LeadTag extends StatelessWidget {
  const LeadTag({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(20.r),
    ),
    child: Text(
      label.tr(context),
      style: TextStyle(
        color: color,
        fontSize: 10.sp,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class LeadSummaryItem extends StatelessWidget {
  const LeadSummaryItem({
    super.key,
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(13.r),
    decoration: BoxDecoration(
      color: const Color(0xFF14171E),
      borderRadius: BorderRadius.circular(12.r),
      border: Border.all(color: const Color(0xFF262C3A)),
    ),
    child: Row(
      children: [
        Container(
          width: 8.r,
          height: 8.r,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            label.tr(context),
            maxLines: 2,
            style: TextStyle(color: Colors.white70, fontSize: 11.sp),
          ),
        ),
        Text(
          '$value',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 18.sp,
          ),
        ),
      ],
    ),
  );
}
