import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'business_write_models.dart';

export 'business_write_models.dart';

const _base = 'business-portal';

/// The pre-publication business endpoints do not require a live portal.
class BusinessWriteApi {
  const BusinessWriteApi({required ApiClient apiClient}) : _client = apiClient;

  final ApiClient _client;

  Future<BusinessProfileState> getProfile() async {
    final response = await _client.get('$_base/profile');
    if (kDebugMode) {
      try {
        debugPrint(
          '[BUSINESS PORTAL GET /business-portal/profile RESPONSE] status=${response.statusCode}\n'
          '${const JsonEncoder.withIndent('  ').convert(response.data)}',
        );
      } catch (_) {
        debugPrint(
          '[BUSINESS PORTAL GET /business-portal/profile RESPONSE] status=${response.statusCode} data=${response.data}',
        );
      }
    }
    return _parse(response, BusinessProfileState.fromJson);
  }

  Future<BusinessProfileState> createProfile(
    Map<String, dynamic> fields, {
    String? logoPath,
    String? coverPath,
  }) async => _parse(
    await _client.post(
      '$_base/profile',
      data: await _profileData(
        fields,
        logoPath: logoPath,
        coverPath: coverPath,
      ),
    ),
    BusinessProfileState.fromJson,
  );

  Future<BusinessProfileState> updateProfile(
    Map<String, dynamic> fields, {
    String? logoPath,
    String? coverPath,
    bool removeLogo = false,
    bool removeCover = false,
  }) async => _parse(
    await _client.put(
      '$_base/profile',
      data: await _profileData(
        fields,
        logoPath: logoPath,
        coverPath: coverPath,
        removeLogo: removeLogo,
        removeCover: removeCover,
      ),
    ),
    BusinessProfileState.fromJson,
  );

  Future<void> publish() async =>
      _success(await _client.post('$_base/publish'));

  Future<BusinessBranchList> getBranches() async =>
      _parse(await _client.get('$_base/branches'), BusinessBranchList.fromJson);

  Future<BusinessBranch> createBranch(Map<String, dynamic> fields) async =>
      _parse(
        await _client.post('$_base/branches', data: fields),
        BusinessBranch.fromResponse,
      );

  Future<BusinessBranch> updateBranch(
    String id,
    Map<String, dynamic> fields,
  ) async => _parse(
    await _client.put(
      '$_base/branches/${Uri.encodeComponent(id)}',
      data: fields,
    ),
    BusinessBranch.fromResponse,
  );

  Future<void> deleteBranch(String id) async => _success(
    await _client.delete('$_base/branches/${Uri.encodeComponent(id)}'),
  );

  Future<BusinessGeocode> geocode(
    String address, {
    String? cityId,
    bool suggest = false,
  }) async => _parse(
    await _client.get(
      '$_base/geocode',
      queryParameters: {
        'address': address.trim(),
        if (cityId?.isNotEmpty == true) 'city_id': cityId,
        'suggest': suggest ? 1 : 0,
      },
    ),
    BusinessGeocode.fromJson,
  );

  Future<BusinessVerification> getVerification() async {
    final response = await _client.get('$_base/verification');
    if (kDebugMode) {
      try {
        debugPrint(
          '[BUSINESS PORTAL GET /business-portal/verification RESPONSE] status=${response.statusCode}\n'
          '${const JsonEncoder.withIndent('  ').convert(response.data)}',
        );
      } catch (_) {
        debugPrint(
          '[BUSINESS PORTAL GET /business-portal/verification RESPONSE] status=${response.statusCode} data=${response.data}',
        );
      }
    }
    return _parse(response, BusinessVerification.fromJson);
  }

  Future<BusinessVerification?> uploadDocument(String slug, String path) async {
    if (slug.isEmpty || path.isEmpty) {
      throw ArgumentError('Document is required');
    }
    final form = FormData.fromMap({
      'document': await MultipartFile.fromFile(path),
    });
    final response = await _client.post(
      '$_base/verification/documents/${Uri.encodeComponent(slug)}',
      data: form,
    );
    if (kDebugMode) {
      debugPrint(
        '[BUSINESS PORTAL POST $_base/verification/documents/$slug RESPONSE] status=${response.statusCode} data=${response.data}',
      );
    }
    _success(response);
    return _optionalVerification(response);
  }

  Future<BusinessVerification?> deleteDocumentMedia(
    String slug,
    String mediaId,
  ) async {
    if (slug.isEmpty || mediaId.isEmpty) {
      throw ArgumentError('Document slug and media ID are required');
    }
    final response = await _client.delete(
      '$_base/verification/documents/${Uri.encodeComponent(slug)}/media/${Uri.encodeComponent(mediaId)}',
    );
    if (kDebugMode) {
      debugPrint(
        '[BUSINESS PORTAL DELETE $_base/verification/documents/$slug/media/$mediaId RESPONSE] status=${response.statusCode} data=${response.data}',
      );
    }
    _success(response);
    return _optionalVerification(response);
  }

  BusinessVerification? _optionalVerification(Response response) {
    final envelope = ApiResponseParser.envelope(response);
    final data = envelope.data;
    if (data is Map && data['verification'] is Map) {
      return BusinessVerification.fromJson(Map<String, dynamic>.from(data));
    }
    return null;
  }

  Future<void> submitVerification() async {
    final response = await _client.post('$_base/verification/submit');
    if (kDebugMode) {
      debugPrint(
        '[BUSINESS PORTAL POST $_base/verification/submit RESPONSE] status=${response.statusCode} data=${response.data}',
      );
    }
    _success(response);
  }

  Future<dynamic> _profileData(
    Map<String, dynamic> fields, {
    String? logoPath,
    String? coverPath,
    bool removeLogo = false,
    bool removeCover = false,
  }) async {
    final removals = {
      if (removeLogo) 'remove_logo': true,
      if (removeCover) 'remove_cover': true,
    };
    if (logoPath == null && coverPath == null) return {...fields, ...removals};
    final normalized = <String, dynamic>{};
    for (final entry in {...fields, ...removals}.entries) {
      final v = entry.value;
      if (v is bool) {
        normalized[entry.key] = v ? '1' : '0';
      } else if (v != null) {
        normalized[entry.key] = v;
      }
    }
    return FormData.fromMap({
      ...normalized,
      if (logoPath != null) 'logo': await MultipartFile.fromFile(logoPath),
      if (coverPath != null) 'cover': await MultipartFile.fromFile(coverPath),
    });
  }

  T _parse<T>(Response response, T Function(Map<String, dynamic>) parser) =>
      ApiResponseParser.requireData(
        response,
        parser: (data) => parser(_map(data)),
      );

  void _success(Response response) {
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

Map<String, dynamic> _map(dynamic raw) {
  if (raw is Map<String, dynamic>) return raw;
  if (raw is Map) return Map<String, dynamic>.from(raw);
  throw const FormatException('Invalid business response');
}
