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
import '../widgets/merchant_report_widgets.dart';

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
                        AppStringsCatalog02.merchantReports.tr(context),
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
                            AppStringsCatalog03.last30Days.tr(context),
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
                            AppStringsCatalog02.demoDataNotice.tr(context),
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
                            child: MerchantMetricCard(
                              title: AppStringsCatalog03.totalViews,
                              value: '$views',
                              icon: Icons.visibility_outlined,
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: MerchantMetricCard(
                              title: AppStringsCatalog03.totalMessages,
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
                            child: MerchantMetricCard(
                              title: AppStringsCatalog03.responseRate,
                              value: '$responseRate%',
                              icon: Icons.reply_rounded,
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: MerchantMetricCard(
                              title: AppStringsCatalog03.dealCompletionRate,
                              value: '$completionRate%',
                              icon: Icons.task_alt_rounded,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),
                      MerchantReportSectionPanel(
                        title: AppStringsCatalog03.leadsBySource.tr(context),
                        child: Column(
                          children: [
                            MerchantReportSourceRow(
                              label: AppStringsCatalog02.leadSourceReel,
                              count: reelLeads,
                              total: messages,
                            ),
                            SizedBox(height: 16.h),
                            MerchantReportSourceRow(
                              label: AppStringsCatalog02.leadSourceProfile,
                              count: profileLeads,
                              total: messages,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 12.h),
                      MerchantReportSectionPanel(
                        title: AppStringsCatalog02.leadStatusAction.tr(context),
                        child: Column(
                          children: [
                            MerchantReportStatusRow(
                              title: AppStringsCatalog03.waitingForReply,
                              count: state.leads
                                  .where(
                                    (lead) =>
                                        lead.status == DemoLeadStatus.waiting,
                                  )
                                  .length,
                              color: AppColors.roadikYellow,
                            ),
                            SizedBox(height: 14.h),
                            MerchantReportStatusRow(
                              title: AppStringsCatalog03.completedDeals,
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
                            AppStringsCatalog03.noReportData.tr(context),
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
