class ApiException implements Exception {
  final int? statusCode;
  final String message;
  final dynamic errors;
  final Map<String, dynamic>? meta;

  const ApiException({
    required this.message,
    this.statusCode,
    this.errors,
    this.meta,
  });

  String? get entitlementCode {
    final value = meta?['entitlement_code'];
    return value is String && value.isNotEmpty ? value : null;
  }

  bool get upgradeHint => meta?['upgrade_hint'] == true;

  bool get isGuestTokenError {
    if (statusCode != 422) {
      return false;
    }

    if (errors is Map && (errors as Map).containsKey('guest_token')) {
      return true;
    }

    return message.toLowerCase().contains('guest token');
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}

