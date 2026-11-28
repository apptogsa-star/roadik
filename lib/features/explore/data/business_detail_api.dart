import 'package:roadik/core/constants/end_points.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/features/explore/data/models/business_detail_models.dart';
import 'package:roadik/features/explore/data/models/discovery_models.dart';

export 'package:roadik/features/explore/data/models/business_detail_models.dart';

class BusinessDetailApi {
  const BusinessDetailApi({required ApiClient apiClient}) : _client = apiClient;

  final ApiClient _client;

  Future<BusinessDetail> getBusiness(
    String slug, {
    required String locale,
  }) async {
    final response = await _client.get(
      '${AppEndPoints.businessesEndPoint}/${Uri.encodeComponent(slug)}',
      queryParameters: {'locale': locale},
    );
    return ApiResponseParser.requireData(
      response,
      parser: (data) {
        final wrapper = _map(data);
        return BusinessDetail.fromJson(_map(wrapper['business']));
      },
    );
  }

  Future<void> submitReview(
    String slug, {
    required int rating,
    String? comment,
  }) async {
    final response = await _client.post(
      '${AppEndPoints.businessesEndPoint}/${Uri.encodeComponent(slug)}/reviews',
      data: {
        'rating': rating,
        if (comment?.trim().isNotEmpty == true) 'comment': comment!.trim(),
      },
    );
    ApiResponseParser.requireData(response, parser: (data) => data);
  }

  Future<BusinessReviewPage> getReviews(
    String slug, {
    int page = 1,
    int perPage = 12,
  }) async {
    final response = await _client.get(
      '${AppEndPoints.businessesEndPoint}/${Uri.encodeComponent(slug)}/reviews',
      queryParameters: {'page': page, 'per_page': perPage},
    );
    final meta = ApiResponseParser.envelope(response).meta;
    return ApiResponseParser.requireData(
      response,
      parser: (data) {
        final wrapper = data is Map ? _map(data) : const <String, dynamic>{};
        final raw = data is List ? data : wrapper['reviews'] ?? wrapper['data'];
        if (raw is! List) {
          throw const FormatException('Invalid reviews response');
        }
        final current = _number(
          wrapper['current_page'] ?? meta?['current_page'],
        );
        final last = _number(wrapper['last_page'] ?? meta?['last_page']);
        return BusinessReviewPage(
          items: raw
              .map((item) => BusinessReview.fromJson(_map(item)))
              .toList(),
          page: current == 0 ? page : current,
          hasMore:
              last > (current == 0 ? page : current) ||
              wrapper['next_page_url'] != null ||
              meta?['next_page_url'] != null,
        );
      },
    );
  }

  Future<FollowingBusinessPage> getFollowing({int page = 1}) async {
    final response = await _client.get(
      'following',
      queryParameters: {'per_page': 12, 'page': page},
    );
    final meta = ApiResponseParser.envelope(response).meta;
    return ApiResponseParser.requireData(
      response,
      parser: (data) {
        final wrapper = data is Map ? _map(data) : const <String, dynamic>{};
        final raw = data is List
            ? data
            : wrapper['following'] ?? wrapper['items'] ?? wrapper['data'];
        if (raw is! List) {
          throw const FormatException('Invalid following response');
        }
        final current = _number(
          wrapper['current_page'] ?? meta?['current_page'],
        );
        final last = _number(wrapper['last_page'] ?? meta?['last_page']);
        final items = raw.map((item) {
          final business = BusinessSummary.fromJson(_map(item));
          if (business.slug.isEmpty || business.name.isEmpty) {
            throw const FormatException('Invalid followed business');
          }
          return business;
        }).toList();
        return FollowingBusinessPage(
          items: items,
          page: current == 0 ? page : current,
          hasMore:
              last > (current == 0 ? page : current) ||
              wrapper['next_page_url'] != null ||
              meta?['next_page_url'] != null,
        );
      },
    );
  }
}

Map<String, dynamic> _map(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

int _number(dynamic value) =>
    value is int ? value : int.tryParse(value?.toString() ?? '') ?? 0;
