import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/merchant_flow/domain/entities/merchant_demo_models.dart';
import 'package:roadik/features/merchant_flow/presentation/cubit/merchant_demo_cubit.dart';
import 'package:roadik/features/merchant_flow/presentation/cubit/merchant_demo_state.dart';
import 'package:roadik/features/reels/presentation/widgets/roadik_top_header.dart';

class MerchantReportsScreen extends StatelessWidget {
  const MerchantReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0E12),
      body: SafeArea(
        child: Column(
          children: [
            const RoadikTopHeader(showBack: true),
            Expanded(
              child: BlocBuilder<MerchantDemoCubit, MerchantDemoState>(
                builder: (context, state) {
                  final views = state.reels.fold<int>(
                    0,
                    (sum, reel) => sum + reel.views,
                  );
                  final messages = state.leads.length;
                  final answered = state.leads
                      .where((lead) => lead.status != DemoLeadStatus.waiting)
                      .length;
                  final deals = state.leads
                      .where((lead) => lead.status == DemoLeadStatus.done)
                      .length;
                  final responseRate = messages == 0
                      ? 0
                      : (answered * 100 / messages).round();
                  final completionRate = messages == 0
                      ? 0
                      : (deals * 100 / messages).round();
                  final reelLeads = state.leads
                      .where((lead) => lead.source == DemoLeadSource.reel)
                      .length;
                  final profileLeads = state.leads
                      .where((lead) => lead.source == DemoLeadSource.profile)
                      .length;
                  return ListView(
                    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                    children: [
                      Text(
                        AppStrings.merchantReports.tr(context),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_month_outlined,
                            color: Colors.white54,
                            size: 15.sp,
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            AppStrings.last30Days.tr(context),
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12.sp,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.science_outlined,
                            color: AppColors.roadikYellow,
                            size: 14.sp,
                          ),
                          SizedBox(width: 5.w),
                          Text(
                            AppStrings.demoDataNotice.tr(context),
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 10.sp,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),
                      Row(
                        children: [
                          Expanded(
                            child: _MetricCard(
                              title: AppStrings.totalViews,
                              value: '$views',
                              icon: Icons.visibility_outlined,
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _MetricCard(
                              title: AppStrings.totalMessages,
                              value: '$messages',
                              icon: Icons.forum_outlined,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      Row(
                        children: [
                          Expanded(
                            child: _MetricCard(
                              title: AppStrings.responseRate,
                              value: '$responseRate%',
                              icon: Icons.reply_rounded,
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _MetricCard(
                              title: AppStrings.dealCompletionRate,
                              value: '$completionRate%',
                              icon: Icons.task_alt_rounded,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),
                      _SectionPanel(
                        title: AppStrings.leadsBySource.tr(context),
                        child: Column(
                          children: [
                            _SourceRow(
                              label: AppStrings.leadSourceReel,
                              count: reelLeads,
                              total: messages,
                            ),
                            SizedBox(height: 16.h),
                            _SourceRow(
                              label: AppStrings.leadSourceProfile,
                              count: profileLeads,
                              total: messages,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 12.h),
                      _SectionPanel(
                        title: AppStrings.leadStatusAction.tr(context),
                        child: Column(
                          children: [
                            _StatusRow(
                              title: AppStrings.waitingForReply,
                              count: state.leads
                                  .where(
                                    (lead) =>
                                        lead.status == DemoLeadStatus.waiting,
                                  )
                                  .length,
                              color: AppColors.roadikYellow,
                            ),
                            SizedBox(height: 14.h),
                            _StatusRow(
                              title: AppStrings.completedDeals,
                              count: deals,
                              color: const Color(0xFF34D399),
                            ),
                          ],
                        ),
                      ),
                      if (state.leads.isEmpty) ...[
                        SizedBox(height: 24.h),
                        Center(
                          child: Text(
                            AppStrings.noReportData.tr(context),
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white60),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: 106.h),
    padding: EdgeInsets.all(14.r),
    decoration: BoxDecoration(
      color: const Color(0xFF14171E),
      borderRadius: BorderRadius.circular(14.r),
      border: Border.all(color: const Color(0xFF262C3A)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.roadikYellow, size: 19.sp),
        SizedBox(height: 10.h),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 22.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 3.h),
        Text(
          title.tr(context),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: Colors.white60, fontSize: 10.5.sp),
        ),
      ],
    ),
  );
}

class _SectionPanel extends StatelessWidget {
  const _SectionPanel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(15.r),
    decoration: BoxDecoration(
      color: const Color(0xFF14171E),
      borderRadius: BorderRadius.circular(14.r),
      border: Border.all(color: const Color(0xFF262C3A)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 16.h),
        child,
      ],
    ),
  );
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({
    required this.label,
    required this.count,
    required this.total,
  });

  final String label;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final fraction = total == 0 ? 0.0 : count / total;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label.tr(context),
                style: const TextStyle(color: Colors.white70),
              ),
            ),
            Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(5.r),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 6.h,
            backgroundColor: const Color(0xFF262C3A),
            color: AppColors.roadikYellow,
          ),
        ),
      ],
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.title,
    required this.count,
    required this.color,
  });

  final String title;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 8.r,
        height: 8.r,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      SizedBox(width: 8.w),
      Expanded(
        child: Text(
          title.tr(context),
          style: const TextStyle(color: Colors.white70),
        ),
      ),
      Text(
        '$count',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}
