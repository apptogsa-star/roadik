import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/custom_dropdown.dart';
import 'package:roadik/features/merchant_flow/domain/entities/merchant_demo_models.dart';
import 'package:roadik/features/merchant_flow/presentation/cubit/merchant_demo_cubit.dart';
import 'package:roadik/features/merchant_flow/presentation/cubit/merchant_demo_state.dart';
import 'package:roadik/features/reels/presentation/widgets/roadik_top_header.dart';

class LeadsScreen extends StatefulWidget {
  const LeadsScreen({super.key});

  @override
  State<LeadsScreen> createState() => _LeadsScreenState();
}

class _LeadsScreenState extends State<LeadsScreen> {
  DemoLeadStatus? _status;
  DemoLeadSource? _source;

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
                  final leads =
                      state.leads.where((lead) {
                          return (_status == null || lead.status == _status) &&
                              (_source == null || lead.source == _source);
                        }).toList()
                        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
                  final waiting = state.leads
                      .where((lead) => lead.status == DemoLeadStatus.waiting)
                      .length;
                  final done = state.leads
                      .where((lead) => lead.status == DemoLeadStatus.done)
                      .length;
                  return ListView(
                    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                    children: [
                      Text(
                        AppStrings.leads.tr(context),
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
                            Icons.science_outlined,
                            color: AppColors.roadikYellow,
                            size: 15.sp,
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            AppStrings.demoDataNotice.tr(context),
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 11.sp,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 14.h),
                      Row(
                        children: [
                          Expanded(
                            child: _SummaryItem(
                              label: AppStrings.waitingForReply,
                              value: waiting,
                              color: AppColors.roadikYellow,
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _SummaryItem(
                              label: AppStrings.completedDeals,
                              value: done,
                              color: const Color(0xFF34D399),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 14.h),
                      _filters(context),
                      SizedBox(height: 14.h),
                      if (state.isLoading && !state.isLoaded)
                        _buildLeadsListShimmer()
                      else if (leads.isEmpty)
                        _empty(context)
                      else
                        ...leads.map(
                          (lead) => _LeadCard(
                            lead: lead,
                            onTap: () => _showLeadActions(context, lead),
                          ),
                        ),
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

  Widget _buildLeadsListShimmer() {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF141720),
      highlightColor: const Color(0xFF262C3A),
      child: Column(
        children: List.generate(
          4,
          (index) => Container(
            height: 96.h,
            margin: EdgeInsets.only(bottom: 12.h),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(14.r),
            ),
          ),
        ),
      ),
    );
  }

  Widget _filters(BuildContext context) => Container(
    padding: EdgeInsets.all(14.r),
    decoration: BoxDecoration(
      color: const Color(0xFF14171E),
      borderRadius: BorderRadius.circular(14.r),
      border: Border.all(color: const Color(0xFF262C3A)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.filterBy.tr(context),
          style: TextStyle(color: Colors.white70, fontSize: 12.sp),
        ),
        SizedBox(height: 9.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            _filterChip(
              context,
              label: AppStrings.allLeadStatuses,
              selected: _status == null,
              onTap: () => setState(() => _status = null),
            ),
            _filterChip(
              context,
              label: AppStrings.leadStatusWaiting,
              selected: _status == DemoLeadStatus.waiting,
              onTap: () => setState(() => _status = DemoLeadStatus.waiting),
            ),
            _filterChip(
              context,
              label: AppStrings.leadStatusReplied,
              selected: _status == DemoLeadStatus.replied,
              onTap: () => setState(() => _status = DemoLeadStatus.replied),
            ),
            _filterChip(
              context,
              label: AppStrings.leadStatusNegotiating,
              selected: _status == DemoLeadStatus.negotiating,
              onTap: () => setState(() => _status = DemoLeadStatus.negotiating),
            ),
            _filterChip(
              context,
              label: AppStrings.leadStatusDone,
              selected: _status == DemoLeadStatus.done,
              onTap: () => setState(() => _status = DemoLeadStatus.done),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        CustomDropdown<DemoLeadSource?>(
          value: _source,
          hint: AppStrings.allLeadSources.tr(context),
          sheetTitle: AppStrings.allLeadSources.tr(context),
          fillColor: const Color(0xFF1B202B),
          borderColor: const Color(0xFF2B3344),
          borderRadius: BorderRadius.circular(10.r),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 14.w,
            vertical: 12.h,
          ),
          roadikItems: [
            RoadikDropdownItem<DemoLeadSource?>(
              value: null,
              label: AppStrings.allLeadSources.tr(context),
            ),
            RoadikDropdownItem<DemoLeadSource?>(
              value: DemoLeadSource.reel,
              label: AppStrings.leadSourceReel.tr(context),
            ),
            RoadikDropdownItem<DemoLeadSource?>(
              value: DemoLeadSource.profile,
              label: AppStrings.leadSourceProfile.tr(context),
            ),
          ],
          onChanged: (value) => setState(() => _source = value),
        ),
      ],
    ),
  );

  Widget _filterChip(
    BuildContext context, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) => ChoiceChip(
    label: Text(label.tr(context)),
    selected: selected,
    onSelected: (_) => onTap(),
    selectedColor: AppColors.roadikYellow,
    backgroundColor: const Color(0xFF1B202B),
    side: const BorderSide(color: Color(0xFF2B3344)),
    showCheckmark: false,
    labelStyle: TextStyle(
      color: selected ? Colors.black : Colors.white70,
      fontSize: 10.5.sp,
      fontWeight: FontWeight.w600,
    ),
  );

  Widget _empty(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: 46.h),
    child: Column(
      children: [
        Icon(Icons.inbox_outlined, color: Colors.white38, size: 34.sp),
        SizedBox(height: 10.h),
        Text(
          AppStrings.noDataAvailable.tr(context),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70),
        ),
      ],
    ),
  );

  Future<void> _showLeadActions(BuildContext context, DemoLead lead) async {
    final cubit = context.read<MerchantDemoCubit>();
    var activeLead = lead;
    final replyController = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF14171E),
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              18.w,
              8.h,
              18.w,
              MediaQuery.viewInsetsOf(sheetContext).bottom + 20.h,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activeLead.customerName.tr(context),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    activeLead.contextLabel.tr(context),
                    style: const TextStyle(color: Colors.white60),
                  ),
                  SizedBox(height: 16.h),
                  _MessageBubble(
                    label: activeLead.customerName.tr(context),
                    message: activeLead.message.tr(context),
                    isBusiness: false,
                  ),
                  if (activeLead.sellerReply.isNotEmpty) ...[
                    SizedBox(height: 10.h),
                    _MessageBubble(
                      label: AppStrings.sellerReplyLabel.tr(context),
                      message: activeLead.sellerReply.tr(context),
                      isBusiness: true,
                    ),
                  ],
                  if (activeLead.status != DemoLeadStatus.done) ...[
                    SizedBox(height: 16.h),
                    Text(
                      AppStrings.replyToCustomer.tr(context),
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 7.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: replyController,
                            minLines: 1,
                            maxLines: 3,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: AppStrings.sellerReplyHint.tr(context),
                              hintStyle: const TextStyle(color: Colors.white54),
                              filled: true,
                              fillColor: const Color(0xFF1B202B),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.r),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: EdgeInsets.all(12.r),
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        IconButton.filled(
                          tooltip: AppStrings.sendLeadReply.tr(context),
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.roadikYellow,
                            foregroundColor: Colors.black,
                          ),
                          onPressed: () async {
                            final reply = replyController.text.trim();
                            if (reply.isEmpty) return;
                            await cubit.replyToLead(
                              lead: activeLead,
                              reply: reply,
                            );
                            if (!sheetContext.mounted) return;
                            setSheetState(() {
                              activeLead = activeLead.copyWith(
                                sellerReply: reply,
                                status: DemoLeadStatus.replied,
                              );
                              replyController.clear();
                            });
                          },
                          icon: const Icon(Icons.send_rounded),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),
                    Text(
                      AppStrings.leadStatusAction.tr(context),
                      style: TextStyle(color: Colors.white60, fontSize: 12.sp),
                    ),
                    if (activeLead.status == DemoLeadStatus.replied)
                      _statusAction(
                        sheetContext,
                        cubit,
                        activeLead,
                        DemoLeadStatus.negotiating,
                        AppStrings.leadStatusNegotiating,
                      ),
                    _statusAction(
                      sheetContext,
                      cubit,
                      activeLead,
                      DemoLeadStatus.done,
                      AppStrings.leadStatusDone,
                    ),
                  ] else
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: Color(0xFF34D399),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            AppStrings.leadStatusDone.tr(context),
                            style: const TextStyle(color: Color(0xFF34D399)),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    replyController.dispose();
  }

  Widget _statusAction(
    BuildContext context,
    MerchantDemoCubit cubit,
    DemoLead lead,
    DemoLeadStatus status,
    String label,
  ) => ListTile(
    contentPadding: EdgeInsets.zero,
    minLeadingWidth: 28.w,
    leading: const Icon(
      Icons.arrow_forward_rounded,
      color: AppColors.roadikYellow,
    ),
    title: Text(label.tr(context), style: const TextStyle(color: Colors.white)),
    onTap: () async {
      Navigator.pop(context);
      await cubit.updateLeadStatus(lead.id, status);
    },
  );
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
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

class _LeadCard extends StatelessWidget {
  const _LeadCard({required this.lead, required this.onTap});

  final DemoLead lead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusLabel = switch (lead.status) {
      DemoLeadStatus.waiting => AppStrings.leadStatusWaiting,
      DemoLeadStatus.replied => AppStrings.leadStatusReplied,
      DemoLeadStatus.negotiating => AppStrings.leadStatusNegotiating,
      DemoLeadStatus.done => AppStrings.leadStatusDone,
    };
    final sourceLabel = lead.source == DemoLeadSource.reel
        ? AppStrings.leadSourceReel
        : AppStrings.leadSourceProfile;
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
                    _Tag(label: statusLabel, color: statusColor),
                    _Tag(label: sourceLabel, color: Colors.white70),
                    _Tag(
                      label: AppStrings.leadChannelChat,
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

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color});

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

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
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
