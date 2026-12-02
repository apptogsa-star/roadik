import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/features/auth/data/models/user_model.dart';
import 'profile_state.dart';
import '../../domain/repositories/profile_repository.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepository repository;
  final ImagePicker _picker = ImagePicker();

  ProfileCubit({required this.repository}) : super(ProfileInitial());

  /// Clears in-memory profile data immediately on logout / account deletion.
  void resetSession() => emit(ProfileInitial());

  // Load Profile: Uses Cache first then Syncs with API
  Future<void> loadProfile() async {
    final prefs = AppPreferences();
    
    // 1. Try to load from Cache first
    if (prefs.isLoggedIn) {
      final cachedUser = UserModel(
        name: prefs.name ?? '',
        email: prefs.email ?? '',
        phone: prefs.phone ?? '',
        image: prefs.image,
        role: prefs.role,
        hasBusinessProfile: prefs.hasBusinessProfile,
      );
      emit(ProfileLoaded(user: cachedUser));
    } else {
      emit(ProfileLoading());
      return; // Do not fetch from API if guest
    }

    // 2. Fetch from API in background
    final result = await repository.getProfile();

    result.fold(
      (failure) {
        if (state is! ProfileLoaded) {
          emit(ProfileError(failure.message));
        }
      },
      (user) {
        // Update cache with fresh server data
        prefs.saveUserData(
          name: user.name,
          email: user.email,
          phone: user.phone,
          image: user.image,
          role: user.role,
          hasBusinessProfile: user.hasBusinessProfile,
        );
        
        emit(ProfileLoaded(user: user));
      },
    );
  }

  // Update Profile on API (Fields and Preferences)
  Future<void> updateProfile({
    String? name,
    String? email,
    String? phone,
    Map<String, dynamic>? preferences,
  }) async {
    if (state is! ProfileLoaded) return;
    final currentState = state as ProfileLoaded;

    emit(currentState.copyWith(isUpdating: true));

    final result = await repository.updateProfile(
      name: name,
      email: email,
      phone: phone,
      preferences: preferences,
    );

    result.fold(
      (failure) {
        emit(ProfileError(failure.message, lastUser: currentState.user));
        emit(currentState.copyWith(isUpdating: false)); 
      },
      (updatedUser) {
        // Sync cache
        AppPreferences().saveUserData(
          name: updatedUser.name,
          email: updatedUser.email,
          phone: updatedUser.phone,
          image: updatedUser.image,
          role: updatedUser.role,
        );
        
        emit(ProfileUpdateSuccess(user: updatedUser));
        emit(ProfileLoaded(user: updatedUser));
      },
    );
  }

  // Pick and Upload Avatar to API
  Future<void> uploadAvatar() async {
    if (state is! ProfileLoaded) return;
    final currentState = state as ProfileLoaded;

    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      emit(currentState.copyWith(isImageUpdating: true));

      final result = await repository.uploadAvatar(File(image.path));

      result.fold(
        (failure) {
          emit(ProfileError(failure.message, lastUser: currentState.user));
          emit(currentState.copyWith(isImageUpdating: false));
        },
        (updatedUser) async {
          // Sync cache
          AppPreferences().saveImage(updatedUser.image);

          // Merge the new image with the existing user data to avoid losing text fields
          final newUser = currentState.user.copyWith(image: updatedUser.image);

          emit(ProfileUpdateSuccess(user: newUser));
          emit(ProfileLoaded(user: newUser));

          // Refresh full profile data from server to ensure everything is synced
          await loadProfile();
        },
      );
    }
  }
}
