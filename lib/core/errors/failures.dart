import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object?> get props => [message];

  static String sanitizeMessage(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('socketexception') ||
        lower.contains('failed host lookup') ||
        lower.contains('connection error') ||
        lower.contains('network is unreachable') ||
        lower.contains('connection refused') ||
        lower.contains('connection closed') ||
        lower.contains('handshakeexception') ||
        lower.contains('os error: no address') ||
        lower.contains('errno = 7') ||
        lower.contains('dioexception')) {
      return 'تعذر الاتصال بالخادم، يرجى التحقق من اتصالك بالإنترنت';
    }
    if (lower.contains('connectiontimeout') ||
        lower.contains('sendtimeout') ||
        lower.contains('receivetimeout') ||
        (lower.contains('timeout') && lower.contains('dio'))) {
      return 'انتهت مهلة الاتصال بالخادم، يرجى المحاولة مرة أخرى';
    }
    return raw;
  }
}

class ServerFailure extends Failure {
  ServerFailure(String message) : super(Failure.sanitizeMessage(message));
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
