import 'package:equatable/equatable.dart';

import '../../../auth/data/models/user_model.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final UserModel user;
  final String? avatarPath;
  final bool isUpdating;
  final bool isImageUpdating;

  const ProfileLoaded({
    required this.user, 
    this.avatarPath, 
    this.isUpdating = false,
    this.isImageUpdating = false,
  });

  ProfileLoaded copyWith({
    UserModel? user, 
    String? avatarPath,
    bool? isUpdating,
    bool? isImageUpdating,
  }) {
    return ProfileLoaded(
      user: user ?? this.user,
      avatarPath: avatarPath ?? this.avatarPath,
      isUpdating: isUpdating ?? this.isUpdating,
      isImageUpdating: isImageUpdating ?? this.isImageUpdating,
    );
  }

  @override
  List<Object?> get props => [user, avatarPath, isUpdating, isImageUpdating];
}

class ProfileError extends ProfileState {
  final String message;
  final UserModel? lastUser; // To allow showing form even on error

  const ProfileError(this.message, {this.lastUser});

  @override
  List<Object?> get props => [message, lastUser];
}

class ProfileUpdateSuccess extends ProfileState {
  final UserModel user;
  final String? avatarPath;

  const ProfileUpdateSuccess({required this.user, this.avatarPath});

  @override
  List<Object?> get props => [user, avatarPath];
}
