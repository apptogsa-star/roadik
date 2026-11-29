import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/app_toast.dart';
import 'package:roadik/features/merchant_flow/domain/entities/merchant_demo_models.dart';
import 'package:roadik/features/merchant_flow/presentation/cubit/merchant_demo_cubit.dart';
import 'package:roadik/features/merchant_flow/presentation/cubit/merchant_demo_state.dart';
import 'package:roadik/core/widgets/main_appbar.dart';

class MyServiceRequestsScreen extends StatelessWidget {
  const MyServiceRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: MainAppbar(
        title: AppStringsCatalog03.myServiceRequests.tr(context),
        backBtn: true,
        showBottomBorder: true,
      ),
      body: SafeArea(
        child: BlocBuilder<MerchantDemoCubit, MerchantDemoState>(
          builder: (context, state) {
            final requests =
                state.leads.where((lead) => lead.isCustomerRequest).toList()
                  ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
            return ListView(
              padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 24.h),
              children: [
                if (state.isLoading && !state.isLoaded)
                  Shimmer.fromColors(
                    baseColor: const Color(0xFF141720),
                    highlightColor: const Color(0xFF262C3A),
                    child: Column(
                      children: List.generate(
                        3,
                        (index) => Container(
                          height: 100.h,
                          margin: EdgeInsets.only(bottom: 12.h),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                        ),
                      ),
                    ),
                  )
                else if (requests.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 42.h),
                    child: Center(
                      child: Text(
                        AppStringsCatalog03.noServiceRequests.tr(context),
                        style: TextStyle(color: colors.textSecondary),
                      ),
                    ),
                  )
                else
                  ...requests.map(
                    (request) => _RequestCard(request: request),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request});

  final DemoLead request;

  String _statusText(BuildContext context) => switch (request.status) {
    DemoLeadStatus.waiting => AppStringsCatalog02.leadStatusWaiting.tr(context),
    DemoLeadStatus.replied => AppStringsCatalog02.leadStatusReplied.tr(context),
    DemoLeadStatus.negotiating => AppStringsCatalog02.leadStatusNegotiating.tr(context),
    DemoLeadStatus.done => AppStringsCatalog02.leadStatusDone.tr(context),
  };

  @override
  Widget build(BuildContext context) => Container(
    margin: EdgeInsets.only(bottom: 10.h),
    padding: EdgeInsets.all(14.r),
    decoration: BoxDecoration(
      color: const Color(0xFF14171E),
      borderRadius: BorderRadius.circular(14.r),
      border: Border.all(color: const Color(0xFF262C3A)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                request.contextLabel,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: const Color(0xFF252B36),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                _statusText(context),
                style: TextStyle(color: Colors.white70, fontSize: 10.sp),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Text(
          request.message,
          style: TextStyle(color: Colors.white70, fontSize: 12.sp, height: 1.4),
        ),
        if (request.sellerReply.isNotEmpty) ...[
          SizedBox(height: 12.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: const Color(0xFF20231B),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStringsCatalog02.sellerReplyLabel.tr(context),
                  style: TextStyle(
                    color: AppColors.roadikYellow,
                    fontSize: 10.5.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  request.sellerReply.tr(context),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.sp,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
        if (request.status == DemoLeadStatus.done) ...[
          SizedBox(height: 12.h),
          if (request.rating == null)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _rate(context),
                icon: const Icon(Icons.star_outline_rounded),
                label: Text(AppStringsCatalog03.rateService.tr(context)),
              ),
            )
          else
            Row(
              children: [
                ...List.generate(
                  5,
                  (index) => Icon(
                    index < request.rating!
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: AppColors.roadikYellow,
                    size: 17.sp,
                  ),
                ),
                if (request.review.isNotEmpty) ...[
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      request.review,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white60, fontSize: 11.sp),
                    ),
                  ),
                ],
              ],
            ),
        ] else ...[
          SizedBox(height: 10.h),
          Text(
            AppStringsCatalog03.ratingAfterCompletion.tr(context),
            style: TextStyle(color: Colors.white38, fontSize: 10.5.sp),
          ),
        ],
      ],
    ),
  );

  Future<void> _rate(BuildContext context) async {
    var rating = 5;
    final reviewController = TextEditingController();
    final result = await showDialog<(int, String)?>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF14171E),
          title: Text(
            AppStringsCatalog03.rateService.tr(context),
            style: const TextStyle(color: Colors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (index) => IconButton(
                    onPressed: () => setDialogState(() => rating = index + 1),
                    icon: Icon(
                      index < rating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: AppColors.roadikYellow,
                    ),
                  ),
                ),
              ),
              TextField(
                controller: reviewController,
                maxLines: 3,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: AppStringsCatalog03.serviceReviewHint.tr(context),
                  hintStyle: const TextStyle(color: Colors.white54),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(AppStringsCatalog02.cancel.tr(context)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, (
                rating,
                reviewController.text.trim(),
              )),
              child: Text(AppStringsCatalog06.submitReviewBtnLabel.tr(context)),
            ),
          ],
        ),
      ),
    );
    reviewController.dispose();
    if (result == null || !context.mounted) return;
    await context.read<MerchantDemoCubit>().rateLead(
      lead: request,
      rating: result.$1,
      review: result.$2,
    );
    if (!context.mounted) return;
    AppToast.showSuccess(
      context,
      AppStringsCatalog03.ratingSaved.tr(context),
    );
  }
}
