class ApiEnvelope<T> {
  final bool status;
  final String message;
  final T? data;
  final dynamic errors;
  final Map<String, dynamic>? meta;

  const ApiEnvelope({
    required this.status,
    required this.message,
    required this.data,
    required this.errors,
    required this.meta,
  });

  factory ApiEnvelope.fromJson(
    Map<String, dynamic> json, {
    T Function(dynamic data)? parser,
  }) {
    return ApiEnvelope<T>(
      status: json['status'] == true,
      message: json['message']?.toString() ?? '',
      data: parser != null ? parser(json['data']) : json['data'] as T?,
      errors: json['errors'],
      meta: json['meta'] is Map<String, dynamic>
          ? json['meta'] as Map<String, dynamic>
          : (json['meta'] is Map ? Map<String, dynamic>.from(json['meta']) : null),
    );
  }

  String? get guestToken {
    final value = meta?['guest_token'];
    if (value is String && value.isNotEmpty) {
      return value;
    }
    return null;
  }
}

