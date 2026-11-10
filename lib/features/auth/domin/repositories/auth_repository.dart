import 'package:dartz/dartz.dart';
import 'package:roadik/features/auth/data/models/auth_challenge.dart';
import 'package:roadik/features/auth/data/models/login_success.dart';
import 'package:roadik/features/auth/data/models/user_model.dart';

import '../../../../core/errors/failures.dart';

abstract class AuthRepository {
  Future<Either<Failure, void>> requestOtp(AuthChallenge challenge);
  Future<Either<Failure, void>> logout();
  Future<Either<Failure, LoginResult>> verifyOtp(
    AuthChallenge challenge,
    String otp,
  );
  Future<Either<Failure, UserModel>> getCurrentUser();
  Future<Either<Failure, LoginResult>> signInWithGoogle();
}
