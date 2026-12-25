import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../config/shared_preference/shared_preference.dart';
import '../../../../core/app_config/app_bootstrap_service.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_strings.dart';
import '../../../../core/utils/media_url_resolver.dart';
import '../../../../core/network/fcm_service.dart';
import '../../../chat/presentation/chat_badge_coordinator.dart';
import '../../../notifications/presentation/notification_badge_coordinator.dart';
import '../../domain/entities/auth_challenge.dart';
import '../../domain/entities/login_result.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository authRepository;
  final FcmService fcmService;
  DateTime? _otpCooldownUntil;

  int get otpCooldownRemainingSeconds {
    final until = _otpCooldownUntil;
    if (until == null) return 0;
    final remainingMs = until.difference(DateTime.now()).inMilliseconds;
    return remainingMs > 0 ? (remainingMs + 999) ~/ 1000 : 0;
  }

  bool _rejectDuringCooldown() {
    final seconds = otpCooldownRemainingSeconds;
    if (seconds == 0) return false;
    emit(AuthError(AppStringsCatalog06.otpRateLimited, retryAfterSeconds: seconds));
    return true;
  }

  void _recordRateLimit(Failure failure) {
    if (failure is AuthFailure && failure.statusCode == 429) {
      _otpCooldownUntil = DateTime.now().add(
        Duration(seconds: failure.retryAfterSeconds ?? 60),
      );
    }
  }

  AuthCubit({required this.authRepository, required this.fcmService})
    : super(AuthInitial());

  Future<void> requestOtp(AuthChallenge challenge) async {
    if (_rejectDuringCooldown()) return;
    emit(AuthLoading());
    final result = await authRepository.requestOtp(challenge);
    result.fold((failure) {
      _recordRateLimit(failure);
      emit(
        AuthError(
          _messageFor(failure, challenge, methodRequest: true),
          unavailableChannel: _unavailableChannel(failure, challenge),
          retryAfterSeconds: otpCooldownRemainingSeconds == 0
              ? null
              : otpCooldownRemainingSeconds,
        ),
      );
    }, (_) => emit(AuthNeedVerification(challenge)));
  }

  Future<void> resendOtp(AuthChallenge challenge) async {
    if (_rejectDuringCooldown()) return;
    emit(AuthLoading());
    final result = await authRepository.requestOtp(challenge);
    result.fold((failure) {
      _recordRateLimit(failure);
      emit(
        AuthError(
          _messageFor(failure, challenge, methodRequest: true),
          unavailableChannel: _unavailableChannel(failure, challenge),
          retryAfterSeconds: otpCooldownRemainingSeconds == 0
              ? null
              : otpCooldownRemainingSeconds,
        ),
      );
    }, (_) => emit(const AuthOtpResent()));
  }

  Future<void> verifyOtp(AuthChallenge challenge, String otp) async {
    if (_rejectDuringCooldown()) return;
    emit(AuthLoading());
    final result = await authRepository.verifyOtp(challenge, otp);
    result.fold(
      (failure) {
        _recordRateLimit(failure);
        if (failure.message == 'invalid_otp') {
          emit(const AuthError(AppStringsCatalog01.invalidOtp));
        } else {
          emit(
            AuthError(
              failure.message,
              retryAfterSeconds: otpCooldownRemainingSeconds == 0
                  ? null
                  : otpCooldownRemainingSeconds,
            ),
          );
        }
      },
      (loginResult) async {
        if (loginResult is LoginSuccess) {
          await _completeLogin(loginResult);
        }
      },
    );
  }

  Future<void> loginAsGuest() async {
    emit(AuthLoading());
    final preferences = AppPreferences();
    await preferences.clearAuthSession();
    await preferences.clearExpiredGuestToken();
    await preferences.setGuestMode(true);
    emit(const AuthOperationSuccess('Guest Login Successfully'));
  }

  Future<bool> restoreSession() async {
    final preferences = AppPreferences();
    if (preferences.token == null || preferences.token!.isEmpty) {
      return false;
    }

    final result = await authRepository.getCurrentUser();
    return result.fold(
      (failure) async {
        final expired =
            failure is AuthFailure &&
            (failure.statusCode == 401 || failure.statusCode == 403);
        if (expired) {
          await preferences.clearAuthSession();
          await preferences.setGuestMode(false);
          emit(Unauthenticated());
          return false;
        }

        // Keep the cached session during temporary network/server outages.
        return true;
      },
      (user) async {
        final effectiveImage =
            MediaUrlResolver.resolve(user.image) ??
            (MediaUrlResolver.isGoogleAvatarUrl(preferences.image)
                ? preferences.image!.trim()
                : null);
        final effectiveUser = effectiveImage != user.image
            ? user.copyWith(image: effectiveImage)
            : user;
        await preferences.saveUserData(
          name: effectiveUser.name,
          email: effectiveUser.email,
          phone: effectiveUser.phone,
          role: effectiveUser.role.toLowerCase(),
          image: effectiveUser.image,
          token: effectiveUser.token,
          hasBusinessProfile: effectiveUser.hasBusinessProfile,
        );
        await preferences.setLoggedIn(true);
        await preferences.setGuestMode(false);
        emit(Authenticated(effectiveUser));
        unawaited(fcmService.onSessionRestored());
        return true;
      },
    );
  }

  /// Refreshes the authenticated user after account-level changes such as
  /// creating a business profile, without showing the login loading state.
  Future<void> refreshCurrentUser() async {
    if (AppPreferences().token?.isNotEmpty != true) return;
    final result = await authRepository.getCurrentUser();
    await result.fold<Future<void>>((_) async {}, (user) async {
      final prefs = AppPreferences();
      final effectiveImage =
          MediaUrlResolver.resolve(user.image) ??
          (MediaUrlResolver.isGoogleAvatarUrl(prefs.image)
              ? prefs.image!.trim()
              : null);
      final refreshed = user.copyWith(
        token: prefs.token,
        image: effectiveImage,
      );
      await prefs.saveUserData(
        name: refreshed.name,
        email: refreshed.email,
        phone: refreshed.phone,
        image: refreshed.image,
        role: refreshed.role.toLowerCase(),
        token: refreshed.token,
        hasBusinessProfile: refreshed.hasBusinessProfile,
      );
      if (!isClosed) emit(Authenticated(refreshed));
    });
  }

  Future<void> logout() => _terminateSession(wipeAllCaches: false);

  /// Clears server/push session (best effort) plus all locally stored tokens,
  /// session flags, and cached payloads, then transitions to [Unauthenticated].
  Future<void> deleteLocalAccount() => _terminateSession(wipeAllCaches: true);

  /// Post-deletion mandatory local cleanup after `DELETE /account` returns
  /// `{ deleted: true }`. Best-effort unregisters push token without calling
  /// `/auth/logout` or `/auth/me`, wipes all local caches, and enters guest mode.
  Future<void> completeDeletedAccountCleanup() async {
    await Future.wait([
      _runBestEffort(
        () => fcmService.unregisterOnLogout(),
        const Duration(seconds: 2),
      ),
      _runBestEffort(
        () => GoogleSignIn.instance.signOut(),
        const Duration(seconds: 2),
      ),
    ]);
    await AppPreferences().clearLocalAccountAndCaches();
    await AppPreferences().setGuestMode(true);
    AppBootstrapService.instance.homePayload = null;
    NotificationBadgeCoordinator.instance.markAllRead();
    ChatBadgeCoordinator.instance.markAllRead();
    if (!isClosed) emit(Unauthenticated());
  }

  Future<void> _terminateSession({required bool wipeAllCaches}) async {
    emit(AuthLoading());
    // Bound network cleanup strictly so offline/slow servers never block logout.
    await Future.wait([
      _runBestEffort(
        () => fcmService.unregisterOnLogout(),
        const Duration(seconds: 3),
      ),
      _runBestEffort(
        () => authRepository.logout(),
        const Duration(seconds: 3),
      ),
      _runBestEffort(
        () => GoogleSignIn.instance.signOut(),
        const Duration(seconds: 2),
      ),
    ]);
    if (wipeAllCaches) {
      await AppPreferences().clearLocalAccountAndCaches();
      AppBootstrapService.instance.homePayload = null;
    } else {
      await AppPreferences().clearAuthSession();
      await AppPreferences().setGuestMode(false);
    }
    NotificationBadgeCoordinator.instance.markAllRead();
    ChatBadgeCoordinator.instance.markAllRead();
    emit(Unauthenticated());
  }

  Future<void> _runBestEffort(
    Future<dynamic> Function() action,
    Duration timeout,
  ) async {
    try {
      await action().timeout(timeout);
    } catch (_) {}
  }

  Future<void> signInWithGoogle() async {
    emit(AuthLoading());
    final result = await authRepository.signInWithGoogle();
    result.fold(
      (failure) => emit(
        AuthError(
          failure.message,
          unavailableGoogle:
              failure is AuthFailure && failure.statusCode == 403,
        ),
      ),
      (loginResult) async {
        if (loginResult is LoginSuccess) {
          await _completeLogin(loginResult);
        } else if (loginResult is LoginCancelled) {
          emit(AuthInitial());
        }
      },
    );
  }

  Future<void> signInWithApple() async {
    emit(AuthLoading());
    final result = await authRepository.signInWithApple();
    result.fold(
      (failure) => emit(
        AuthError(
          failure.message,
          unavailableApple:
              failure is AuthFailure &&
              (failure.statusCode == 403 ||
                  failure.statusCode == 404 ||
                  failure.statusCode == 503),
        ),
      ),
      (loginResult) async {
        if (loginResult is LoginSuccess) {
          await _completeLogin(loginResult);
        } else if (loginResult is LoginCancelled) {
          emit(AuthInitial());
        }
      },
    );
  }

  Future<void> _completeLogin(LoginSuccess result) async {
    final preferences = AppPreferences();
    await preferences.saveUserData(
      name: result.user.name,
      email: result.user.email,
      phone: result.user.phone,
      role: result.user.role.toLowerCase(),
      image: result.user.image,
      token: result.user.token,
      hasBusinessProfile: result.user.hasBusinessProfile,
    );
    await preferences.clearExpiredGuestToken();
    await preferences.setGuestMode(false);
    await preferences.setLoggedIn(true);
    emit(Authenticated(result.user));
    unawaited(fcmService.onLoginSuccess());
  }

  String _messageFor(
    Failure failure,
    AuthChallenge challenge, {
    required bool methodRequest,
  }) {
    if (!methodRequest) return failure.message;
    if (failure is AuthFailure) {
      if (!challenge.isEmail && failure.statusCode == 503) {
        return AppStringsCatalog01.whatsappOtpUnavailable;
      }
      if (challenge.isEmail && failure.statusCode == 403) {
        return AppStringsCatalog01.emailOtpUnavailable;
      }
    }
    return failure.message;
  }

  AuthChannel? _unavailableChannel(Failure failure, AuthChallenge challenge) {
    if (failure is! AuthFailure) return null;
    if (challenge.isEmail && failure.statusCode == 403) {
      return AuthChannel.email;
    }
    if (!challenge.isEmail && failure.statusCode == 503) {
      return AuthChannel.whatsapp;
    }
    return null;
  }
}
