import 'dart:io';

import 'package:dio/dio.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/constants/end_points.dart';
import 'package:roadik/core/navigation/app_navigator.dart';
import 'package:roadik/core/network/api_envelope.dart';
import 'package:roadik/core/network/api_exception.dart';

class ApiClient {
  final Dio dio;
  static const String baseUrl = AppEndPoints.baseUrl;
  static bool _isRedirectingToLogin = false;

  ApiClient({required this.dio}) {
    dio.options.baseUrl = baseUrl;
    dio.options.connectTimeout = const Duration(seconds: 120);
    dio.options.receiveTimeout = const Duration(seconds: 120);
    dio.options.sendTimeout = const Duration(seconds: 120);
    final initialLang = AppPreferences().getString('locale_code') ?? 'ar';
    dio.options.headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Accept-Language': initialLang,
      'X-Locale': initialLang,
      'X-Language': initialLang,
    };

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          await _applyIdentityHeaders(options);

          return handler.next(options);
        },
        onResponse: (response, handler) async {
          await _syncGuestTokenFromResponse(response);
          return handler.next(response);
        },
        onError: (error, handler) async {
          await _handleGuestTokenError(error);
          final rawMsg = error.message ?? '';
          final isConnErr = error.type == DioExceptionType.connectionError ||
              error.error is SocketException ||
              rawMsg.contains('SocketException') ||
              rawMsg.contains('Failed host lookup') ||
              rawMsg.contains('Network is unreachable');
          if (isConnErr) {
            final cleaned = error.copyWith(
              message: 'تعذر الاتصال بالخادم، يرجى التحقق من اتصالك بالإنترنت',
            );
            return handler.next(cleaned);
          }
          final isTimeout = error.type == DioExceptionType.connectionTimeout ||
              error.type == DioExceptionType.sendTimeout ||
              error.type == DioExceptionType.receiveTimeout;
          if (isTimeout) {
            final cleaned = error.copyWith(
              message: 'انتهت مهلة الاتصال بالخادم، يرجى المحاولة مرة أخرى',
            );
            return handler.next(cleaned);
          }
          handler.next(error);
        },
      ),
    );
  }

  Future<void> _applyIdentityHeaders(RequestOptions options) async {
    final preferences = AppPreferences();
    final lang = preferences.getString('locale_code') ?? 'ar';
    options.headers['Accept-Language'] = lang;
    options.headers['X-Locale'] = lang;
    options.headers['X-Language'] = lang;
    final token = preferences.token;
    final guestToken = preferences.guestToken;
    final expiredGuestToken = preferences.expiredGuestToken;
    final isAuthenticated =
        token != null &&
        token.isNotEmpty &&
        (preferences.isLoggedIn || _isCurrentUserCheck(options.path));
    final isAuthLoginRequest = _isPostLoginMergeCandidate(options.path);

    options.headers.remove('Authorization');
    options.headers.remove('X-Guest-Token');

    if (isAuthenticated) {
      options.headers['Authorization'] = 'Bearer $token';
      return;
    }

    if (isAuthLoginRequest) {
      final guestIdentityToken = preferences.isValidGuestToken(guestToken)
          ? guestToken
          : expiredGuestToken;
      if (preferences.isValidGuestToken(guestIdentityToken)) {
        options.headers['X-Guest-Token'] = guestIdentityToken;
      }
      return;
    }

    if (preferences.isValidGuestToken(guestToken)) {
      options.headers['X-Guest-Token'] = guestToken;
    }
  }

  bool _isPostLoginMergeCandidate(String path) {
    final normalizedPath = path.startsWith('/') ? path.substring(1) : path;
    return normalizedPath == AppEndPoints.verifyOtpEndPoint ||
        normalizedPath == AppEndPoints.verifyPhoneOtpEndPoint ||
        normalizedPath == AppEndPoints.googleLoginEndPoint ||
        normalizedPath == AppEndPoints.appleLoginEndPoint;
  }

  Future<void> _syncGuestTokenFromResponse(Response response) async {
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      return;
    }

    final envelope = ApiEnvelope<dynamic>.fromJson(data);
    final guestToken = envelope.guestToken;
    if (envelope.status &&
        guestToken != null &&
        AppPreferences().isValidGuestToken(guestToken)) {
      await AppPreferences().saveGuestToken(guestToken);
    }
  }

  Future<void> _handleGuestTokenError(DioException error) async {
    final response = error.response;
    if (response?.statusCode == 401 &&
        (_isCurrentUserCheck(error.requestOptions.path) ||
            _isLogoutRequest(error.requestOptions.path))) {
      // Session restoration owns this 401 and decides whether to clear local auth.
      return;
    }

    if (response?.data is! Map<String, dynamic>) {
      if (response?.statusCode == 401) {
        await _handleUnauthorized(error.requestOptions);
      }
      return;
    }

    final payload = response!.data as Map<String, dynamic>;
    final exception = ApiException(
      statusCode: response.statusCode,
      message:
          payload['message']?.toString() ?? error.message ?? 'Request failed',
      errors: payload['errors'],
      meta: payload['meta'] is Map
          ? Map<String, dynamic>.from(payload['meta'] as Map)
          : null,
    );

    if (exception.statusCode == 401) {
      await _handleUnauthorized(error.requestOptions);
      return;
    }

    if (exception.isGuestTokenError) {
      await _handleGuestTokenExpired(error.requestOptions);
    }
  }

  bool _isCurrentUserCheck(String path) {
    final normalizedPath = path.startsWith('/') ? path.substring(1) : path;
    return normalizedPath == AppEndPoints.meEndPoint;
  }

  bool _isLogoutRequest(String path) {
    final normalizedPath = path.startsWith('/') ? path.substring(1) : path;
    return normalizedPath == AppEndPoints.logoutEndPoint;
  }

  Future<void> _handleUnauthorized(RequestOptions requestOptions) async {
    final preferences = AppPreferences();
    final hadBearerHeader = requestOptions.headers['Authorization'] != null;
    if (!hadBearerHeader && !preferences.isLoggedIn) {
      return;
    }

    await preferences.clearAuthSession();
    await _navigateToLoginOnce();
  }

  Future<void> _handleGuestTokenExpired(RequestOptions requestOptions) async {
    final preferences = AppPreferences();
    final oldGuestToken =
        requestOptions.headers['X-Guest-Token']?.toString() ??
        preferences.guestToken;

    if (preferences.isValidGuestToken(oldGuestToken)) {
      await preferences.saveExpiredGuestToken(oldGuestToken!);
    }

    await preferences.clearGuestToken();
    await preferences.setGuestMode(false);
    await preferences.setLoggedIn(false);
    await _navigateToLoginOnce();
  }

  Future<void> _navigateToLoginOnce() async {
    if (_isRedirectingToLogin) {
      return;
    }

    _isRedirectingToLogin = true;
    Future.microtask(AppNavigator.goToLogin);
    await Future.delayed(const Duration(milliseconds: 300));
    _isRedirectingToLogin = false;
  }

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return dio.get(
      path,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    ProgressCallback? onSendProgress,
  }) async {
    return dio.post(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      onSendProgress: onSendProgress,
    );
  }

  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return dio.put(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return dio.delete(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return dio.patch(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }
}
