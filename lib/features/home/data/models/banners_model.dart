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
  final String? type;
  final String? title;
  final String? description;
  final int? storeId; // Added back for UI compatibility
  final String? buttonUrl;
  final Map<String, dynamic>? deepLink;
  final Map<String, dynamic>? link;

  const BannerModel({
    required this.id,
    this.categoryId,
    this.categorySlug,
    required this.image,
    this.type,
    this.title,
    this.description,
    this.storeId,
    this.buttonUrl,
    this.deepLink,
    this.link,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      categoryId: int.tryParse(json['category_id']?.toString() ?? ''),
      categorySlug: json['category_slug']?.toString(),
      image:
          json['image']?.toString() ?? json['mobile_image']?.toString() ?? '',
      type: json['type']?.toString(),
      title: json['title']?.toString(),
      description:
          json['description']?.toString() ?? json['subtitle']?.toString(),
      storeId: int.tryParse(
        json['store_id']?.toString() ?? json['shop_id']?.toString() ?? '',
      ),
      buttonUrl: json['button_url']?.toString(),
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
      'type': type,
      'title': title,
      'description': description,
      'store_id': storeId,
      'button_url': buttonUrl,
      'deep_link': deepLink,
      'link': link,
    };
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
