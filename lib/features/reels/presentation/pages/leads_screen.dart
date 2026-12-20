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
import 'package:roadik/features/reels/presentation/widgets/leads_components.dart';


class LeadsScreen extends StatefulWidget {
  const LeadsScreen({super.key});

  @override
  State<LeadsScreen> createState() => _LeadsScreenState();
}

class _LeadsScreenState extends State<LeadsScreen> {
  DemoLeadStatus? _status;
  DemoLeadSource? _source;

  void _updateLeadFilter(VoidCallback update) => setState(update);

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
                        AppStringsCatalog02.leads.tr(context),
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
                            AppStringsCatalog02.demoDataNotice.tr(context),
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
                            child: LeadSummaryItem(
                              label: AppStringsCatalog03.waitingForReply,
                              value: waiting,
                              color: AppColors.roadikYellow,
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: LeadSummaryItem(
                              label: AppStringsCatalog03.completedDeals,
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
                          (lead) => LeadCard(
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


  // --- Merged from leads_filters.part.dart ---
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
          AppStringsCatalog03.filterBy.tr(context),
          style: TextStyle(color: Colors.white70, fontSize: 12.sp),
        ),
        SizedBox(height: 9.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            _filterChip(
              context,
              label: AppStringsCatalog02.allLeadStatuses,
              selected: _status == null,
              onTap: () => _updateLeadFilter(() => _status = null),
            ),
            _filterChip(
              context,
              label: AppStringsCatalog02.leadStatusWaiting,
              selected: _status == DemoLeadStatus.waiting,
              onTap: () =>
                  _updateLeadFilter(() => _status = DemoLeadStatus.waiting),
            ),
            _filterChip(
              context,
              label: AppStringsCatalog02.leadStatusReplied,
              selected: _status == DemoLeadStatus.replied,
              onTap: () =>
                  _updateLeadFilter(() => _status = DemoLeadStatus.replied),
            ),
            _filterChip(
              context,
              label: AppStringsCatalog02.leadStatusNegotiating,
              selected: _status == DemoLeadStatus.negotiating,
              onTap: () =>
                  _updateLeadFilter(() => _status = DemoLeadStatus.negotiating),
            ),
            _filterChip(
              context,
              label: AppStringsCatalog02.leadStatusDone,
              selected: _status == DemoLeadStatus.done,
              onTap: () =>
                  _updateLeadFilter(() => _status = DemoLeadStatus.done),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        CustomDropdown<DemoLeadSource?>(
          value: _source,
          hint: AppStringsCatalog02.allLeadSources.tr(context),
          sheetTitle: AppStringsCatalog02.allLeadSources.tr(context),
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
              label: AppStringsCatalog02.allLeadSources.tr(context),
            ),
            RoadikDropdownItem<DemoLeadSource?>(
              value: DemoLeadSource.reel,
              label: AppStringsCatalog02.leadSourceReel.tr(context),
            ),
            RoadikDropdownItem<DemoLeadSource?>(
              value: DemoLeadSource.profile,
              label: AppStringsCatalog02.leadSourceProfile.tr(context),
            ),
          ],
          onChanged: (value) => _updateLeadFilter(() => _source = value),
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
          AppStringsCatalog06.noDataAvailable.tr(context),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70),
        ),
      ],
    ),
  );

  // --- Merged from leads_actions.part.dart ---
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
                  LeadMessageBubble(
                    label: activeLead.customerName.tr(context),
                    message: activeLead.message.tr(context),
                    isBusiness: false,
                  ),
                  if (activeLead.sellerReply.isNotEmpty) ...[
                    SizedBox(height: 10.h),
                    LeadMessageBubble(
                      label: AppStringsCatalog02.sellerReplyLabel.tr(context),
                      message: activeLead.sellerReply.tr(context),
                      isBusiness: true,
                    ),
                  ],
                  if (activeLead.status != DemoLeadStatus.done) ...[
                    SizedBox(height: 16.h),
                    Text(
                      AppStringsCatalog02.replyToCustomer.tr(context),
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
                              hintText: AppStringsCatalog02.sellerReplyHint.tr(
                                context,
                              ),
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
                          tooltip: AppStringsCatalog02.sendLeadReply.tr(
                            context,
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.primary,
                            foregroundColor: Theme.of(context).colorScheme.onPrimary,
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
                      AppStringsCatalog02.leadStatusAction.tr(context),
                      style: TextStyle(color: Colors.white60, fontSize: 12.sp),
                    ),
                    if (activeLead.status == DemoLeadStatus.replied)
                      _statusAction(
                        sheetContext,
                        cubit,
                        activeLead,
                        DemoLeadStatus.negotiating,
                        AppStringsCatalog02.leadStatusNegotiating,
                      ),
                    _statusAction(
                      sheetContext,
                      cubit,
                      activeLead,
                      DemoLeadStatus.done,
                      AppStringsCatalog02.leadStatusDone,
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
                            AppStringsCatalog02.leadStatusDone.tr(context),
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
