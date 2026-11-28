import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:roadik/core/errors/failures.dart';
import 'package:roadik/features/auth/domain/entities/user.dart';

abstract class ProfileRepository {
  Future<Either<Failure, UserModel>> getProfile();
  Future<Either<Failure, UserModel>> updateProfile({
    String? name,
    String? email,
    String? phone,
    Map<String, dynamic>? preferences,
  });
  Future<Either<Failure, UserModel>> uploadAvatar(File imageFile);
}
