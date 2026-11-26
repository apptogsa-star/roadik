import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/core/network/api_exception.dart';
import 'package:roadik/core/network/api_response_parser.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';

class SellerApi {
  const SellerApi({required ApiClient apiClient}) : _client = apiClient;

  final ApiClient _client;

  Future<SellerResult> getSeller(String publicId) async {
    if (publicId.trim().isEmpty) {
      throw const FormatException('Seller public ID is required');
    }
    final response = await _client.get('sellers/${Uri.encodeComponent(publicId.trim())}');
    final envelope = ApiResponseParser.envelope(response);
    if (!envelope.status) {
      throw ApiException(
        statusCode: response.statusCode,
        message: envelope.message.isEmpty ? 'Failed to load seller' : envelope.message,
        errors: envelope.errors,
      );
    }
    final body = _asMap(response.data);
    final data = _asMap(envelope.data);
    final redirect = _asMap(data['redirect'] ?? body['redirect']);
    if (redirect['type'] == 'business') {
      final slug = _string(redirect['slug'] ?? redirect['business_slug']);
      if (slug == null) throw const FormatException('Business redirect has no slug');
      return SellerResult(redirectBusinessSlug: slug);
    }

    final profile = _asMap(data['seller'] ?? data['user'] ?? data['profile']);
    final seller = profile.isEmpty ? data : profile;
    if (seller.isEmpty ||
        !seller.keys.any((key) => const {
          'public_id', 'name', 'display_name', 'avatar_url', 'cover_url', 'reels', 'contact',
        }.contains(key))) {
      throw const FormatException('Invalid seller response');
    }
    final rawReels = seller['reels'] ?? data['reels'];
    if (rawReels != null && rawReels is! List) {
      throw const FormatException('Invalid seller reels');
    }
    final reels = <FeedReel>[];
    for (final item in rawReels is List ? rawReels : const []) {
      if (item is! Map) throw const FormatException('Invalid seller reel');
      final reel = FeedReel.fromJson(Map<String, dynamic>.from(item));
      if (reel.slug.isEmpty) throw const FormatException('Seller reel has no slug');
      reels.add(reel);
    }
    final contact = _asMap(seller['contact'] ?? data['contact']);
    final phone = _string(contact['phone_url'] ?? seller['phone_url']);
    return SellerResult(
      seller: SellerDetail(
        publicId: _string(seller['public_id']) ?? publicId.trim(),
        name: _string(seller['name'] ?? seller['display_name']),
        avatarUrl: _string(seller['avatar_url'] ?? seller['avatar']),
        coverUrl: _string(seller['cover_url'] ?? seller['cover']),
        category: _string(seller['category_name'] ?? seller['category']),
        city: _string(seller['city']),
        phoneUrl: contact['has_phone'] == false ? null : phone,
        reels: reels,
      ),
    );
  }
}

class SellerResult {
  const SellerResult({this.seller, this.redirectBusinessSlug});

  final SellerDetail? seller;
  final String? redirectBusinessSlug;
}

class SellerDetail {
  const SellerDetail({
    required this.publicId,
    required this.name,
    required this.reels,
    this.avatarUrl,
    this.coverUrl,
    this.category,
    this.city,
    this.phoneUrl,
  });

  final String publicId;
  final String? name;
  final String? avatarUrl;
  final String? coverUrl;
  final String? category;
  final String? city;
  final String? phoneUrl;
  final List<FeedReel> reels;
}

Map<String, dynamic> _asMap(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

String? _string(dynamic value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}
