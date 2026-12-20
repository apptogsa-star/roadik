import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/reels/data/feed_api.dart';
import 'package:roadik/features/reels/domain/reel_report.dart';
import 'package:roadik/injection_container.dart';

class ReelReportSheet extends StatefulWidget {
  final ContentReportTarget target;
  final String? targetTitle;
  final String? targetDescription;
  final FeedApi? feedApi;

  const ReelReportSheet({
    super.key,
    this.target = ContentReportTarget.reel,
    this.targetTitle,
    this.targetDescription,
    this.feedApi,
  });

  @override
  State<ReelReportSheet> createState() => _ReelReportSheetState();
}

typedef ContentReportSheet = ReelReportSheet;

class _ReelReportSheetState extends State<ReelReportSheet> {
  final TextEditingController _detailsController = TextEditingController();
  ReelReportReason? _reason;
  String? _rawReasonKey;
  List<ReportReasonItem> _dynamicReasons = const [];

  @override
  void initState() {
    super.initState();
    _fetchDynamicReasons();
  }

  Future<void> _fetchDynamicReasons() async {
    try {
      final api =
          widget.feedApi ?? (sl.isRegistered<FeedApi>() ? sl<FeedApi>() : null);
      if (api != null) {
        final reasons = await api.getReportReasons();
        if (mounted && reasons.isNotEmpty) {
          setState(() => _dynamicReasons = reasons);
        }
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  String _label(ReelReportReason reason) => switch (reason) {
    ReelReportReason.abusiveContent => AppStringsCatalog06.reportAbusiveContent,
    ReelReportReason.fraudOrScam => AppStringsCatalog06.reportFraudOrScam,
    ReelReportReason.misleadingInformation =>
      AppStringsCatalog06.reportMisleadingInformation,
    ReelReportReason.policyViolation =>
      AppStringsCatalog06.reportPolicyViolation,
    ReelReportReason.other => AppStringsCatalog06.reportOther,
  };

  String _reasonLabel(ReelReportReason reason, BuildContext context) {
    for (final dyn in _dynamicReasons) {
      if (dyn.key == reason.apiValue && dyn.label.trim().isNotEmpty) {
        return dyn.label;
      }
    }
    return _label(reason).tr(context);
  }

  String get _title =>
      widget.targetTitle ??
      switch (widget.target) {
        ContentReportTarget.reel => AppStringsCatalog06.reportReel,
        ContentReportTarget.business => AppStringsCatalog06.reportBusiness,
        ContentReportTarget.seller => AppStringsCatalog06.reportSeller,
      };

  String get _description =>
      widget.targetDescription ??
      switch (widget.target) {
        ContentReportTarget.reel => AppStringsCatalog06.reportReelDescription,
        ContentReportTarget.business =>
          AppStringsCatalog06.reportBusinessDescription,
        ContentReportTarget.seller =>
          AppStringsCatalog06.reportSellerDescription,
      };

  @override
  Widget build(BuildContext context) {
    final draft = ReelReportDraft(
      reason: _reason,
      rawReason: _rawReasonKey,
      details: _detailsController.text.trim(),
    );
    final c = AppColors.of(context);

    return Material(
      color: c.surface,
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      child: SafeArea(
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
                      color: c.borderLight,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _title.tr(context),
                        style: TextStyle(
                          color: c.textPrimary,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        color: c.textMuted,
                        size: 22.r,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                SizedBox(height: 5.h),
                Text(
                  _description.tr(context),
                  style: TextStyle(color: c.textMuted, fontSize: 12.sp),
                ),
                SizedBox(height: 12.h),
                Text(
                  AppStringsCatalog06.reportReasonRequired.tr(context),
                  style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4.h),
                RadioGroup<ReelReportReason>(
                  groupValue: _reason,
                  onChanged: (value) {
                    setState(() {
                      _reason = value;
                      _rawReasonKey = value?.apiValue;
                    });
                  },
                  child: Column(
                    children: ReelReportReason.values.map((reason) {
                      return RadioListTile<ReelReportReason>(
                        key: ValueKey('reel-report-reason-${reason.name}'),
                        value: reason,
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        activeColor: Theme.of(context).colorScheme.primary,
                        title: Text(
                          _reasonLabel(reason, context),
                          style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 13.sp,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                TextField(
                  key: const ValueKey('reel-report-details'),
                  controller: _detailsController,
                  maxLines: 3,
                  maxLength: 1000,
                  style: TextStyle(color: c.textPrimary, fontSize: 13.sp),
                  decoration: InputDecoration(
                    labelText: AppStringsCatalog06.reportDetailsOptional.tr(
                      context,
                    ),
                    labelStyle: TextStyle(color: c.textMuted),
                    filled: true,
                    fillColor: c.inputBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: BorderSide(color: c.inputBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: BorderSide(color: c.inputBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    isDense: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                SizedBox(height: 12.h),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const ValueKey('reel-report-submit'),
                    onPressed: draft.canSubmit
                        ? () => Navigator.pop(context, draft)
                        : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    child: Text(
                      AppStringsCatalog06.submitReport.tr(context),
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
