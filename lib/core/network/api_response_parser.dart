import 'package:dio/dio.dart';

import 'api_envelope.dart';
import 'api_exception.dart';

class ApiResponseParser {
  const ApiResponseParser._();

  static ApiEnvelope<T> envelope<T>(
    Response response, {
    T Function(dynamic data)? parser,
  }) {
    final payload = _asMap(response.data);
    return ApiEnvelope<T>.fromJson(payload, parser: parser);
  }

  static T requireData<T>(
    Response response, {
    required T Function(dynamic data) parser,
    String fallbackMessage = 'Invalid response structure',
  }) {
    final envelope = thisEnvelope<T>(response, parser: parser);
    if (!envelope.status) {
      throw ApiException(
        statusCode: response.statusCode,
        message: envelope.message.isNotEmpty ? envelope.message : fallbackMessage,
        errors: envelope.errors,
        meta: envelope.meta,
      );
    }
    if (envelope.data == null) {
      throw ApiException(
        statusCode: response.statusCode,
        message: fallbackMessage,
        errors: envelope.errors,
        meta: envelope.meta,
      );
    }
    return envelope.data as T;
  }

  static ApiEnvelope<T> thisEnvelope<T>(
    Response response, {
    T Function(dynamic data)? parser,
  }) {
    final payload = _asMap(response.data);
    return ApiEnvelope<T>.fromJson(payload, parser: parser);
  }

  static ApiException exceptionFromDio(
    DioException error, {
    String fallbackMessage = 'Request failed',
  }) {
    final response = error.response;
    final payload = _asMap(response?.data);
    return ApiException(
      statusCode: response?.statusCode,
      message: payload['message']?.toString() ?? error.message ?? fallbackMessage,
      errors: payload['errors'],
      meta: payload['meta'] is Map
          ? Map<String, dynamic>.from(payload['meta'] as Map)
          : null,
    );
  }

  static Map<String, dynamic> _asMap(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    return <String, dynamic>{};
  }
}
