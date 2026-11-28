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
  Future<String> get portalPrefix => _resolvePrefix();

  Future<String> _resolvePrefix() async {
    try {
      final response = await _client.get(AppEndPoints.meEndPoint);
      final data = ApiResponseParser.requireData(
        response,
        parser: (value) => _requiredMap(value),
      );
      final user = data['user'] is Map ? _requiredMap(data['user']) : data;
      return user['has_business_profile'] == true ||
              user['has_business_profile'] == 1 ||
              user['has_business_profile']?.toString() == 'true'
          ? 'business-portal'
          : 'seller-portal';
    } catch (_) {
      return AppPreferences().hasBusinessProfile
          ? 'business-portal'
          : 'seller-portal';
    }
  }

  Future<PortalPage<PortalReel>> getReels({
    int page = 1,
    String? status,
    String? type,
  }) async {
    final response = await _client.get(
      '${await portalPrefix}/reels',
      queryParameters: {
        'page': page,
        if (status != null && status.isNotEmpty && status != 'all')
          'status': status,
        if (type != null && type.isNotEmpty && type != 'all') 'type': type,
      },
    );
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
    final response = await _client.get(
      '${await portalPrefix}/leads',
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
    final meta = ApiResponseParser.envelope(response).meta;
    return ApiResponseParser.requireData(
      response,
      parser: (data) =>
          PortalPage.fromData(data, PortalLead.fromJson, meta: meta),
    );
  }

  Future<PortalLead> getLead(String id) async {
    final response = await _client.get(
      '${await portalPrefix}/leads/${Uri.encodeComponent(id)}',
    );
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

  Future<Map<String, dynamic>> getDashboard() async {
    final response = await _client.get('${await portalPrefix}/dashboard');
    return ApiResponseParser.requireData(
      response,
      parser: (data) => _requiredMap(data),
    );
  }

  Future<PortalAnalytics?> getAnalytics() async {
    if (await portalPrefix != 'business-portal') return null;
    final response = await _client.get('business-portal/analytics');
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
    final response = await _client.patch(
      '${await portalPrefix}/leads/${Uri.encodeComponent(lead.id)}',
      data: {'status': status},
    );
    _requireSuccess(response);
  }

  Future<void> replyToLead(PortalLead lead, String message) async {
    final text = message.trim();
    if (!lead.canReplyChat || text.isEmpty || text.length > 2000) {
      throw ArgumentError('Chat reply is not allowed');
    }
    final response = await _client.post(
      '${await portalPrefix}/leads/${Uri.encodeComponent(lead.id)}/messages',
      data: {'message': text},
    );
    _requireSuccess(response);
  }

  Future<void> markLeadRead(String id) =>
      _postAction('leads/${Uri.encodeComponent(id)}/read');

  Future<void> _postAction(String suffix) async {
    final response = await _client.post('${await portalPrefix}/$suffix');
    _requireSuccess(response);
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
