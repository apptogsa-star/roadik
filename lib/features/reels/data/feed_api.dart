import 'package:dio/dio.dart';
import 'package:roadik/core/constants/end_points.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/core/location/data/location_request_headers.dart';
import 'package:roadik/features/reels/domain/reel_report.dart';

import 'feed_contract.dart';

class FeedApi {
  const FeedApi({
    required ApiClient apiClient,
    LocationRequestHeaders locationHeaders = const LocationRequestHeaders(),
  }) : _apiClient = apiClient, _locationHeaders = locationHeaders;

  final ApiClient _apiClient;
  final LocationRequestHeaders _locationHeaders;

  Future<FeedPage> getFeed(FeedQuery query) async {
    final response = await _apiClient.get(
      'feed',
      queryParameters: query.toParameters(),
      options: Options(
        headers: await _locationHeaders.load(explicit: query.locationHeaders),
      ),
    );
    return ApiResponseParser.requireData(
      response,
      parser: (data) => FeedPage.fromData(_map(data)),
      fallbackMessage: 'Failed to load feed',
    );
  }

  Future<FeedToggleResult> toggleLike(String reel) => _toggleReel(reel, 'like');

  Future<FeedToggleResult> toggleSave(String reel) => _toggleReel(reel, 'save');

  Future<FeedToggleResult> _toggleReel(String reel, String action) async {
    final response = await _apiClient.post(
      '${AppEndPoints.reelsEndPoint}/${Uri.encodeComponent(reel)}/$action',
    );
    return ApiResponseParser.requireData(
      response,
      parser: (data) => FeedToggleResult.fromJson(_map(data), action: action),
      fallbackMessage: 'Failed to update reel',
    );
  }

  Future<FeedToggleResult> setFollowing({
    required String businessSlug,
    required bool follow,
  }) async {
    final body = {'type': 'business', 'slug': businessSlug};
    final response = follow
        ? await _apiClient.post('follows', data: body)
        : await _apiClient.delete('follows', data: body);
    return ApiResponseParser.requireData(
      response,
      parser: (data) => FeedToggleResult.fromJson(_map(data), action: 'follow'),
      fallbackMessage: 'Failed to update follow',
    );
  }

  Future<ReelCommentsPage> getCommentsPage(
    String reelSlug, {
    String? cursor,
    int perPage = 20,
  }) async {
    try {
      final response = await _apiClient.get(
        '${AppEndPoints.reelsEndPoint}/${Uri.encodeComponent(reelSlug)}/comments',
        queryParameters: {
          if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
          'per_page': perPage,
        },
      );
      final data = response.data;
      if (data is Map) {
        final itemsRaw = data['data'];
        final List<ReelCommentItem> items = [];
        if (itemsRaw is List) {
          items.addAll(
            itemsRaw
                .whereType<Map>()
                .map((item) => ReelCommentItem.fromJson(Map<String, dynamic>.from(item))),
          );
        }
        final meta = data['meta'] is Map ? data['meta'] as Map : null;
        final nextCursor = meta?['next_cursor']?.toString();
        final hasMore = meta?['has_more'] == true ||
            (nextCursor != null && nextCursor.isNotEmpty);
        final count = meta?['comments_count'] is int
            ? meta!['comments_count'] as int
            : int.tryParse(meta?['comments_count']?.toString() ?? '');
        return ReelCommentsPage(
          items: items,
          nextCursor: nextCursor,
          hasMore: hasMore,
          commentsCount: count,
        );
      }
    } catch (_) {}
    return const ReelCommentsPage(items: []);
  }

  Future<List<ReelCommentItem>> getComments(String reelSlug) async {
    final page = await getCommentsPage(reelSlug);
    return page.items;
  }

  Future<ReelCommentItem?> postComment({
    required String reelSlug,
    required String body,
  }) async {
    final response = await _apiClient.post(
      '${AppEndPoints.reelsEndPoint}/${Uri.encodeComponent(reelSlug)}/comments',
      data: {'body': body},
    );
    final data = response.data;
    if (data is Map) {
      final itemData = data['data'] ?? data;
      if (itemData is Map) {
        return ReelCommentItem.fromJson(Map<String, dynamic>.from(itemData));
      }
    }
    return null;
  }

  Future<int?> recordView(String reelSlug) async {
    try {
      final response = await _apiClient.post(
        '${AppEndPoints.reelsEndPoint}/${Uri.encodeComponent(reelSlug)}/view',
      );
      final data = response.data;
      if (data is Map) {
        final payload = data['data'] ?? data;
        if (payload is Map && payload['views_count'] != null) {
          return int.tryParse(payload['views_count'].toString());
        }
      }
    } catch (_) {}
    return null;
  }

  Future<List<ReportReasonItem>> getReportReasons() async {
    try {
      final response = await _apiClient.get(AppEndPoints.reportReasonsEndPoint);
      final data = response.data;
      if (data is Map && data['data'] is List) {
        return (data['data'] as List)
            .map((item) => ReportReasonItem.fromJson(item))
            .where((item) => item.key.isNotEmpty)
            .toList();
      } else if (data is List) {
        return data
            .map((item) => ReportReasonItem.fromJson(item))
            .where((item) => item.key.isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  Future<ContentReportResult> submitReport({
    ContentReportTarget target = ContentReportTarget.reel,
    String? reelSlug,
    String? targetSlugOrId,
    required String reason,
    String? note,
  }) async {
    final identifier = targetSlugOrId ?? reelSlug ?? '';
    final endpoint = switch (target) {
      ContentReportTarget.reel =>
        '${AppEndPoints.reelsEndPoint}/${Uri.encodeComponent(identifier)}/report',
      ContentReportTarget.business =>
        '${AppEndPoints.businessesEndPoint}/${Uri.encodeComponent(identifier)}/report',
      ContentReportTarget.seller =>
        '${AppEndPoints.sellersEndPoint}/${Uri.encodeComponent(identifier)}/report',
    };

    try {
      final response = await _apiClient.post(
        endpoint,
        data: {
          'reason': reason,
          if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
        },
      );
      final isSuccess = response.statusCode == 200 || response.statusCode == 201;
      final message = response.data is Map ? response.data['message']?.toString() : null;
      return ContentReportResult(success: isSuccess, message: message);
    } on DioException catch (dioErr) {
      final apiException = ApiResponseParser.exceptionFromDio(dioErr);
      String? redirectBusinessSlug;
      final responseData = dioErr.response?.data;
      if (responseData is Map) {
        final innerData = responseData['data'];
        if (innerData is Map && innerData['business_slug'] != null) {
          redirectBusinessSlug = innerData['business_slug']?.toString();
        } else if (responseData['business_slug'] != null) {
          redirectBusinessSlug = responseData['business_slug']?.toString();
        }
      }
      return ContentReportResult(
        success: false,
        message: apiException.message,
        redirectBusinessSlug: redirectBusinessSlug,
        isValidationError: dioErr.response?.statusCode == 422,
      );
    } catch (e) {
      return ContentReportResult(success: false, message: e.toString());
    }
  }

  static Map<String, dynamic> _map(dynamic data) =>
      data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
}

class ReelCommentItem {
  final int id;
  final String body;
  final String userName;
  final String? userAvatarUrl;
  final DateTime? createdAt;

  const ReelCommentItem({
    required this.id,
    required this.body,
    required this.userName,
    this.userAvatarUrl,
    this.createdAt,
  });

  factory ReelCommentItem.fromJson(Map<String, dynamic> json) {
    final user = json['user'];
    String userName = json['user_name']?.toString() ?? '';
    String? userAvatar;
    if (user is Map) {
      userName = user['name']?.toString() ?? userName;
      userAvatar = user['avatar_url']?.toString();
    } else if (json['avatar_url'] != null) {
      userAvatar = json['avatar_url']?.toString();
    }
    return ReelCommentItem(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      body: json['body']?.toString() ?? '',
      userName: userName,
      userAvatarUrl: userAvatar,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}

class ReelCommentsPage {
  final List<ReelCommentItem> items;
  final String? nextCursor;
  final bool hasMore;
  final int? commentsCount;

  const ReelCommentsPage({
    required this.items,
    this.nextCursor,
    this.hasMore = false,
    this.commentsCount,
  });
}

class FeedToggleResult {
  const FeedToggleResult({this.active, this.count});

  final bool? active;
  final int? count;

  factory FeedToggleResult.fromJson(
    Map<String, dynamic> data, {
    required String action,
  }) {
    final value = switch (action) {
      'like' => data['is_liked'] ?? data['liked'],
      'save' => data['is_saved'] ?? data['saved'],
      _ => data['is_following'] ?? data['following'],
    };
    final rawCount = action == 'like'
        ? data['likes_count']
        : data['followers_count'];
    return FeedToggleResult(
      active: value is bool ? value : null,
      count: rawCount is int
          ? rawCount
          : int.tryParse(rawCount?.toString() ?? ''),
    );
  }
}
