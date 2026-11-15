enum ReelReportReason {
  abusiveContent,
  fraudOrScam,
  misleadingInformation,
  policyViolation,
  other,
}

class ReelReportDraft {
  final ReelReportReason? reason;
  final String details;

  const ReelReportDraft({this.reason, this.details = ''});

  bool get canSubmit => reason != null;

  ReelReportDraft withReason(ReelReportReason value) =>
      ReelReportDraft(reason: value, details: details);

  ReelReportDraft withDetails(String value) =>
      ReelReportDraft(reason: reason, details: value);
}
