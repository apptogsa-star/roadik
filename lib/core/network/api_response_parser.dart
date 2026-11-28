import 'dart:io';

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
    final serverMessage = payload['message']?.toString();

    String resolvedMessage;
    if (serverMessage != null && serverMessage.trim().isNotEmpty) {
      resolvedMessage = serverMessage;
    } else {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          resolvedMessage = 'انتهت مهلة الاتصال بالخادم، يرجى المحاولة مرة أخرى';
          break;
        case DioExceptionType.connectionError:
          resolvedMessage =
              'تعذر الاتصال بالخادم، يرجى التحقق من اتصالك بالإنترنت';
          break;
        case DioExceptionType.cancel:
          resolvedMessage = 'تم إلغاء الطلب';
          break;
        default:
          final rawMsg = error.message ?? '';
          if (error.error is SocketException ||
              rawMsg.contains('SocketException') ||
              rawMsg.contains('Failed host lookup') ||
              rawMsg.contains('Network is unreachable')) {
            resolvedMessage =
                'تعذر الاتصال بالخادم، يرجى التحقق من اتصالك بالإنترنت';
          } else {
            resolvedMessage = error.message ?? fallbackMessage;
          }
      }
    }

    return ApiException(
      statusCode: response?.statusCode,
      message: resolvedMessage,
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
