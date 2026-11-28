import 'package:dio/dio.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import '../../../../core/constants/end_points.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response_parser.dart';
import '../models/categories_model.dart';

abstract class CategoryRemoteDataSource {
  Future<List<Category>> getCategories({bool flat = false});
  Future<Category> getCategoryDetails(String slug);
}

class CategoryRemoteDataSourceImpl implements CategoryRemoteDataSource {
  final ApiClient apiClient;

  CategoryRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<Category> getCategoryDetails(String slug) async {
    try {
      final response = await apiClient.get(
        '${AppEndPoints.categoriesEndPoint}/$slug',
        queryParameters: {
          'locale': AppBootstrapService.instance.preferredLocaleCode,
        },
      );

      final envelope = ApiResponseParser.envelope<dynamic>(response);
      if (!envelope.status) {
        throw ServerFailure(
          envelope.message.isNotEmpty
              ? envelope.message
              : 'Failed to load category details',
        );
      }

      return CategoryModel.fromJson(envelope.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerFailure(
        ApiResponseParser.exceptionFromDio(
          e,
          fallbackMessage: 'Failed to load category details',
        ).message,
      );
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<List<Category>> getCategories({bool flat = false}) async {
    try {
      final response = await apiClient.get(
        AppEndPoints.categoriesEndPoint,
        queryParameters: {
          'locale': AppBootstrapService.instance.preferredLocaleCode,
          'flat': flat,
        },
      );

      final envelope = ApiResponseParser.envelope<dynamic>(response);
      if (!envelope.status) {
        throw ServerFailure(
          envelope.message.isNotEmpty
              ? envelope.message
              : 'Failed to load categories',
        );
      }

      final dataMap = envelope.data;
      List categoriesJson = [];
      if (dataMap is Map) {
        categoriesJson = dataMap['categories'] ?? [];
      } else if (dataMap is List) {
        categoriesJson = dataMap;
      }

      return categoriesJson
          .map<Category>(
            (json) =>
                CategoryModel.fromJson(Map<String, dynamic>.from(json as Map)),
          )
          .toList();
    } on DioException catch (e) {
      throw ServerFailure(
        ApiResponseParser.exceptionFromDio(
          e,
          fallbackMessage: 'Failed to load categories',
        ).message,
      );
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }
}
