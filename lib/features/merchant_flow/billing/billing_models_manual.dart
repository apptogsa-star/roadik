class ManualPaymentAccount {
  const ManualPaymentAccount({
    required this.id,
    required this.type,
    required this.displayName,
    required this.primaryValue,
    this.secondaryValue,
    this.deepLink,
    this.instructions,
  });

  final int id;
  final String type;
  final String displayName;
  final String primaryValue;
  final String? secondaryValue;
  final String? deepLink;
  final String? instructions;

  factory ManualPaymentAccount.fromJson(
    Map<String, dynamic> json, {
    String fallbackType = '',
  }) {
    final id = _intOrNull(json['id'] ?? json['account_id']);
    if (id == null) {
      throw const FormatException('Manual payment account id is missing');
    }
    return ManualPaymentAccount(
      id: id,
      type: _text(json['type']) ?? fallbackType,
      displayName: _text(json['display_name']) ?? '',
      primaryValue: _text(json['primary_value']) ?? '',
      secondaryValue: _text(json['secondary_value']),
      deepLink: _text(json['deep_link']),
      instructions: _text(json['instructions']),
    );
  }
}

class ManualPaymentMethodGroup {
  const ManualPaymentMethodGroup({
    required this.type,
    required this.label,
    required this.accounts,
  });

  final String type;
  final String label;
  final List<ManualPaymentAccount> accounts;

  factory ManualPaymentMethodGroup.fromJson(Map<String, dynamic> json) {
    final type = _text(json['type']) ?? '';
    final rawAccounts = json['accounts'];
    final accounts = rawAccounts is List
        ? rawAccounts
              .whereType<Map>()
              .map(
                (item) => ManualPaymentAccount.fromJson(
                  Map<String, dynamic>.from(item),
                  fallbackType: type,
                ),
              )
              .toList()
        : const <ManualPaymentAccount>[];
    return ManualPaymentMethodGroup(
      type: type,
      label: _text(json['label']) ?? type,
      accounts: accounts,
    );
  }
}

class ManualPaymentMethodsResponse {
  const ManualPaymentMethodsResponse({
    required this.gateway,
    required this.methods,
  });

  final String gateway;
  final List<ManualPaymentMethodGroup> methods;

  factory ManualPaymentMethodsResponse.fromJson(Map<String, dynamic> json) {
    final rawMethods = json['methods'];
    final methods = rawMethods is List
        ? rawMethods
              .whereType<Map>()
              .map(
                (item) => ManualPaymentMethodGroup.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .where((group) => group.accounts.isNotEmpty)
              .toList()
        : const <ManualPaymentMethodGroup>[];
    return ManualPaymentMethodsResponse(
      gateway: _text(json['gateway']) ?? 'manual',
      methods: methods,
    );
  }
}

class ManualPaymentBroadcastInfo {
  const ManualPaymentBroadcastInfo({
    this.channel,
    this.channelName,
    this.event,
  });

  final String? channel;
  final String? channelName;
  final String? event;

  factory ManualPaymentBroadcastInfo.fromJson(Map<String, dynamic> json) =>
      ManualPaymentBroadcastInfo(
        channel: _text(json['channel']),
        channelName: _text(json['channel_name']),
        event: _text(json['event']),
      );
}

class ManualPaymentStatus {
  const ManualPaymentStatus({
    required this.paymentId,
    required this.flow,
    required this.status,
    required this.reviewStatus,
    required this.reviewStatusLabel,
    required this.amountFormatted,
    required this.currency,
    required this.purchaseSummary,
    required this.receiptUploaded,
    required this.canSelectAccount,
    required this.canUploadReceipt,
    this.account,
    this.rejectReason,
    this.receiptAttemptsRemaining,
    this.broadcast,
  });

  final int paymentId;
  final String flow;
  final String status;
  final String reviewStatus;
  final String reviewStatusLabel;
  final String amountFormatted;
  final String currency;
  final String purchaseSummary;
  final ManualPaymentAccount? account;
  final String? rejectReason;
  final bool receiptUploaded;
  final int? receiptAttemptsRemaining;
  final bool canSelectAccount;
  final bool canUploadReceipt;
  final ManualPaymentBroadcastInfo? broadcast;

  bool get isApproved =>
      status.toLowerCase() == 'paid' ||
      reviewStatus.toLowerCase() == 'approved';

  bool get isFailed => status.toLowerCase() == 'failed';

  bool get isUnderReview =>
      !isApproved && !isFailed && reviewStatus.toLowerCase() == 'under_review';

  bool get isRejected =>
      !isApproved && !isFailed && reviewStatus.toLowerCase() == 'rejected';

  bool get needsMethodSelection =>
      !isApproved && !isFailed && !isUnderReview && account == null;

  bool get isAttemptsExhausted =>
      isRejected && !canUploadReceipt && receiptAttemptsRemaining == 0;

  factory ManualPaymentStatus.fromJson(Map<String, dynamic> json) {
    final paymentId = _intOrNull(json['payment_id']);
    if (paymentId == null) {
      throw const FormatException('Manual payment id is missing');
    }
    final amountMap = json['amount'] is Map
        ? Map<String, dynamic>.from(json['amount'] as Map)
        : const <String, dynamic>{};
    final currency = _text(json['currency']) ?? '';
    final amountFormatted =
        _text(amountMap['formatted']) ??
        _text(json['amount_formatted']) ??
        '';
    final rawAccount = json['account'];
    final account = rawAccount is Map
        ? ManualPaymentAccount.fromJson(Map<String, dynamic>.from(rawAccount))
        : null;
    final rawBroadcast = json['broadcast'];
    final broadcast = rawBroadcast is Map
        ? ManualPaymentBroadcastInfo.fromJson(
            Map<String, dynamic>.from(rawBroadcast),
          )
        : null;
    return ManualPaymentStatus(
      paymentId: paymentId,
      flow: _text(json['flow']) ?? 'manual',
      status: _text(json['status']) ?? 'pending',
      reviewStatus: _text(json['review_status']) ?? '',
      reviewStatusLabel: _text(json['review_status_label']) ?? '',
      amountFormatted: amountFormatted,
      currency: currency,
      purchaseSummary: _text(json['purchase_summary']) ?? '',
      account: account,
      rejectReason: _text(json['reject_reason']),
      receiptUploaded: json['receipt_uploaded'] == true,
      receiptAttemptsRemaining: _intOrNull(json['receipt_attempts_remaining']),
      canSelectAccount: json['can_select_account'] == true,
      canUploadReceipt: json['can_upload_receipt'] == true,
      broadcast: broadcast,
    );
  }
}

String? _text(dynamic value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

int? _intOrNull(dynamic value) {
  if (value is int) return value;
  return int.tryParse(value?.toString().trim() ?? '');
}
