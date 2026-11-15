import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/reels/domain/reel_report.dart';

class ReelReportSheet extends StatefulWidget {
  const ReelReportSheet({super.key});

  @override
  State<ReelReportSheet> createState() => _ReelReportSheetState();
}

class _ReelReportSheetState extends State<ReelReportSheet> {
  final TextEditingController _detailsController = TextEditingController();
  ReelReportReason? _reason;

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  String _label(ReelReportReason reason) => switch (reason) {
    ReelReportReason.abusiveContent => AppStrings.reportAbusiveContent,
    ReelReportReason.fraudOrScam => AppStrings.reportFraudOrScam,
    ReelReportReason.misleadingInformation =>
      AppStrings.reportMisleadingInformation,
    ReelReportReason.policyViolation => AppStrings.reportPolicyViolation,
    ReelReportReason.other => AppStrings.reportOther,
  };

  @override
  Widget build(BuildContext context) {
    final draft = ReelReportDraft(
      reason: _reason,
      details: _detailsController.text.trim(),
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground = isDark ? Colors.white : const Color(0xFF171A20);

    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.fromLTRB(18.w, 8.h, 18.w, 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade500,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
              ),
              SizedBox(height: 18.h),
              Text(
                AppStrings.reportReel.tr(context),
                style: TextStyle(
                  color: foreground,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 5.h),
              Text(
                AppStrings.reportReelDescription.tr(context),
                style: TextStyle(
                  color: foreground.withValues(alpha: .65),
                  fontSize: 12.sp,
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                AppStrings.reportReasonRequired.tr(context),
                style: TextStyle(
                  color: foreground,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 4.h),
              RadioGroup<ReelReportReason>(
                groupValue: _reason,
                onChanged: (value) => setState(() => _reason = value),
                child: Column(
                  children: ReelReportReason.values.map((reason) {
                    return RadioListTile<ReelReportReason>(
                      key: ValueKey('reel-report-reason-${reason.name}'),
                      value: reason,
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppColors.roadikRed,
                      title: Text(
                        _label(reason).tr(context),
                        style: TextStyle(color: foreground, fontSize: 13.sp),
                      ),
                    );
                  }).toList(),
                ),
              ),
              TextField(
                key: const ValueKey('reel-report-details'),
                controller: _detailsController,
                maxLines: 3,
                maxLength: 300,
                style: TextStyle(color: foreground, fontSize: 13.sp),
                decoration: InputDecoration(
                  labelText: AppStrings.reportDetailsOptional.tr(context),
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: (_) => setState(() {}),
              ),
              SizedBox(height: 10.h),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const ValueKey('reel-report-submit'),
                  onPressed: draft.canSubmit
                      ? () => Navigator.pop(context, draft)
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.roadikRed,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                  ),
                  child: Text(AppStrings.submitReport.tr(context)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
