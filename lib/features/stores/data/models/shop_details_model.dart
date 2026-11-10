class ShopDetails {
  final int id;
  final int providerId;
  final int categoryId;
  final String name;
  final int views;
  final String slug;
  final String description;
  final String? address;
  final String? city;
  final String? latitude;
  final String? longitude;
  final String? bannerUrl;
  final String? logoUrl;
  final String status;
  final bool isActive;
  final String? linkFace;
  final String? numberWhats;
  final String? linkInsta;
  final String? linkTiktok;
  final String? gmail;
  final String? phone;
  final String? aboutTitle;
  final String? aboutDescription;
  final String? aboutImg;
  final String? qrImg;
  final String? workOur;
  final String deliveryPrice;
  final int reviewsCount;
  final int productsCount;
  final double? reviewsAvgRating;
  final bool isFavorite;
  final bool isFollowing;

  ShopDetails({
    required this.id,
    required this.providerId,
    required this.categoryId,
    required this.name,
    required this.views,
    required this.slug,
    required this.description,
    this.address,
    this.city,
    this.latitude,
    this.longitude,
    this.bannerUrl,
    this.logoUrl,
    required this.status,
    required this.isActive,
    this.linkFace,
    this.numberWhats,
    this.linkInsta,
    this.linkTiktok,
    this.gmail,
    this.phone,
    this.aboutTitle,
    this.aboutDescription,
    this.aboutImg,
    this.qrImg,
    this.workOur,
    required this.deliveryPrice,
    required this.reviewsCount,
    required this.productsCount,
    this.reviewsAvgRating,
    required this.isFavorite,
    required this.isFollowing,
  });

  factory ShopDetails.fromJson(Map<String, dynamic> json) {
    return ShopDetails(
      id: json['id'] ?? 0,
      providerId: json['provider_id'] ?? 0,
      categoryId: json['category_id'] ?? 0,
      name: json['name'] ?? '',
      views: json['views'] ?? 0,
      slug: json['slug'] ?? '',
      description: json['description'] ?? '',
      address: json['address'],
      city: json['city'],
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
      bannerUrl: json['banner_url'] ?? json['banner'],
      logoUrl: json['logo_url'] ?? json['logo'],
      status: json['status'] ?? 'active',
      isActive: json['is_active'] == true || json['is_active'] == 1,
      linkFace: json['link_face'],
      numberWhats: json['number_whats'],
      linkInsta: json['link_insta'],
      linkTiktok: json['link_tiktok'],
      gmail: json['gmail'],
      phone: json['phone'],
      aboutTitle: json['about_title'],
      aboutDescription: json['about_discription'],
      aboutImg: json['about_img'],
      qrImg: json['QR_img'],
      workOur: json['work_our'],
      deliveryPrice: json['delivery_price']?.toString() ?? '0.00',
      reviewsCount: json['reviews_count'] ?? 0,
      productsCount: json['products_count'] ?? 0,
      reviewsAvgRating: json['reviews_avg_rating'] != null 
          ? double.tryParse(json['reviews_avg_rating'].toString()) 
          : null,
      isFavorite: json['is_favorite'] == true || json['is_favorite'] == 1,
      isFollowing: json['is_following'] == true || json['is_following'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'provider_id': providerId,
      'category_id': categoryId,
      'name': name,
      'views': views,
      'slug': slug,
      'description': description,
      'address': address,
      'city': city,
      'latitude': latitude,
      'longitude': longitude,
      'banner_url': bannerUrl,
      'logo_url': logoUrl,
      'status': status,
      'is_active': isActive,
      'link_face': linkFace,
      'number_whats': numberWhats,
      'link_insta': linkInsta,
      'link_tiktok': linkTiktok,
      'gmail': gmail,
      'phone': phone,
      'about_title': aboutTitle,
      'about_discription': aboutDescription,
      'about_img': aboutImg,
      'QR_img': qrImg,
      'work_our': workOur,
      'delivery_price': deliveryPrice,
      'reviews_count': reviewsCount,
      'products_count': productsCount,
      'reviews_avg_rating': reviewsAvgRating,
      'is_favorite': isFavorite,
      'is_following': isFollowing,
    };
  }

  // Compatibility getters for old UI
  String get title => name;
  String get image => logoUrl ?? bannerUrl ?? '';
}
