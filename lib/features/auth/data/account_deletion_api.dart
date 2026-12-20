import 'package:dio/dio.dart';
import 'package:roadik/core/constants/end_points.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_response_parser.dart';

/// Response of `POST /api/v1/account/deletion/request-otp`.
class AccountDeletionOtpResult {
  const AccountDeletionOtpResult({
    required this.channel,
    required this.maskedDestination,
    required this.message,
  });

  /// `'email'` or `'phone'`
  final String channel;
  final String maskedDestination;
  final String message;

  bool get isPhone => channel.toLowerCase() == 'phone';

  factory AccountDeletionOtpResult.fromJson(Map<String, dynamic> raw) {
    final data = raw['data'] is Map
        ? Map<String, dynamic>.from(raw['data'] as Map)
        : raw;
    return AccountDeletionOtpResult(
      channel: (data['channel']?.toString() ?? 'email').trim().toLowerCase(),
      maskedDestination: (data['masked_destination']?.toString() ?? '').trim(),
      message: (raw['message']?.toString() ?? '').trim(),
    );
  }
}

/// Response of `DELETE /api/v1/account`.
class AccountDeletionResult {
  const AccountDeletionResult({
    required this.deleted,
    required this.message,
  });

  final bool deleted;
  final String message;

  factory AccountDeletionResult.fromJson(Map<String, dynamic> raw) {
    final data = raw['data'] is Map
        ? Map<String, dynamic>.from(raw['data'] as Map)
        : const <String, dynamic>{};
    return AccountDeletionResult(
      deleted: data['deleted'] == true,
      message: (raw['message']?.toString() ?? '').trim(),
    );
  }
}

/// Structured exception preserving Laravel validation field errors (`otp`,
/// `confirmation`), rate-limit (`429`), auth (`401`), and network failures.
class AccountDeletionApiException implements Exception {
  const AccountDeletionApiException({
    required this.message,
    this.statusCode,
    this.otpError,
    this.confirmationError,
    this.isNetworkError = false,
  });

  final String message;
  final int? statusCode;
  final String? otpError;
  final String? confirmationError;
  final bool isNetworkError;

  bool get isUnauthorized => statusCode == 401;
  bool get isRateLimited => statusCode == 429;
  bool get isValidationError => statusCode == 422;

  @override
  String toString() => message;
}

/// Client for the live Sanctum account-deletion flow:
/// 1. `POST /api/v1/account/deletion/request-otp` (no body)
/// 2. `DELETE /api/v1/account` with `{ "otp": "123456", "confirmation": "DELETE" }`
class AccountDeletionApi {
  AccountDeletionApi({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<AccountDeletionOtpResult> requestOtp() async {
    try {
      final response = await _apiClient.post(
        AppEndPoints.accountDeletionRequestOtpEndPoint,
      );
      final map = _asMap(response.data);
      if (map['status'] == false) {
        throw _fromPayload(map, statusCode: response.statusCode ?? 422);
      }
      return AccountDeletionOtpResult.fromJson(map);
    } on AccountDeletionApiException {
      rethrow;
    } on DioException catch (error) {
      throw _fromDioException(error);
    } catch (_) {
      throw const AccountDeletionApiException(
        message: 'تعذر إرسال رمز التأكيد، يرجى المحاولة مرة أخرى.',
        isNetworkError: true,
      );
    }
  }

  Future<AccountDeletionResult> confirmDelete({
    required String otp,
    required String confirmation,
  }) async {
    try {
      final response = await _apiClient.delete(
        AppEndPoints.accountDeleteEndPoint,
        data: {
          'otp': otp.trim(),
          'confirmation': confirmation.trim(),
        },
      );
      final map = _asMap(response.data);
      if (map['status'] == false) {
        throw _fromPayload(map, statusCode: response.statusCode ?? 422);
      }
      final result = AccountDeletionResult.fromJson(map);
      if (!result.deleted) {
        throw AccountDeletionApiException(
          message: result.message.isNotEmpty
              ? result.message
              : 'تعذر تأكيد حذف الحساب، يرجى المحاولة مرة أخرى.',
          statusCode: response.statusCode,
        );
      }
      return result;
    } on AccountDeletionApiException {
      rethrow;
    } on DioException catch (error) {
      throw _fromDioException(error);
    } catch (_) {
      throw const AccountDeletionApiException(
        message: 'تعذر الاتصال بالخادم، يرجى المحاولة مرة أخرى.',
        isNetworkError: true,
      );
    }
  }

  AccountDeletionApiException _fromDioException(DioException error) {
    final statusCode = error.response?.statusCode;
    final isNetwork =
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError ||
        statusCode == null;

    if (error.response?.data is Map) {
      return _fromPayload(
        _asMap(error.response!.data),
        statusCode: statusCode,
        isNetwork: false,
      );
    }

    final parsed = ApiResponseParser.exceptionFromDio(error);
    return AccountDeletionApiException(
      message: parsed.message,
      statusCode: statusCode,
      isNetworkError: isNetwork,
    );
  }

  AccountDeletionApiException _fromPayload(
    Map<String, dynamic> payload, {
    int? statusCode,
    bool isNetwork = false,
  }) {
    final errors = payload['errors'] is Map
        ? Map<String, dynamic>.from(payload['errors'] as Map)
        : const <String, dynamic>{};
    final otpError = _firstFieldError(errors['otp']);
    final confirmationError = _firstFieldError(errors['confirmation']);
    final rawMessage = (payload['message']?.toString() ?? '').trim();
    final message = rawMessage.isNotEmpty
        ? rawMessage
        : (otpError ??
              confirmationError ??
              'تعذر إتمام الطلب، يرجى التحقق والمحاولة مرة أخرى.');

    return AccountDeletionApiException(
      message: message,
      statusCode: statusCode,
      otpError: otpError,
      confirmationError: confirmationError,
      isNetworkError: isNetwork,
    );
  }

  static String? _firstFieldError(dynamic value) {
    if (value is List && value.isNotEmpty) {
      final text = value.first?.toString().trim() ?? '';
      return text.isNotEmpty ? text : null;
    }
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return null;
  }

  static Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return const <String, dynamic>{};
  }
}
