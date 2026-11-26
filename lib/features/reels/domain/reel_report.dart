enum ContentReportTarget {
  reel,
  business,
  seller,
}

enum ReelReportReason {
  abusiveContent,
  fraudOrScam,
  misleadingInformation,
  policyViolation,
  other,
}

extension ReelReportReasonX on ReelReportReason {
  String get apiValue => switch (this) {
    ReelReportReason.abusiveContent => 'offensive',
    ReelReportReason.fraudOrScam => 'fraud',
    ReelReportReason.misleadingInformation => 'misleading',
    ReelReportReason.policyViolation => 'policy',
    ReelReportReason.other => 'other',
  };
}

class ReportReasonItem {
  final String key;
  final String label;

  const ReportReasonItem({required this.key, required this.label});

  factory ReportReasonItem.fromJson(dynamic json) {
    if (json is String) {
      return ReportReasonItem(key: json, label: json);
    }
    if (json is Map) {
      final key = json['value']?.toString() ??
          json['key']?.toString() ??
          json['id']?.toString() ??
          json['reason']?.toString() ??
          '';
      final label = json['label']?.toString() ??
          json['label_ar']?.toString() ??
          json['name']?.toString() ??
          json['title']?.toString() ??
          key;
      return ReportReasonItem(key: key, label: label);
    }
    return const ReportReasonItem(key: '', label: '');
  }
}

class ContentReportResult {
  final bool success;
  final String? message;
  final String? redirectBusinessSlug;
  final bool isValidationError;

  const ContentReportResult({
    required this.success,
    this.message,
    this.redirectBusinessSlug,
    this.isValidationError = false,
  });
}

class ReelReportDraft {
  final ReelReportReason? reason;
  final String? rawReason;
  final String details;

  const ReelReportDraft({
    this.reason,
    this.rawReason,
    this.details = '',
  });

  bool get canSubmit =>
      reason != null || (rawReason != null && rawReason!.trim().isNotEmpty);

  String get effectiveReason =>
      rawReason ?? reason?.apiValue ?? 'other';

  ReelReportDraft withReason(ReelReportReason value) =>
      ReelReportDraft(reason: value, rawReason: null, details: details);

  ReelReportDraft withRawReason(String value) =>
      ReelReportDraft(reason: null, rawReason: value, details: details);

  ReelReportDraft withDetails(String value) =>
      ReelReportDraft(reason: reason, rawReason: rawReason, details: value);
}

typedef ContentReportDraft = ReelReportDraft;

