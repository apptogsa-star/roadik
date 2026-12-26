import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:roadik/core/constants/end_points.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_envelope.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/core/audio/data/sound_preferences.dart';

import '../domain/entities/notification_models.dart';

class NotificationApi {
  const NotificationApi({required ApiClient apiClient}) : _client = apiClient;

  final ApiClient _client;

  Future<NotificationInbox> getNotifications({
    String filter = 'all',
    int perPage = 50,
  }) async {
    try {
      final response = await _client.get(
        AppEndPoints.notificationsEndPoint,
        queryParameters: {'filter': filter, 'per_page': perPage.clamp(1, 50)},
      );
      final envelope = ApiResponseParser.envelope(response);
      _ensureSuccess(
        envelope,
        response.statusCode,
        'Failed to load notifications',
      );
      final data = _asMap(envelope.data);
      final rawItems = envelope.data is List
          ? envelope.data
          : (data['notifications'] ?? data['data'] ?? data['items']);
      final notifications = rawItems is List
          ? rawItems
                .whereType<Map>()
                .map(
                  (item) => NotificationEntry.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList(growable: false)
          : const <NotificationEntry>[];
      final meta = envelope.meta ?? _asMap(data['meta']);
      final rawFilters = meta['filters'];
      final parsedFilters = _parseFilters(rawFilters);
      return NotificationInbox(
        available: true,
        notifications: notifications,
        unreadCount: _intValue(meta['unread_count'] ?? data['unread_count']),
        filters: parsedFilters.keys,
        filterLabels: parsedFilters.labels,
      );
    } on DioException catch (error) {
      if (error.response?.statusCode == 503) {
        return const NotificationInbox(available: false);
      }
      rethrow;
    }
  }

  Future<NotificationUnreadCount> getUnreadCount() async {
    try {
      final response = await _client.get(
        AppEndPoints.notificationUnreadCountEndPoint,
      );
      final envelope = ApiResponseParser.envelope(response);
      _ensureSuccess(
        envelope,
        response.statusCode,
        'Failed to load unread notification count',
      );
      final data = _asMap(envelope.data);
      final available =
          data['available'] != false && envelope.meta?['available'] != false;
      return NotificationUnreadCount(
        available: available,
        count: available
            ? _intValue(
                data['unread_count'] ??
                    data['count'] ??
                    data['unread'] ??
                    envelope.meta?['unread_count'],
              )
            : 0,
      );
    } on DioException catch (error) {
      if (error.response?.statusCode == 503) {
        return const NotificationUnreadCount(available: false, count: 0);
      }
      rethrow;
    }
  }

  Future<void> markRead(String id) async {
    final response = await _client.post(
      '${AppEndPoints.notificationsEndPoint}/${Uri.encodeComponent(id)}/read',
    );
    final envelope = ApiResponseParser.envelope(response);
    _ensureSuccess(
      envelope,
      response.statusCode,
      'Failed to mark notification as read',
    );
  }

  Future<void> markAllRead() async {
    final response = await _client.post(
      '${AppEndPoints.notificationsEndPoint}/read-all',
    );
    final envelope = ApiResponseParser.envelope(response);
    _ensureSuccess(
      envelope,
      response.statusCode,
      'Failed to mark notifications as read',
    );
  }

  Future<NotificationPreferences> getPreferences() async {
    final response = await _client.get(
      AppEndPoints.notificationPreferencesEndPoint,
    );
    if (kDebugMode) {
      try {
        debugPrint(
          '[NOTIFICATION SETTINGS API] GET ${response.requestOptions.uri} '
          'status=${response.statusCode}\n'
          '${const JsonEncoder.withIndent('  ').convert(response.data)}',
        );
      } catch (_) {
        debugPrint(
          '[NOTIFICATION SETTINGS API] GET ${response.requestOptions.uri} '
          'status=${response.statusCode} data=${response.data}',
        );
      }
    }
    final envelope = ApiResponseParser.envelope(response);
    _ensureSuccess(
      envelope,
      response.statusCode,
      'Failed to load notification preferences',
    );
    final data = _asMap(envelope.data);
    return _withSoundPreference(NotificationPreferences.fromJson(data));
  }

  Future<NotificationPreferences> updatePreferences(
    NotificationPreferences preferences,
  ) async {
    const requiredKeys = {
      'notify_leads_in_app',
      'notify_leads_email',
      'notify_leads_whatsapp',
      'notify_leads_live_alert',
      'notify_leads_push',
      'notify_billing_in_app',
      'notify_billing_email',
      'notify_billing_whatsapp',
    };
    if (!preferences.values.keys.toSet().containsAll(requiredKeys)) {
      throw ArgumentError('All notification preference fields are required');
    }
    final payload = {
      for (final key in requiredKeys) key: preferences.values[key]!,
      if (preferences.values.containsKey(SoundPreferences.generalSoundKey))
        SoundPreferences.generalSoundKey:
            preferences.values[SoundPreferences.generalSoundKey]!,
    };
    final response = await _client.put(
      AppEndPoints.notificationPreferencesEndPoint,
      data: payload,
    );
    final envelope = ApiResponseParser.envelope(response);
    _ensureSuccess(
      envelope,
      response.statusCode,
      'Failed to save notification preferences',
    );
    // An older backend may omit the new field from its response. A successful
    // save still keeps the device choice; an explicit server value wins.
    final result = NotificationPreferences.fromJson(_asMap(envelope.data));
    return _withSoundPreference(
      NotificationPreferences(
        values: {
          if (preferences.values.containsKey(SoundPreferences.generalSoundKey))
            SoundPreferences.generalSoundKey:
                preferences.values[SoundPreferences.generalSoundKey]!,
          ...result.values,
        },
        capabilities: result.capabilities,
        categories: result.categories,
      ),
    );
  }

  Future<NotificationPreferences> _withSoundPreference(
    NotificationPreferences preferences,
  ) async {
    final enabled = await const SoundPreferences().acceptServerPreferences(
      preferences.values,
    );
    return NotificationPreferences(
      values: {
        ...preferences.values,
        SoundPreferences.generalSoundKey: enabled,
      },
      capabilities: preferences.capabilities,
      categories: preferences.categories,
    );
  }

  void _ensureSuccess(
    ApiEnvelope<dynamic> envelope,
    int? statusCode,
    String fallback,
  ) {
    if (envelope.status) return;
    throw ApiException(
      statusCode: statusCode,
      message: envelope.message.isNotEmpty ? envelope.message : fallback,
      errors: envelope.errors,
      meta: envelope.meta,
    );
  }

  static ({List<String> keys, Map<String, String> labels}) _parseFilters(
    dynamic rawFilters,
  ) {
    if (rawFilters is Map) {
      final keys = <String>[];
      final labels = <String, String>{};
      for (final entry in rawFilters.entries) {
        final key = entry.key.toString().trim();
        if (key.isEmpty) continue;
        keys.add(key);
        final label = entry.value?.toString().trim() ?? '';
        if (label.isNotEmpty) {
          labels[key] = label;
        }
      }
      return (
        keys: List<String>.unmodifiable(keys),
        labels: Map<String, String>.unmodifiable(labels),
      );
    }
    if (rawFilters is List) {
      final keys = rawFilters
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toList(growable: false);
      return (keys: keys, labels: const <String, String>{});
    }
    return (keys: const <String>[], labels: const <String, String>{});
  }

  static Map<String, dynamic> _asMap(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

  static int _intValue(dynamic value) =>
      value is int ? value : int.tryParse(value?.toString() ?? '') ?? 0;
}
