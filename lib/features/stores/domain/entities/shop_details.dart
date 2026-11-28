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

  const ShopDetails({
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

  String get title => name;
  String get image => logoUrl ?? bannerUrl ?? '';
}
