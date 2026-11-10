class ApiException implements Exception {
  final int? statusCode;
  final String message;
  final dynamic errors;

  const ApiException({
    required this.message,
    this.statusCode,
    this.errors,
  });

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

