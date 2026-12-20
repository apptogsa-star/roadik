import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/constants/end_points.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'owner_portal_analytics.dart';
import 'owner_portal_models.dart';

export 'owner_portal_analytics.dart';
export 'owner_portal_models.dart';

/// Reads the owner's live portal. The portal is chosen from the current user,
/// never from a plan name or a locally selected merchant type.
class OwnerPortalApi {
  OwnerPortalApi({required ApiClient apiClient}) : _client = apiClient;

  final ApiClient _client;
  String? _lastEffectivePrefix;
  String? _unpublishedBusinessNotice;

  String? get lastEffectivePrefix => _lastEffectivePrefix;
  String? get unpublishedBusinessNotice => _unpublishedBusinessNotice;
  bool get isUsingUnpublishedBusinessFallback =>
      _unpublishedBusinessNotice != null;

  Future<String> get portalPrefix => _resolvePrefix();

  Future<String> _resolvePrefix() async {
    try {
      final response = await _client.get(AppEndPoints.meEndPoint);
      final data = ApiResponseParser.requireData(
        response,
        parser: (value) => _requiredMap(value),
      );
      final user = data['user'] is Map ? _requiredMap(data['user']) : data;
      final prefix =
          user['has_business_profile'] == true ||
              user['has_business_profile'] == 1 ||
              user['has_business_profile']?.toString() == 'true'
          ? 'business-portal'
          : 'seller-portal';
      if (kDebugMode) {
        try {
          debugPrint(
            '[OWNER PORTAL AUTH/ME] resolvedPrefix=$prefix '
            'prefsHasBusiness=${AppPreferences().hasBusinessProfile} '
            'role=${AppPreferences().role}\n'
            '${const JsonEncoder.withIndent('  ').convert(data)}',
          );
        } catch (_) {
          debugPrint(
            '[OWNER PORTAL AUTH/ME] resolvedPrefix=$prefix user=$user',
          );
        }
      }
      return prefix;
    } catch (error) {
      final fallback = AppPreferences().hasBusinessProfile
          ? 'business-portal'
          : 'seller-portal';
      if (kDebugMode) {
        debugPrint(
          '[OWNER PORTAL AUTH/ME ERROR] error=$error -> fallbackPrefix=$fallback',
        );
      }
      return fallback;
    }
  }

  String? _extractErrorMessage(dynamic data) {
    if (data is Map) {
      final msg = data['message']?.toString().trim();
      if (msg != null && msg.isNotEmpty) return msg;
    }
    return null;
  }

  Future<({Response<dynamic> response, String prefix})> _getWithFallback(
    String suffix, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final prefix = await portalPrefix;
    try {
      final response = await _client.get(
        '$prefix/$suffix',
        queryParameters: queryParameters,
      );
      _lastEffectivePrefix = prefix;
      if (prefix == 'business-portal') {
        _unpublishedBusinessNotice = null;
      }
      return (response: response, prefix: prefix);
    } on DioException catch (e) {
      if (prefix == 'business-portal' && e.response?.statusCode == 403) {
        final serverMsg = _extractErrorMessage(e.response?.data);
        if (kDebugMode) {
          debugPrint(
            '[OWNER PORTAL 403 FALLBACK] /$prefix/$suffix returned 403 '
            '(${serverMsg ?? 'forbidden'}) -> retrying /seller-portal/$suffix',
          );
        }
        final fallbackResponse = await _client.get(
          'seller-portal/$suffix',
          queryParameters: queryParameters,
        );
        _lastEffectivePrefix = 'seller-portal';
        _unpublishedBusinessNotice = serverMsg ?? '';
        return (response: fallbackResponse, prefix: 'seller-portal');
      }
      rethrow;
    } on ApiException catch (e) {
      if (prefix == 'business-portal' && e.statusCode == 403) {
        if (kDebugMode) {
          debugPrint(
            '[OWNER PORTAL 403 FALLBACK] /$prefix/$suffix returned 403 '
            '(${e.message}) -> retrying /seller-portal/$suffix',
          );
        }
        final fallbackResponse = await _client.get(
          'seller-portal/$suffix',
          queryParameters: queryParameters,
        );
        _lastEffectivePrefix = 'seller-portal';
        _unpublishedBusinessNotice = e.message;
        return (response: fallbackResponse, prefix: 'seller-portal');
      }
      rethrow;
    }
  }

  Future<String> _effectiveWritePrefix() async {
    if (_unpublishedBusinessNotice != null) return 'seller-portal';
    return await portalPrefix;
  }

  Future<PortalPage<PortalReel>> getReels({
    int page = 1,
    String? status,
    String? type,
  }) async {
    final result = await _getWithFallback(
      'reels',
      queryParameters: {
        'page': page,
        if (status != null && status.isNotEmpty && status != 'all')
          'status': status,
        if (type != null && type.isNotEmpty && type != 'all') 'type': type,
      },
    );
    final prefix = result.prefix;
    final response = result.response;
    if (kDebugMode) {
      try {
        debugPrint(
          '[OWNER PORTAL GET /$prefix/reels RESPONSE] status=${response.statusCode}\n'
          '${const JsonEncoder.withIndent('  ').convert(response.data)}',
        );
      } catch (_) {
        debugPrint(
          '[OWNER PORTAL GET /$prefix/reels RESPONSE] status=${response.statusCode} data=${response.data}',
        );
      }
    }
    final meta = ApiResponseParser.envelope(response).meta;
    return ApiResponseParser.requireData(
      response,
      parser: (data) =>
          PortalPage.fromData(data, PortalReel.fromJson, meta: meta),
    );
  }

  Future<PortalPage<PortalLead>> getLeads({
    int page = 1,
    String? status,
    String? source,
    String? channel,
  }) async {
    final result = await _getWithFallback(
      'leads',
      queryParameters: {
        'page': page,
        if (status != null && status.isNotEmpty && status != 'all')
          'status': status,
        if (source != null && source.isNotEmpty && source != 'all')
          'source': source,
        if (channel != null && channel.isNotEmpty && channel != 'all')
          'channel': channel,
      },
    );
    final response = result.response;
    final meta = ApiResponseParser.envelope(response).meta;
    return ApiResponseParser.requireData(
      response,
      parser: (data) =>
          PortalPage.fromData(data, PortalLead.fromJson, meta: meta),
    );
  }

  Future<PortalLead> getLead(String id) async {
    final result = await _getWithFallback('leads/${Uri.encodeComponent(id)}');
    final response = result.response;
    return ApiResponseParser.requireData(
      response,
      parser: (data) {
        final map = _requiredMap(data);
        return PortalLead.fromJson(
          _requiredMap(map['lead'] is Map ? map['lead'] : map),
        );
      },
    );
  }

  void _logFullResponse(String tag, int? statusCode, Object? payload) {
    if (!kDebugMode) return;
    debugPrint('================ BEGIN $tag (status=$statusCode) ================');
    try {
      final formatted = const JsonEncoder.withIndent('  ').convert(payload);
      for (final line in formatted.split('\n')) {
        debugPrint(line);
      }
    } catch (_) {
      debugPrint(payload.toString());
    }
    debugPrint('================ END $tag ================');
  }

  Future<Map<String, dynamic>> getDashboard() async {
    final result = await _getWithFallback('dashboard');
    final prefix = result.prefix;
    final response = result.response;
    _logFullResponse(
      'OWNER PORTAL GET /$prefix/dashboard',
      response.statusCode,
      response.data,
    );
    return ApiResponseParser.requireData(
      response,
      parser: (data) => _requiredMap(data),
    );
  }

  Future<PortalAnalytics?> getAnalytics() async {
    if (isUsingUnpublishedBusinessFallback) {
      if (kDebugMode) {
        debugPrint(
          '[OWNER PORTAL GET /business-portal/analytics SKIPPED] unpublished business fallback active',
        );
      }
      return null;
    }
    final prefix = await portalPrefix;
    if (prefix != 'business-portal') {
      if (kDebugMode) {
        debugPrint(
          '[OWNER PORTAL GET /business-portal/analytics SKIPPED] prefix=$prefix',
        );
      }
      return null;
    }
    final response = await _client.get('business-portal/analytics');
    _logFullResponse(
      'OWNER PORTAL GET /business-portal/analytics',
      response.statusCode,
      response.data,
    );
    return ApiResponseParser.requireData(
      response,
      parser: (data) => PortalAnalytics.fromJson(_requiredMap(data)),
    );
  }

  Future<void> publishReel(PortalReel reel) async {
    if (!reel.canPublish) throw ArgumentError('Publishing is not allowed');
    await _postAction('reels/${Uri.encodeComponent(reel.id)}/publish');
  }

  Future<void> publishCreatedReel(
    String reelId, {
    required bool canPublish,
  }) async {
    if (reelId.trim().isEmpty || !canPublish) {
      throw ArgumentError('Publishing is not allowed');
    }
    await _postAction('reels/${Uri.encodeComponent(reelId)}/publish');
  }

  Future<void> markReelSold(PortalReel reel) async {
    if (!reel.canMarkSold) throw ArgumentError('Marking sold is not allowed');
    await _postAction('reels/${Uri.encodeComponent(reel.id)}/sold');
  }

  Future<void> deleteReel(PortalReel reel) async {
    if (!reel.canDelete) throw ArgumentError('Deleting is not allowed');
    final response = await _client.delete(
      'reels/${Uri.encodeComponent(reel.id)}',
    );
    _requireSuccess(response);
  }

  Future<void> updateLeadStatus(PortalLead lead, String status) async {
    if (!lead.canSetStatus(status)) {
      throw ArgumentError('Lead status is not allowed');
    }
    final prefix = await _effectiveWritePrefix();
    final response = await _client.patch(
      '$prefix/leads/${Uri.encodeComponent(lead.id)}',
      data: {'status': status},
    );
    _requireSuccess(response);
  }

  Future<void> replyToLead(PortalLead lead, String message) async {
    final text = message.trim();
    if (!lead.canReplyChat || text.isEmpty || text.length > 2000) {
      throw ArgumentError('Chat reply is not allowed');
    }
    final prefix = await _effectiveWritePrefix();
    final response = await _client.post(
      '$prefix/leads/${Uri.encodeComponent(lead.id)}/messages',
      data: {'message': text},
    );
    _requireSuccess(response);
  }

  Future<void> markLeadRead(String id) =>
      _postAction('leads/${Uri.encodeComponent(id)}/read');

  Future<void> _postAction(String suffix) async {
    final prefix = await _effectiveWritePrefix();
    try {
      final response = await _client.post('$prefix/$suffix');
      _requireSuccess(response);
    } on DioException catch (e) {
      if (prefix == 'business-portal' && e.response?.statusCode == 403) {
        _unpublishedBusinessNotice =
            _extractErrorMessage(e.response?.data) ?? '';
        final fallback = await _client.post('seller-portal/$suffix');
        _requireSuccess(fallback);
        return;
      }
      rethrow;
    }
  }

  void _requireSuccess(dynamic response) {
    final envelope = ApiResponseParser.envelope(response);
    if (!envelope.status) {
      throw ApiException(
        statusCode: response.statusCode,
        message: envelope.message.isEmpty ? 'Request failed' : envelope.message,
        errors: envelope.errors,
        meta: envelope.meta,
      );
    }
  }
}

Map<String, dynamic> _requiredMap(dynamic data) {
  if (data is Map) return Map<String, dynamic>.from(data);
  throw const FormatException('Invalid portal response');
}
