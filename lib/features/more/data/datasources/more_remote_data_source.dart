import 'package:dio/dio.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import '../../../../core/constants/end_points.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_response_parser.dart';
import '../models/faq_model.dart';
import '../models/privacy_policy_model.dart';

abstract class MoreRemoteDataSource {
  Future<List<FAQ>> getFaqs();
  Future<List<PrivacyPolicy>> getPrivacies();
}

class MoreRemoteDataSourceImpl implements MoreRemoteDataSource {
  final ApiClient apiClient;

  MoreRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<FAQ>> getFaqs() async {
    try {
      final response = await apiClient.get(
        AppEndPoints.settingsEndPoint,
        queryParameters: {
          'locale': AppBootstrapService.instance.preferredLocaleCode,
        },
      );
      final envelope = ApiResponseParser.envelope<dynamic>(response);
      if (!envelope.status) {
        throw ServerFailure(
          envelope.message.isNotEmpty
              ? envelope.message
              : 'Failed to load FAQs',
        );
      }
      final faqResponse = FAQResponse.fromJson(response.data);
      if (faqResponse.data.isNotEmpty) {
        return faqResponse.data;
      }
      return FAQResponse.fromJson({
        'data': AppBootstrapService.instance.settings.raw,
      }).data;
    } on DioException catch (e) {
      throw ServerFailure(
        ApiResponseParser.exceptionFromDio(
          e,
          fallbackMessage: 'Failed to load FAQs',
        ).message,
      );
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<List<PrivacyPolicy>> getPrivacies() async {
    try {
      final response = await apiClient.get(
        AppEndPoints.settingsEndPoint,
        queryParameters: {
          'locale': AppBootstrapService.instance.preferredLocaleCode,
        },
      );
      final envelope = ApiResponseParser.envelope<dynamic>(response);
      if (!envelope.status) {
        throw ServerFailure(
          envelope.message.isNotEmpty
              ? envelope.message
              : 'Failed to load Privacy Policies',
        );
      }
      final privacyResponse = PrivacyResponse.fromJson(response.data);
      if (privacyResponse.data.isNotEmpty) {
        return privacyResponse.data;
      }
      return PrivacyResponse.fromJson({
        'data': AppBootstrapService.instance.settings.raw,
      }).data;
    } on DioException catch (e) {
      throw ServerFailure(
        ApiResponseParser.exceptionFromDio(
          e,
          fallbackMessage: 'Failed to load Privacy Policies',
        ).message,
      );
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }
}
