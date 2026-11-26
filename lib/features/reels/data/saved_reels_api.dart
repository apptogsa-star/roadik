import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';

class SavedReelsApi {
  const SavedReelsApi({required ApiClient apiClient}) : _client = apiClient;

  final ApiClient _client;

  Future<SavedReelsPage> getSavedReels({int page = 1, int perPage = 12}) async {
    final response = await _client.get('saved-reels', queryParameters: {
      'page': page < 1 ? 1 : page,
      'per_page': perPage.clamp(1, 50),
    });
    final envelope = ApiResponseParser.envelope(response);
    if (!envelope.status) {
      throw ApiException(
        statusCode: response.statusCode,
        message: envelope.message.isEmpty ? 'Failed to load saved reels' : envelope.message,
        errors: envelope.errors,
      );
    }
    final data = envelope.data;
    final wrapper = _asMap(data);
    final raw = data is List ? data : wrapper['items'] ?? wrapper['saved_reels'] ?? wrapper['data'];
    if (raw is! List) throw const FormatException('Invalid saved reels response');
    final items = <FeedReel>[];
    for (final item in raw) {
      if (item is! Map) throw const FormatException('Invalid saved reel');
      final reel = FeedReel.fromJson(Map<String, dynamic>.from(item));
      if (reel.slug.isEmpty) throw const FormatException('Saved reel has no slug');
      items.add(reel);
    }
    final meta = envelope.meta ?? const <String, dynamic>{};
    final current = _integer(wrapper['current_page'] ?? meta['current_page']) ?? (page < 1 ? 1 : page);
    final last = _integer(wrapper['last_page'] ?? meta['last_page']);
    final next = wrapper['next_page_url'] ?? meta['next_page_url'];
    return SavedReelsPage(
      items: items,
      page: current,
      hasMore: (last != null && current < last) || _string(next) != null,
    );
  }

  Future<bool> toggleSave(String reel) async {
    if (reel.trim().isEmpty) throw const FormatException('Reel slug is required');
    final response = await _client.post('reels/${Uri.encodeComponent(reel.trim())}/save');
    final envelope = ApiResponseParser.envelope(response);
    if (!envelope.status) {
      throw ApiException(
        statusCode: response.statusCode,
        message: envelope.message.isEmpty ? 'Failed to update saved reel' : envelope.message,
        errors: envelope.errors,
      );
    }
    final data = _asMap(envelope.data);
    final saved = data['is_saved'] ?? data['saved'];
    if (saved is! bool) throw const FormatException('Invalid save result');
    return saved;
  }
}

class SavedReelsPage {
  const SavedReelsPage({required this.items, required this.page, required this.hasMore});

  final List<FeedReel> items;
  final int page;
  final bool hasMore;
}

Map<String, dynamic> _asMap(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

int? _integer(dynamic value) =>
    value is int ? value : int.tryParse(value?.toString() ?? '');

String? _string(dynamic value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}
