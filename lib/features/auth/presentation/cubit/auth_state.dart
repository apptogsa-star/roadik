import 'package:equatable/equatable.dart';
import 'package:roadik/features/auth/domain/entities/user.dart';
import 'package:roadik/features/auth/domain/entities/auth_challenge.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {}

final class AuthLoading extends AuthState {}

final class Authenticated extends AuthState {
  final UserModel user;
  const Authenticated(this.user);

  @override
  List<Object?> get props => [user];
}

final class AuthOperationSuccess extends AuthState {
  final String message;
  const AuthOperationSuccess(this.message);
  @override
  List<Object?> get props => [message];
}

final class Unauthenticated extends AuthState {}

final class AuthError extends AuthState {
  final String message;
  final AuthChannel? unavailableChannel;
  final int? retryAfterSeconds;
  final bool unavailableGoogle;
  final bool unavailableApple;
  const AuthError(
    this.message, {
    this.unavailableChannel,
    this.retryAfterSeconds,
    this.unavailableGoogle = false,
    this.unavailableApple = false,
  });

  @override
  List<Object?> get props => [
    message,
    unavailableChannel,
    retryAfterSeconds,
    unavailableGoogle,
    unavailableApple,
  ];
}

final class AuthNeedVerification extends AuthState {
  final AuthChallenge challenge;
  const AuthNeedVerification(this.challenge);
  @override
  List<Object?> get props => [challenge];
}

final class AuthOtpResent extends AuthState {
  const AuthOtpResent();
}
