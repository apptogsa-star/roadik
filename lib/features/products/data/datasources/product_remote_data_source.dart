import 'package:dio/dio.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/constants/end_points.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_response_parser.dart';
import '../models/product_details_model.dart';
import '../models/products_response_model.dart';
import '../models/product_filters_model.dart';

abstract class ProductRemoteDataSource {
  Future<ProductDetails> getProductDetails(String productId);
  Future<ProductsResponse> getProducts({
    int page = 1,
    String? category,
    String? search,
    String? brand,
    int? isLatest,
    String? minPrice,
    String? maxPrice,
    String? isDiscounted,
    String? sort,
  });
  Future<ProductFiltersModel> getProductFilters({String? category});
  Future<bool> toggleProductFavorite(int productId);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final ApiClient apiClient;

  ProductRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<ProductDetails> getProductDetails(String productId) async {
    try {
      final response = await apiClient.get(
        '${AppEndPoints.productsEndPoint}/$productId',
        queryParameters: {
          'locale': AppBootstrapService.instance.preferredLocaleCode,
        },
      );
      final envelope = ApiResponseParser.envelope<dynamic>(response);
      if (!envelope.status) {
        throw ServerFailure(envelope.message.isNotEmpty ? envelope.message : 'Failed to load product details');
      }
      final detailsResponse = ProductDetailsResponse.fromJson(Map<String, dynamic>.from(response.data));
      return detailsResponse.data;
    } on DioException catch (e) {
      throw ServerFailure(
        ApiResponseParser.exceptionFromDio(e, fallbackMessage: 'Failed to load product details').message,
      );
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<ProductsResponse> getProducts({
    int page = 1,
    String? category,
    String? search,
    String? brand,
    int? isLatest,
    String? minPrice,
    String? maxPrice,
    String? isDiscounted,
    String? sort,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'page': page,
        'locale': AppBootstrapService.instance.preferredLocaleCode,
        if (search != null && search.isNotEmpty) 'search': search,
        if (brand != null && brand.isNotEmpty) 'brand': brand,
        if (minPrice != null && minPrice.isNotEmpty) 'min_price': minPrice,
        if (maxPrice != null && maxPrice.isNotEmpty) 'max_price': maxPrice,
        if (isDiscounted != null && isDiscounted.isNotEmpty) 'is_discounted': isDiscounted,
        if (sort != null && sort.isNotEmpty) 'sort': sort,
      };

      String endPoint = AppEndPoints.productsEndPoint;
      if (category != null && category.isNotEmpty) {
        endPoint = '${AppEndPoints.categoriesEndPoint}/$category/products';
      }

      final response = await apiClient.get(
        endPoint,
        queryParameters: queryParameters,
      );
      final envelope = ApiResponseParser.envelope<dynamic>(response);
      if (!envelope.status) {
        throw ServerFailure(envelope.message.isNotEmpty ? envelope.message : 'Failed to load products');
      }
      return ProductsResponse.fromJson(Map<String, dynamic>.from(response.data));
    } on DioException catch (e) {
      throw ServerFailure(
        ApiResponseParser.exceptionFromDio(e, fallbackMessage: 'Failed to load products').message,
      );
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<ProductFiltersModel> getProductFilters({String? category}) async {
    try {
      final queryParameters = <String, dynamic>{
        'locale': AppBootstrapService.instance.preferredLocaleCode,
        if (category != null && category.isNotEmpty) 'category': category,
      };

      final response = await apiClient.get(
        AppEndPoints.productFiltersEndPoint,
        queryParameters: queryParameters,
      );
      final envelope = ApiResponseParser.envelope<dynamic>(response);
      if (!envelope.status) {
        throw ServerFailure(envelope.message.isNotEmpty ? envelope.message : 'Failed to load filters');
      }
      return ProductFiltersModel.fromJson(Map<String, dynamic>.from(response.data));
    } on DioException catch (e) {
      throw ServerFailure(
        ApiResponseParser.exceptionFromDio(e, fallbackMessage: 'Failed to load filters').message,
      );
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<bool> toggleProductFavorite(int productId) async {
    return false;
  }
}
