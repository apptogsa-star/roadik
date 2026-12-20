import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/constants/end_points.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/api_response_parser.dart';
import '../../../auth/data/models/user_model.dart';

abstract class ProfileRemoteDataSource {
  Future<UserModel> getProfile();
  Future<UserModel> updateProfile({
    String? name,
    String? email,
    String? phone,
    Map<String, dynamic>? preferences,
  });
  Future<UserModel> uploadAvatar(File imageFile);
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final ApiClient apiClient;

  ProfileRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<UserModel> getProfile() async {
    try {
      final response = await apiClient.get(AppEndPoints.profileEndPoint);
      if (kDebugMode) {
        try {
          debugPrint(
            '[PROFILE GET /profile RESPONSE] status=${response.statusCode}\n'
            '${const JsonEncoder.withIndent('  ').convert(response.data)}',
          );
        } catch (_) {
          debugPrint(
            '[PROFILE GET /profile RESPONSE] status=${response.statusCode} data=${response.data}',
          );
        }
      }

      return ApiResponseParser.requireData(
        response,
        parser: (data) => UserModel.fromJson(
          data is Map<String, dynamic>
              ? data
              : Map<String, dynamic>.from(data as Map),
        ),
        fallbackMessage: 'Failed to load profile',
      );
    } on DioException catch (e) {
      final exception = ApiResponseParser.exceptionFromDio(
        e,
        fallbackMessage: 'Failed to load profile',
      );
      if (exception.statusCode == 422) {
        throw ValidationFailure(exception.message, errors: exception.errors);
      }
      throw ServerFailure(exception.message);
    } on ApiException catch (e) {
      throw ServerFailure(e.message);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<UserModel> updateProfile({
    String? name,
    String? email,
    String? phone,
    Map<String, dynamic>? preferences,
  }) async {
    try {
      final response = await apiClient.put(
        AppEndPoints.profileEndPoint,
        data: {
          if (name != null) 'name': name,
          if (email != null) 'email': email,
          if (phone != null) 'phone': phone,
          if (preferences != null) 'preferences': preferences,
        },
      );

      return ApiResponseParser.requireData(
        response,
        parser: (data) => UserModel.fromJson(
          data is Map<String, dynamic>
              ? data
              : Map<String, dynamic>.from(data as Map),
        ),
        fallbackMessage: 'Failed to update profile',
      );
    } on DioException catch (e) {
      final exception = ApiResponseParser.exceptionFromDio(
        e,
        fallbackMessage: 'Failed to update profile',
      );
      if (exception.statusCode == 422) {
        throw ValidationFailure(exception.message, errors: exception.errors);
      }
      throw ServerFailure(exception.message);
    } on ApiException catch (e) {
      throw ServerFailure(e.message);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<UserModel> uploadAvatar(File imageFile) async {
    try {
      final formData = FormData.fromMap({
        'avatar': await MultipartFile.fromFile(
          imageFile.path,
          filename: imageFile.path.split(RegExp(r'[\\/]')).last,
        ),
      });

      final response = await apiClient.post(
        AppEndPoints.profileAvatarEndPoint,
        data: formData,
      );

      return ApiResponseParser.requireData(
        response,
        parser: (data) => UserModel.fromJson(
          data is Map<String, dynamic>
              ? data
              : Map<String, dynamic>.from(data as Map),
        ),
        fallbackMessage: 'Failed to upload avatar',
      );
    } on DioException catch (e) {
      final exception = ApiResponseParser.exceptionFromDio(
        e,
        fallbackMessage: 'Failed to upload avatar',
      );
      if (exception.statusCode == 422) {
        throw ValidationFailure(exception.message, errors: exception.errors);
      }
      throw ServerFailure(exception.message);
    } on ApiException catch (e) {
      throw ServerFailure(e.message);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }
}
