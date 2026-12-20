import 'dart:io';
import 'package:flutter/painting.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/utils/media_url_resolver.dart';
import 'package:roadik/features/auth/data/models/user_model.dart';
import 'profile_state.dart';
import '../../domain/repositories/profile_repository.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepository repository;
  final ImagePicker _picker;

  ProfileCubit({required this.repository, ImagePicker? picker})
    : _picker = picker ?? ImagePicker(),
      super(ProfileInitial());

  /// Clears in-memory profile data immediately on logout / account deletion.
  void resetSession() => emit(ProfileInitial());

  UserModel _applyImageFallback(UserModel user, AppPreferences prefs) {
    final resolvedServerImage = MediaUrlResolver.resolve(user.image);
    if (resolvedServerImage != null) {
      return resolvedServerImage == user.image
          ? user
          : user.copyWith(image: resolvedServerImage);
    }
    final cachedImage = MediaUrlResolver.resolve(prefs.image);
    if (MediaUrlResolver.isGoogleAvatarUrl(cachedImage)) {
      return user.copyWith(image: cachedImage);
    }
    return user;
  }

  Future<void> _evictImageIfRemote(String? url) async {
    final resolved = MediaUrlResolver.resolve(url);
    if (!MediaUrlResolver.isRemoteUrl(resolved)) return;
    try {
      await NetworkImage(resolved!).evict();
    } catch (_) {}
  }

  // Load Profile: Uses Cache first then Syncs with API
  Future<void> loadProfile() async {
    final prefs = AppPreferences();

    // 1. Try to load from Cache first
    if (prefs.isLoggedIn) {
      final cachedUser = UserModel(
        name: prefs.name ?? '',
        email: prefs.email ?? '',
        phone: prefs.phone ?? '',
        image: MediaUrlResolver.resolve(prefs.image),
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

    await result.fold<Future<void>>(
      (failure) async {
        if (state is! ProfileLoaded) {
          emit(ProfileError(failure.message));
        }
      },
      (user) async {
        final effectiveUser = _applyImageFallback(user, prefs);
        // Update cache with fresh server data
        await prefs.saveUserData(
          name: effectiveUser.name,
          email: effectiveUser.email,
          phone: effectiveUser.phone,
          image: effectiveUser.image,
          role: effectiveUser.role,
          hasBusinessProfile: effectiveUser.hasBusinessProfile,
        );

        if (!isClosed) {
          emit(ProfileLoaded(user: effectiveUser));
        }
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
    final prefs = AppPreferences();

    emit(currentState.copyWith(isUpdating: true));

    final result = await repository.updateProfile(
      name: name,
      email: email,
      phone: phone,
      preferences: preferences,
    );

    await result.fold<Future<void>>(
      (failure) async {
        emit(ProfileError(failure.message, lastUser: currentState.user));
        emit(currentState.copyWith(isUpdating: false));
      },
      (updatedUser) async {
        final effectiveUser = _applyImageFallback(updatedUser, prefs);
        // Sync cache
        await prefs.saveUserData(
          name: effectiveUser.name,
          email: effectiveUser.email,
          phone: effectiveUser.phone,
          image: effectiveUser.image,
          role: effectiveUser.role,
        );

        if (!isClosed) {
          emit(ProfileUpdateSuccess(user: effectiveUser));
          emit(ProfileLoaded(user: effectiveUser));
        }
      },
    );
  }

  // Pick and Upload Avatar to API
  Future<void> uploadAvatar() async {
    if (state is! ProfileLoaded) return;
    final currentState = state as ProfileLoaded;

    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    if (image != null) {
      emit(currentState.copyWith(isImageUpdating: true));

      final result = await repository.uploadAvatar(File(image.path));

      await result.fold<Future<void>>(
        (failure) async {
          emit(ProfileError(failure.message, lastUser: currentState.user));
          emit(currentState.copyWith(isImageUpdating: false));
        },
        (updatedUser) async {
          final previousImage = currentState.user.image;
          final resolvedImage = MediaUrlResolver.resolve(updatedUser.image);

          // Evict cached old and new avatar images so updated photo renders immediately
          await _evictImageIfRemote(previousImage);
          await _evictImageIfRemote(resolvedImage);

          // Sync cache before refreshing profile to prevent stale-cache race condition
          await AppPreferences().saveImage(resolvedImage);

          // Merge the new image with the existing user data to avoid losing text fields
          final newUser = currentState.user.copyWith(image: resolvedImage);

          if (!isClosed) {
            emit(ProfileUpdateSuccess(user: newUser));
            emit(ProfileLoaded(user: newUser));
          }

          // Refresh full profile data from server to ensure everything is synced
          await loadProfile();
        },
      );
    }
  }
}
