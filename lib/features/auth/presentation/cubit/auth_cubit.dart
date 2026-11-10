import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/shared_preference/shared_preference.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_strings.dart';
import '../../../../core/network/fcm_service.dart';
import '../../data/models/auth_challenge.dart';
import '../../data/models/login_success.dart';
import '../../domin/repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository authRepository;
  final FcmService fcmService;

  AuthCubit({required this.authRepository, required this.fcmService})
    : super(AuthInitial());

  Future<void> requestOtp(AuthChallenge challenge) async {
    emit(AuthLoading());
    final result = await authRepository.requestOtp(challenge);
    result.fold(
      (failure) =>
          emit(AuthError(_messageFor(failure, challenge, methodRequest: true))),
      (_) => emit(AuthNeedVerification(challenge)),
    );
  }

  Future<void> resendOtp(AuthChallenge challenge) async {
    emit(AuthLoading());
    final result = await authRepository.requestOtp(challenge);
    result.fold(
      (failure) =>
          emit(AuthError(_messageFor(failure, challenge, methodRequest: true))),
      (_) => emit(const AuthOtpResent()),
    );
  }

  Future<void> verifyOtp(AuthChallenge challenge, String otp) async {
    emit(AuthLoading());
    final result = await authRepository.verifyOtp(challenge, otp);
    result.fold(
      (failure) {
        if (failure.message == 'invalid_otp') {
          emit(const AuthError(AppStrings.invalidOtp));
        } else {
          emit(AuthError(failure.message));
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
    if (!preferences.isLoggedIn ||
        preferences.token == null ||
        preferences.token!.isEmpty) {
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
        await preferences.saveUserData(
          name: user.name,
          email: user.email,
          phone: user.phone,
          role: user.role.toLowerCase(),
          image: user.image,
          token: user.token,
        );
        await preferences.setLoggedIn(true);
        await preferences.setGuestMode(false);
        emit(Authenticated(user));
        unawaited(fcmService.onSessionRestored());
        return true;
      },
    );
  }

  Future<void> logout() async {
    emit(AuthLoading());
    await fcmService.unregisterOnLogout();
    await authRepository.logout();
    await AppPreferences().clearAuthSession();
    await AppPreferences().setGuestMode(false);
    emit(Unauthenticated());
  }

  Future<void> signInWithGoogle() async {
    emit(AuthLoading());
    final result = await authRepository.signInWithGoogle();
    result.fold((failure) => emit(AuthError(failure.message)), (
      loginResult,
    ) async {
      if (loginResult is LoginSuccess) {
        await _completeLogin(loginResult);
      }
    });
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
        return AppStrings.whatsappOtpUnavailable;
      }
      if (challenge.isEmail && failure.statusCode == 403) {
        return AppStrings.emailOtpUnavailable;
      }
    }
    return failure.message;
  }
}
