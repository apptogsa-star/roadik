import 'package:roadik/features/stores/domain/entities/shop_details.dart';

export 'package:roadik/features/stores/domain/entities/shop_details.dart';

class ShopDetailsModel {
  static ShopDetails fromJson(Map<String, dynamic> json) => ShopDetails(
    id: _int(json['id']),
    providerId: _int(json['provider_id']),
    categoryId: _int(json['category_id']),
    name: json['name']?.toString() ?? '',
    views: _int(json['views']),
    slug: json['slug']?.toString() ?? '',
    description: json['description']?.toString() ?? '',
    address: json['address']?.toString(),
    city: json['city']?.toString(),
    latitude: json['latitude']?.toString(),
    longitude: json['longitude']?.toString(),
    bannerUrl: (json['banner_url'] ?? json['banner'])?.toString(),
    logoUrl: (json['logo_url'] ?? json['logo'])?.toString(),
    status: json['status']?.toString() ?? 'active',
    isActive: _bool(json['is_active']),
    linkFace: json['link_face']?.toString(),
    numberWhats: json['number_whats']?.toString(),
    linkInsta: json['link_insta']?.toString(),
    linkTiktok: json['link_tiktok']?.toString(),
    gmail: json['gmail']?.toString(),
    phone: json['phone']?.toString(),
    aboutTitle: json['about_title']?.toString(),
    aboutDescription: json['about_discription']?.toString(),
    aboutImg: json['about_img']?.toString(),
    qrImg: json['QR_img']?.toString(),
    workOur: json['work_our']?.toString(),
    deliveryPrice: json['delivery_price']?.toString() ?? '0.00',
    reviewsCount: _int(json['reviews_count']),
    productsCount: _int(json['products_count']),
    reviewsAvgRating: _nullableDouble(json['reviews_avg_rating']),
    isFavorite: _bool(json['is_favorite']),
    isFollowing: _bool(json['is_following']),
  );

  static Map<String, dynamic> toJson(ShopDetails shop) => {
    'id': shop.id,
    'provider_id': shop.providerId,
    'category_id': shop.categoryId,
    'name': shop.name,
    'views': shop.views,
    'slug': shop.slug,
    'description': shop.description,
    'address': shop.address,
    'city': shop.city,
    'latitude': shop.latitude,
    'longitude': shop.longitude,
    'banner_url': shop.bannerUrl,
    'logo_url': shop.logoUrl,
    'status': shop.status,
    'is_active': shop.isActive,
    'link_face': shop.linkFace,
    'number_whats': shop.numberWhats,
    'link_insta': shop.linkInsta,
    'link_tiktok': shop.linkTiktok,
    'gmail': shop.gmail,
    'phone': shop.phone,
    'about_title': shop.aboutTitle,
    'about_discription': shop.aboutDescription,
    'about_img': shop.aboutImg,
    'QR_img': shop.qrImg,
    'work_our': shop.workOur,
    'delivery_price': shop.deliveryPrice,
    'reviews_count': shop.reviewsCount,
    'products_count': shop.productsCount,
    'reviews_avg_rating': shop.reviewsAvgRating,
    'is_favorite': shop.isFavorite,
    'is_following': shop.isFollowing,
  };

  static int _int(dynamic value) => int.tryParse(value?.toString() ?? '') ?? 0;
  static double? _nullableDouble(dynamic value) =>
      value == null ? null : double.tryParse(value.toString());
  static bool _bool(dynamic value) => value == true || value == 1;
}
