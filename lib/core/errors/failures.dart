import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class ValidationFailure extends Failure {
  final dynamic errors;

  const ValidationFailure(super.message, {this.errors});

  @override
  List<Object?> get props => [message, errors];
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

class AuthFailure extends Failure {
  final int? statusCode;
  final int? retryAfterSeconds;

  const AuthFailure(super.message, {this.statusCode, this.retryAfterSeconds});

  @override
  List<Object?> get props => [message, statusCode, retryAfterSeconds];
}

class VerificationRequiredFailure extends Failure {
  const VerificationRequiredFailure() : super('verification_required');
}

class OrderConflictFailure extends Failure {
  final String suggestedTime;
  final String unavailableProductName;

  const OrderConflictFailure(
    super.message, {
    required this.suggestedTime,
    required this.unavailableProductName,
  });

  @override
  List<Object?> get props => [message, suggestedTime, unavailableProductName];
}
