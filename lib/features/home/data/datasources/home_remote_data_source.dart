import 'package:dio/dio.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/constants/end_points.dart';
import 'package:roadik/core/errors/failures.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/core/location/data/location_request_headers.dart';
import 'package:roadik/features/categories/data/models/categories_model.dart';
import 'package:roadik/features/home/data/models/banners_model.dart';
import '../models/home_response_model.dart';

abstract class HomeRemoteDataSource {
  Future<HomeResponse> getHomeData({
    int page = 1,
    String? category,
    String? lat,
    String? lng,
    String? sort,
    String? search,
  });
  Future<List<Category>> getCategories();
  Future<BannerResponseModel> getBanners();
  Future<bool> toggleFavorite(int storeId);
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final ApiClient apiClient;
  final LocationRequestHeaders _locationHeaders;

  HomeRemoteDataSourceImpl({
    required this.apiClient,
    LocationRequestHeaders locationHeaders = const LocationRequestHeaders(),
  }) : _locationHeaders = locationHeaders;

  @override
  Future<HomeResponse> getHomeData({
    int page = 1,
    String? category,
    String? lat,
    String? lng,
    String? sort,
    String? search,
  }) async {
    try {
      final headers = await _locationHeaders.load(explicit: {
        if (lat != null && lat.isNotEmpty) 'X-Device-Lat': lat,
        if (lng != null && lng.isNotEmpty) 'X-Device-Lng': lng,
      });
      final response = await apiClient.get(
        AppEndPoints.homeEndPoint,
        queryParameters: {
          'locale': AppBootstrapService.instance.preferredLocaleCode,
        },
        options: Options(headers: headers),
      );
      final raw = response.data;
      final body = raw is Map<String, dynamic>
          ? raw
          : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});

      if (body['status'] != true) {
        throw ServerFailure(
          body['message']?.toString() ?? 'Failed to load home',
        );
      }

      final payload = body;
      if (payload.isNotEmpty) {
        final parsed = HomePayload.fromJson(payload);
        AppBootstrapService.instance.homePayload = parsed;
        AppBootstrapService.instance.syncBillingConfig(parsed.billing);
      }
      return HomeResponse.fromJson(payload);
    } on DioException catch (e) {
      throw ServerFailure(
        ApiResponseParser.exceptionFromDio(
          e,
          fallbackMessage: 'Failed to load home',
        ).message,
      );
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<List<Category>> getCategories() async {
    try {
      final response = await apiClient.get(
        AppEndPoints.categoriesEndPoint,
        queryParameters: {
          'locale': AppBootstrapService.instance.preferredLocaleCode,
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
      final rawData = response.data;
      final dataMap = rawData is Map<String, dynamic>
          ? rawData
          : <String, dynamic>{};
      final payload = dataMap['data'];
      final categoriesJson = payload is List
          ? payload
          : (dataMap['categories'] as List<dynamic>? ?? const []);
      return categoriesJson
          .map(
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

  @override
  Future<bool> toggleFavorite(int storeId) async {
    return false;
  }

  @override
  Future<BannerResponseModel> getBanners() async {
    try {
      final homeResponse = await getHomeData();
      return BannerResponseModel(data: homeResponse.banners);
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }
}
