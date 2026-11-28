import '../../../../core/network/api_client.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import 'package:roadik/features/stores/data/models/store_model.dart';
import 'package:roadik/features/stores/data/models/shop_details_model.dart';
import 'package:roadik/features/stores/data/models/shop_products_model.dart';
import '../../../../core/constants/end_points.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/api_response_parser.dart';
import 'package:dio/dio.dart';

abstract class StoresRemoteDataSource {
  Future<Stores> getStores({
    int page = 1,
    String? category,
    String? lat,
    String? lng,
    String? sort,
    String? search,
  });
  Future<ShopDetails> getShopDetails(String slug);
  Future<ShopProductsResponse> getShopProducts(
    String slug, {
    int page,
    String? sort,
  });
  Future<bool> toggleStoreFavorite(int storeId);
}

class StoresRemoteDataSourceImpl implements StoresRemoteDataSource {
  final ApiClient apiClient;

  StoresRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<Stores> getStores({
    int page = 1,
    String? category,
    String? lat,
    String? lng,
    String? sort,
    String? search,
  }) async {
    try {
      final queryParams = {
        'page': page,
        'locale': AppBootstrapService.instance.preferredLocaleCode,
        if (category != null && category.isNotEmpty) 'category': category,
        if (sort != null && sort.isNotEmpty) 'sort': sort,
        if (search != null && search.isNotEmpty) 'search': search,
      };

      final response = await apiClient.get(
        AppEndPoints.brandsEndPoint,
        queryParameters: queryParams,
      );

      return ApiResponseParser.requireData(
        response,
        parser: (data) => Stores.fromJson(data),
        fallbackMessage: 'Invalid stores response',
      );
    } on DioException catch (e) {
      throw ServerFailure(
        ApiResponseParser.exceptionFromDio(
          e,
          fallbackMessage: 'Failed to load shops',
        ).message,
      );
    } on ApiException catch (e) {
      throw ServerFailure(e.message);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<ShopDetails> getShopDetails(String slug) async {
    try {
      final response = await apiClient.get(
        '${AppEndPoints.brandsEndPoint}/$slug',
        queryParameters: {
          'locale': AppBootstrapService.instance.preferredLocaleCode,
        },
      );

      return ApiResponseParser.requireData(
        response,
        parser: (data) => ShopDetailsModel.fromJson(
          data is Map<String, dynamic>
              ? data
              : Map<String, dynamic>.from(data as Map),
        ),
        fallbackMessage: 'Invalid shop details response',
      );
    } on DioException catch (e) {
      throw ServerFailure(
        ApiResponseParser.exceptionFromDio(
          e,
          fallbackMessage: 'Failed to load shop details',
        ).message,
      );
    } on ApiException catch (e) {
      throw ServerFailure(e.message);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<ShopProductsResponse> getShopProducts(
    String slug, {
    int page = 1,
    String? sort,
  }) async {
    try {
      final queryParams = {
        'page': page,
        'locale': AppBootstrapService.instance.preferredLocaleCode,
        if (sort != null && sort.isNotEmpty) 'sort': sort,
      };

      final response = await apiClient.get(
        '${AppEndPoints.brandsEndPoint}/$slug/products',
        queryParameters: queryParams,
      );

      // The brand products endpoint returns:
      // { status, data: [...], meta: { pagination: {...}, brand: {...}, filters: {...} } }
      // We pass the full body to ShopProductsResponse so it can read both data and meta.
      final raw = response.data;
      final body = raw is Map<String, dynamic>
          ? raw
          : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});

      return ShopProductsResponse.fromJson(body);
    } on DioException catch (e) {
      throw ServerFailure(
        ApiResponseParser.exceptionFromDio(
          e,
          fallbackMessage: 'Failed to load shop products',
        ).message,
      );
    } on ApiException catch (e) {
      throw ServerFailure(e.message);
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<bool> toggleStoreFavorite(int storeId) async {
    return false;
  }
}
