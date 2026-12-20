import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:roadik/core/constants/end_points.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/features/explore/data/models/discovery_models.dart';
import 'reel_authoring_models.dart';

export 'reel_authoring_models.dart';

class ReelCategoryOptionsResult {
  const ReelCategoryOptionsResult({
    required this.categories,
    this.canCreateServiceReels = true,
    this.serviceReelsAwaitingVerification = false,
  });

  final List<DiscoveryCategory> categories;
  final bool canCreateServiceReels;
  final bool serviceReelsAwaitingVerification;
}

class ReelAuthoringApi {
  const ReelAuthoringApi({required ApiClient apiClient}) : _client = apiClient;

  final ApiClient _client;

  static const int _chunkSize = 4 * 1024 * 1024;

  Future<List<DiscoveryCategory>> categoryOptions({String? locale}) async =>
      (await categoryOptionsResult(locale: locale)).categories;

  Future<ReelCategoryOptionsResult> categoryOptionsResult({
    String? locale,
  }) async {
    final response = await _client.get(
      AppEndPoints.reelCategoryOptionsEndPoint,
      queryParameters: {
        if (locale != null && locale.trim().isNotEmpty) 'locale': locale.trim(),
      },
    );
    _logFullResponse(
      'REEL AUTHORING GET /${AppEndPoints.reelCategoryOptionsEndPoint}',
      response.statusCode,
      response.data,
    );
    return ApiResponseParser.requireData(
      response,
      parser: (data) {
        final rawItems = data is List
            ? data
            : data is Map
            ? (data['categories'] ??
                  data['options'] ??
                  data['topics'] ??
                  data['items'] ??
                  const [])
            : const [];
        final categories = rawItems is List
            ? rawItems
                  .whereType<Map>()
                  .map(
                    (raw) =>
                        _normalizeCategoryMap(Map<String, dynamic>.from(raw)),
                  )
                  .map(DiscoveryCategory.fromJson)
                  .toList()
            : const <DiscoveryCategory>[];
        final canCreateServiceReels = data is Map
            ? data['can_create_service_reels'] != false
            : true;
        final awaitingVerification = data is Map
            ? data['service_reels_awaiting_verification'] == true
            : false;
        return ReelCategoryOptionsResult(
          categories: categories,
          canCreateServiceReels: canCreateServiceReels,
          serviceReelsAwaitingVerification: awaitingVerification,
        );
      },
    );
  }

  Map<String, dynamic> _normalizeCategoryMap(Map<String, dynamic> raw) {
    final normalized = <String, dynamic>{...raw};
    normalized['id'] ??= raw['value'];
    normalized['name'] ??= raw['label'] ?? raw['title'] ?? raw['slug'] ?? '';
    final rawChildren = raw['children'];
    if (rawChildren is List) {
      normalized['children'] = rawChildren
          .whereType<Map>()
          .map((child) => _normalizeCategoryMap(Map<String, dynamic>.from(child)))
          .toList();
    }
    return normalized;
  }

  Future<List<ReelCatalogOption>> vehicleOptions(
    String resource, {
    Map<String, dynamic>? query,
  }) async {
    const resources = {
      'makes',
      'models',
      'generations',
      'trims',
      'years',
      'mileage-bands',
    };
    if (!resources.contains(resource)) throw ArgumentError.value(resource);
    final response = await _client.get(
      'vehicle/$resource',
      queryParameters: query,
    );
    return ApiResponseParser.requireData(
      response,
      parser: (data) {
        final items = _requiredMap(data)['items'];
        if (items is! List) {
          throw const FormatException('Vehicle items are missing');
        }
        return items
            .map((item) => ReelCatalogOption.fromJson(_requiredMap(item)))
            .toList();
      },
    );
  }

  Future<String> uploadMedia(XFile file, ReelMediaType mediaType) async {
    final length = await file.length();
    if (length == 0) throw ArgumentError('Media file is empty');
    if (length <= _chunkSize) {
      final response = await _uploadPart(
        await file.readAsBytes(),
        file.name,
        mediaType,
      );
      return _token(response);
    }

    final uuid =
        '${DateTime.now().microsecondsSinceEpoch}-${file.name.hashCode}';
    final total = (length + _chunkSize - 1) ~/ _chunkSize;
    try {
      for (var index = 0; index < total; index++) {
        final start = index * _chunkSize;
        final end = start + _chunkSize < length ? start + _chunkSize : length;
        final bytes = Uint8List.fromList(
          await file.openRead(start, end).expand((part) => part).toList(),
        );
        final response = await _uploadPart(
          bytes,
          file.name,
          mediaType,
          uuid: uuid,
          index: index,
        );
        _requireSuccess(response);
      }
      final merged = await _client.post(
        'reels/media/merge',
        data: {
          'media_type': mediaType.name,
          'dzuuid': uuid,
          'dztotalchunkcount': total,
          'dzfilename': file.name,
        },
      );
      return _token(merged);
    } catch (_) {
      try {
        await discardMedia(uuid: uuid);
      } catch (_) {
        // Preserve the upload/merge error; chunk cleanup is best effort.
      }
      rethrow;
    }
  }

  Future<Response> _uploadPart(
    Uint8List bytes,
    String name,
    ReelMediaType type, {
    String? uuid,
    int? index,
  }) => _client.post(
    'reels/media/upload-chunk',
    data: FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: name),
      'media_type': type.name,
      if (uuid != null) 'dzuuid': uuid,
      if (index != null) 'dzchunkindex': index,
    }),
  );

  Future<ManagedReel> createDraft(ReelDraftInput input) async {
    final response = await _client.post('reels', data: input.toJson());
    return ApiResponseParser.requireData(
      response,
      parser: ManagedReel.fromData,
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

  Future<ManagedReel> getManage(String reelId) async {
    final response = await _client.get(
      'reels/${Uri.encodeComponent(reelId)}/manage',
    );
    _logFullResponse(
      'REEL AUTHORING GET /reels/$reelId/manage',
      response.statusCode,
      response.data,
    );
    return ApiResponseParser.requireData(
      response,
      parser: ManagedReel.fromData,
    );
  }

  Future<ManagedReel> update(
    String reelId,
    Map<String, dynamic> changes,
  ) async {
    if (kDebugMode) {
      debugPrint('================ BEGIN REEL AUTHORING PUT /reels/$reelId REQUEST ================');
      debugPrint(const JsonEncoder.withIndent('  ').convert(changes));
    }
    final response = await _client.put(
      'reels/${Uri.encodeComponent(reelId)}',
      data: changes,
    );
    _logFullResponse(
      'REEL AUTHORING PUT /reels/$reelId',
      response.statusCode,
      response.data,
    );
    return ApiResponseParser.requireData(
      response,
      parser: ManagedReel.fromData,
    );
  }

  Future<void> delete(String reelId) async {
    _requireSuccess(
      await _client.delete('reels/${Uri.encodeComponent(reelId)}'),
    );
  }

  Future<void> discardMedia({String? token, String? uuid}) async {
    if (token == null && uuid == null) return;
    _requireSuccess(
      await _client.delete(
        'reels/media',
        data: {
          if (token != null) 'token': token,
          if (uuid != null) 'dzuuid': uuid,
        },
      ),
    );
  }

  String _token(Response response) => ApiResponseParser.requireData(
    response,
    parser: (data) {
      final token = _requiredMap(data)['token']?.toString();
      if (token == null || token.isEmpty) {
        throw const FormatException('Media token is missing');
      }
      return token;
    },
  );

  void _requireSuccess(Response response) {
    final envelope = ApiResponseParser.envelope(response);
    if (!envelope.status) {
      throw ApiException(
        statusCode: response.statusCode,
        message: envelope.message,
        errors: envelope.errors,
        meta: envelope.meta,
      );
    }
  }
}

Map<String, dynamic> _requiredMap(dynamic data) {
  if (data is Map) return Map<String, dynamic>.from(data);
  throw const FormatException('Invalid reel response');
}
