import '../../../../core/network/api_client.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/features/stores/data/models/store_model.dart';
import 'package:roadik/features/home/data/models/home_response_model.dart';
import '../../../../core/constants/end_points.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_response_parser.dart';
import 'package:dio/dio.dart';

abstract class SearchRemoteDataSource {
  Future<List<Store>> searchStores(String query);
}

class SearchRemoteDataSourceImpl implements SearchRemoteDataSource {
  final ApiClient apiClient;

  SearchRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<Store>> searchStores(String query) async {
    try {
      final response = await apiClient.get(
        AppEndPoints.homeEndPoint,
        queryParameters: {
          'search': query,
          'locale': AppBootstrapService.instance.preferredLocaleCode,
        },
      );

      final envelope = ApiResponseParser.envelope<dynamic>(response);
      if (!envelope.status) {
        throw ServerFailure(
          envelope.message.isNotEmpty
              ? envelope.message
              : 'Failed to search stores',
        );
      }
      final homeResponse = HomeResponse.fromJson(response.data);
      return homeResponse.featuredStores;
    } on DioException catch (e) {
      throw ServerFailure(
        ApiResponseParser.exceptionFromDio(
          e,
          fallbackMessage: 'Failed to search stores',
        ).message,
      );
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }
}
