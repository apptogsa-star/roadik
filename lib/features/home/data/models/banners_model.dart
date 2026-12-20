class BannerResponseModel {
  final List<BannerModel> data;

  const BannerResponseModel({required this.data});

  factory BannerResponseModel.fromJson(Map<String, dynamic> json) {
    return BannerResponseModel(
      data: (json['data'] as List)
          .map((e) => BannerModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class BannerModel {
  final int id;
  final int? categoryId;
  final String? categorySlug;
  final String image;
  final String? fallbackImage;
  final String? type;
  final String? title;
  final String? description;
  final String? buttonText;
  final int? storeId; // Added back for UI compatibility
  final String? buttonUrl;
  final Map<String, dynamic>? deepLink;
  final Map<String, dynamic>? link;

  const BannerModel({
    required this.id,
    this.categoryId,
    this.categorySlug,
    required this.image,
    this.fallbackImage,
    this.type,
    this.title,
    this.description,
    this.buttonText,
    this.storeId,
    this.buttonUrl,
    this.deepLink,
    this.link,
  });

  bool get hasRemoteImage =>
      _isRemoteImageUrl(image) || _isRemoteImageUrl(fallbackImage);

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    final mobileImage = _nonEmptyText(json['mobile_image']);
    final desktopImage = _nonEmptyText(json['image']);
    final primaryImage = mobileImage ?? desktopImage ?? '';
    final fallbackImage =
        mobileImage != null && desktopImage != null && desktopImage != mobileImage
        ? desktopImage
        : null;

    return BannerModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      categoryId: int.tryParse(json['category_id']?.toString() ?? ''),
      categorySlug: _nonEmptyText(json['category_slug']),
      image: primaryImage,
      fallbackImage: fallbackImage,
      type: _nonEmptyText(json['type']),
      title: _nonEmptyText(json['title']),
      description:
          _nonEmptyText(json['description']) ?? _nonEmptyText(json['subtitle']),
      buttonText: _nonEmptyText(json['button_text']),
      storeId: int.tryParse(
        json['store_id']?.toString() ?? json['shop_id']?.toString() ?? '',
      ),
      buttonUrl: _nonEmptyText(json['button_url']),
      deepLink: json['deep_link'] is Map
          ? Map<String, dynamic>.from(json['deep_link'] as Map)
          : null,
      link: json['link'] is Map
          ? Map<String, dynamic>.from(json['link'] as Map)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'category_slug': categorySlug,
      'image': image,
      'fallback_image': fallbackImage,
      'type': type,
      'title': title,
      'description': description,
      'button_text': buttonText,
      'store_id': storeId,
      'button_url': buttonUrl,
      'deep_link': deepLink,
      'link': link,
    };
  }

  static bool _isRemoteImageUrl(String? url) {
    if (url == null) return false;
    final trimmed = url.trim().toLowerCase();
    return trimmed.startsWith('http://') || trimmed.startsWith('https://');
  }

  static String? _nonEmptyText(dynamic value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }
}

class PromotionBannerModel {
  final int id;
  final String image;
  final String? link;
  final int? shopId;
  final String? shopSlug;
  final String? type;
  final String? title;

  const PromotionBannerModel({
    required this.id,
    required this.image,
    this.link,
    this.shopId,
    this.shopSlug,
    this.type,
    this.title,
  });

  factory PromotionBannerModel.fromJson(Map<String, dynamic> json) {
    return PromotionBannerModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      image: json['image']?.toString() ?? '',
      link: json['link']?.toString(),
      shopId: int.tryParse(json['shop_id']?.toString() ?? ''),
      shopSlug: json['shop_slug']?.toString(),
      type: json['type']?.toString(),
      title: json['title']?.toString(),
    );
  }

  // Helper to convert to BannerModel if needed for display
  BannerModel toBanner() {
    return BannerModel(
      id: id,
      image: image,
      type: type,
      title: title,
      storeId: shopId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image': image,
      'link': link,
      'shop_id': shopId,
      'shop_slug': shopSlug,
      'type': type,
      'title': title,
    };
  }
}
