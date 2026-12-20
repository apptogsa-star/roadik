import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/constants/end_points.dart';
import 'package:roadik/core/errors/failures.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/utils/media_url_resolver.dart';
import 'package:roadik/features/auth/domain/entities/auth_challenge.dart';
import 'package:roadik/features/auth/domain/entities/login_result.dart';
import 'package:roadik/features/auth/domain/entities/user.dart';

import '../../../../config/shared_preference/shared_preference.dart';

abstract class AuthRemoteDataSource {
  Future<void> requestOtp(AuthChallenge challenge);
  Future<LoginResult> verifyOtp(AuthChallenge challenge, String otp);
  Future<UserModel> getCurrentUser();
  Future<void> logout();
  Future<LoginResult> signInWithGoogle();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;

  AuthRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<void> requestOtp(AuthChallenge challenge) async {
    final path = challenge.isEmail
        ? AppEndPoints.requestOtpEndPoint
        : AppEndPoints.requestPhoneOtpEndPoint;
    final requestData = challenge.isEmail
        ? {'email': challenge.identifier.trim()}
        : {
            'phone': _nationalPhone(challenge),
            'phone_country_iso2': challenge.phoneCountryIso2,
          };

    try {
      final response = await apiClient.post(path, data: requestData);
      final envelope = ApiResponseParser.envelope<void>(response);
      if (!envelope.status) {
        throw AuthFailure(
          envelope.message.isNotEmpty ? envelope.message : 'Failed to send OTP',
        );
      }
    } on DioException catch (e) {
      throw _failureFromDio(e, 'Failed to send OTP');
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<LoginResult> verifyOtp(AuthChallenge challenge, String otp) async {
    final path = challenge.isEmail
        ? AppEndPoints.verifyOtpEndPoint
        : AppEndPoints.verifyPhoneOtpEndPoint;
    final requestData = challenge.isEmail
        ? {
            'email': challenge.identifier.trim(),
            'otp': otp,
            'device_name': _deviceName,
          }
        : {
            'phone': _nationalPhone(challenge),
            'phone_country_iso2': challenge.phoneCountryIso2,
            'otp': otp,
            'device_name': _deviceName,
          };

    try {
      final response = await apiClient.post(path, data: requestData);
      final envelope = ApiResponseParser.thisEnvelope<Map<String, dynamic>>(
        response,
        parser: (value) => Map<String, dynamic>.from(value as Map),
      );

      if (!envelope.status || envelope.data == null) {
        throw AuthFailure(
          envelope.message.isNotEmpty
              ? envelope.message
              : 'Verification failed',
        );
      }

      final payload = envelope.data!;
      final accessToken = _accessToken(payload);
      final rawUser = payload['user'];
      if (accessToken == null || rawUser is! Map) {
        throw AuthFailure(
          envelope.message.isNotEmpty
              ? envelope.message
              : 'Verification failed: missing access token or user',
        );
      }

      final userMap = Map<String, dynamic>.from(rawUser);
      _debugLogAuthPayload('POST $path (verifyOtp)', userMap);
      userMap['token'] = accessToken;
      final user = UserModel.fromJson(userMap);
      await AppPreferences().saveToken(accessToken);
      return LoginSuccess(user);
    } on DioException catch (e) {
      throw _failureFromDio(e, 'Verification failed');
    } on ApiException catch (e) {
      throw AuthFailure(e.message, statusCode: e.statusCode);
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<UserModel> getCurrentUser() async {
    final cancelToken = CancelToken();
    final timeout = Timer(
      const Duration(seconds: 6),
      () => cancelToken.cancel('Session validation timed out'),
    );
    try {
      final response = await apiClient.get(
        AppEndPoints.meEndPoint,
        cancelToken: cancelToken,
        options: Options(receiveTimeout: const Duration(seconds: 6)),
      );
      final envelope = ApiResponseParser.thisEnvelope<Map<String, dynamic>>(
        response,
        parser: (value) => Map<String, dynamic>.from(value as Map),
      );
      if (!envelope.status || envelope.data == null) {
        throw AuthFailure(
          envelope.message.isNotEmpty
              ? envelope.message
              : 'Unable to restore session',
        );
      }

      final data = envelope.data!;
      final rawUser = data['user'] is Map ? data['user'] : data;
      final userMap = Map<String, dynamic>.from(rawUser as Map);
      _debugLogAuthPayload('GET ${AppEndPoints.meEndPoint}', response.data);
      userMap['token'] = AppPreferences().token;
      return UserModel.fromJson(userMap);
    } on DioException catch (e) {
      throw _failureFromDio(e, 'Unable to restore session');
    } on ApiException catch (e) {
      throw AuthFailure(e.message, statusCode: e.statusCode);
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    } finally {
      timeout.cancel();
    }
  }

  @override
  Future<void> logout() async {
    try {
      await apiClient.post(AppEndPoints.logoutEndPoint);
    } on DioException catch (e) {
      throw _failureFromDio(e, 'Logout failed');
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<LoginResult> signInWithGoogle() async {
    try {
      final googleSettings =
          AppBootstrapService.instance.settings.integrations.googleSignIn;
      if (!googleSettings.isConfigured) {
        throw const AuthFailure(AppStringsCatalog06.loginWithGoogleUnavailable);
      }

      final googleUser = await GoogleSignIn.instance.authenticate();
      final googlePhotoUrl = googleUser.photoUrl?.trim();
      final idToken = googleUser.authentication.idToken;
      if (idToken == null) {
        throw const AuthFailure(AppStringsCatalog06.failedToGetIdToken);
      }

      final response = await apiClient.post(
        AppEndPoints.googleLoginEndPoint,
        data: {'id_token': idToken, 'device_name': _deviceName},
      );
      final envelope = ApiResponseParser.thisEnvelope<Map<String, dynamic>>(
        response,
        parser: (value) => Map<String, dynamic>.from(value as Map),
      );
      if (!envelope.status || envelope.data == null) {
        throw AuthFailure(
          envelope.message.isNotEmpty
              ? envelope.message
              : AppStringsCatalog06.failedToLoginWithGoogle,
        );
      }

      final data = envelope.data!;
      final accessToken = _accessToken(data);
      final rawUser = data['user'];
      if (accessToken == null || rawUser is! Map) {
        throw AuthFailure(
          envelope.message.isNotEmpty
              ? envelope.message
              : AppStringsCatalog06.failedToLoginWithGoogle,
        );
      }

      final userMap = Map<String, dynamic>.from(rawUser);
      _debugLogAuthPayload(
        'POST ${AppEndPoints.googleLoginEndPoint}',
        userMap,
      );
      userMap['token'] = accessToken;
      var user = UserModel.fromJson(userMap);
      if ((user.image == null || user.image!.trim().isEmpty) &&
          googlePhotoUrl != null &&
          googlePhotoUrl.isNotEmpty) {
        user = user.copyWith(image: MediaUrlResolver.resolve(googlePhotoUrl));
      }
      await AppPreferences().saveToken(accessToken);
      return LoginSuccess(user);
    } on DioException catch (e) {
      throw _failureFromDio(e, AppStringsCatalog06.failedToLoginWithGoogle);
    } on GoogleSignInException catch (e) {
      throw AuthFailure(e.description ?? AppStringsCatalog06.failedToLoginWithGoogle);
    } catch (e) {
      if (e is Failure) rethrow;
      throw AuthFailure(e.toString());
    }
  }

  void _debugLogAuthPayload(String label, dynamic payload) {
    if (!kDebugMode) return;
    final sanitized = _redactSensitiveAuthFields(payload);
    try {
      debugPrint(
        '[AUTH RESPONSE] $label\n'
        '${const JsonEncoder.withIndent('  ').convert(sanitized)}',
      );
    } catch (_) {
      debugPrint('[AUTH RESPONSE] $label data=$sanitized');
    }
  }

  dynamic _redactSensitiveAuthFields(dynamic value) {
    if (value is Map) {
      return {
        for (final entry in value.entries)
          if (entry.key.toString() != 'token' &&
              entry.key.toString() != 'access_token')
            entry.key.toString(): _redactSensitiveAuthFields(entry.value),
      };
    }
    if (value is List) {
      return value.map(_redactSensitiveAuthFields).toList();
    }
    return value;
  }

  Failure _failureFromDio(DioException error, String fallbackMessage) {
    final exception = ApiResponseParser.exceptionFromDio(
      error,
      fallbackMessage: fallbackMessage,
    );
    final message = _extractErrorMessage(exception, fallbackMessage);
    final statusCode = exception.statusCode;
    if (statusCode == 503 ||
        (statusCode != null && statusCode >= 400 && statusCode < 500)) {
      final retryHeader = error.response?.headers.value('retry-after');
      final payload = error.response?.data;
      final retryBody = payload is Map ? payload['retry_after'] : null;
      final retrySeconds = int.tryParse(
        retryHeader ?? retryBody?.toString() ?? '',
      );
      return AuthFailure(
        message,
        statusCode: statusCode,
        retryAfterSeconds: statusCode == 429
            ? (retrySeconds == null || retrySeconds < 1 ? 60 : retrySeconds)
            : null,
      );
    }
    return ServerFailure(message);
  }

  String? _accessToken(Map<String, dynamic> data) {
    final value = data['access_token'] ?? data['token'];
    final token = value?.toString();
    return token == null || token.isEmpty ? null : token;
  }

  String _nationalPhone(AuthChallenge challenge) {
    final digits = challenge.identifier.replaceAll(RegExp(r'\D'), '');
    // The Egypt phone examples in the contract omit the national trunk zero.
    if (challenge.phoneCountryIso2?.toUpperCase() == 'EG' &&
        digits.startsWith('0')) {
      return digits.substring(1);
    }
    return digits;
  }

  String get _deviceName => defaultTargetPlatform == TargetPlatform.iOS
      ? 'flutter-ios'
      : 'flutter-android';

  String _extractErrorMessage(ApiException exception, String defaultMessage) {
    final errors = exception.errors;
    if (errors is Map && errors.isNotEmpty) {
      for (final value in errors.values) {
        if (value is List && value.isNotEmpty) return value.first.toString();
        if (value is String && value.isNotEmpty) return value;
      }
    }
    return exception.message.isNotEmpty ? exception.message : defaultMessage;
  }
}
