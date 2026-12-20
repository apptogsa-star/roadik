import 'package:roadik/core/utils/media_url_resolver.dart';

class FeedReel {
  const FeedReel({
    required this.slug,
    required this.caption,
    required this.sellerName,
    required this.isGeneral,
    required this.isSold,
    required this.isOwnReel,
    required this.isContactable,
    required this.hasContactOptions,
    required this.offersInquiry,
    required this.overlayCtaMode,
    required this.likesCount,
    required this.commentsCount,
    required this.isLiked,
    required this.isSaved,
    required this.showFollowProvider,
    required this.canFollowProvider,
    required this.isFollowingProvider,
    this.reference,
    this.videoUrl,
    this.posterUrl = '',
    this.photoUrls = const [],
    this.categoryName = '',
    this.businessSlug,
    this.sellerPublicId,
    this.sellerProfileUrl,
    this.intent,
    this.city,
    this.vehicleHeadline,
    this.vehicleSubtitle,
    this.make,
    this.model,
    this.generationName,
    this.trimName,
    this.year,
    this.mileageBand,
    this.mileageLabel,
    this.price,
    this.priceFormatted,
    this.mediaMode,
    this.mediaRatioCompliant = false,
    this.ctaLabel,
    this.phone,
    this.whatsapp,
    this.whatsappUrl,
    this.viewsCount = 0,
    this.leadPrompts = const [],
    this.leadPromptHelper,
    this.listingBadge,
    this.campaignBadge,
    this.sellerCampaignBadge,
    this.displayBadge,
    this.overlayCtaLabel,
    this.sellerAvatarUrl,
    this.categorySlug,
    this.phoneUrl,
    this.shareUrl,
    this.overlayCtaHref,
    this.isBusinessListing = false,
    this.isVerified = false,
  });

  final String slug;
  final String? reference;
  final String caption;
  final String sellerName;
  final String? videoUrl;
  final String posterUrl;
  final List<String> photoUrls;
  final String categoryName;
  final String? businessSlug;
  final String? sellerPublicId;
  final String? sellerProfileUrl;
  final String? intent;
  final String? city;
  final String? vehicleHeadline;
  final String? vehicleSubtitle;
  final String? make;
  final String? model;
  final String? generationName;
  final String? trimName;
  final int? year;
  final String? mileageBand;
  final String? mileageLabel;
  final Object? price;
  final String? priceFormatted;
  final String? mediaMode;
  final bool mediaRatioCompliant;
  final String? ctaLabel;
  final String? phone;
  final String? whatsapp;
  final String? whatsappUrl;
  final int viewsCount;
  final List<ReelLeadPrompt> leadPrompts;
  final String? leadPromptHelper;
  final Object? listingBadge;
  final Object? campaignBadge;
  final Object? sellerCampaignBadge;
  final Object? displayBadge;
  final String? overlayCtaLabel;
  final String? sellerAvatarUrl;
  final String? categorySlug;
  final String? phoneUrl;
  final String? shareUrl;
  final String? overlayCtaHref;
  final bool isBusinessListing;
  final bool isVerified;
  final bool isGeneral;
  final bool isSold;
  final bool isOwnReel;
  final bool isContactable;
  final bool hasContactOptions;
  final bool offersInquiry;
  final String overlayCtaMode;
  final int likesCount;
  final int commentsCount;
  final bool isLiked;
  final bool isSaved;
  final bool showFollowProvider;
  final bool canFollowProvider;
  final bool isFollowingProvider;

  bool get isPhotoOnly => videoUrl == null || videoUrl!.isEmpty;

  bool get canContact =>
      !isSold &&
      !isOwnReel &&
      !isGeneral &&
      overlayCtaMode == 'detail' &&
      (isContactable || hasContactOptions || offersInquiry);

  bool get canShowFollow =>
      showFollowProvider &&
      !isOwnReel &&
      isBusinessListing &&
      businessSlug?.isNotEmpty == true;

  factory FeedReel.fromJson(Map<String, dynamic> json) {
    final photos = json['photos'];
    final category = json['category'];
    final firstPhoto = photos is List && photos.isNotEmpty
        ? _mediaUrl(photos.first)
        : null;
    final videoUrl = MediaUrlResolver.resolve(_string(json['video_url']));
    final sellerAvatarUrl = MediaUrlResolver.resolve(
      _string(json['seller_avatar']),
    );
    final photoUrls = photos is List
        ? photos.map(_mediaUrl).whereType<String>().toList()
        : <String>[];
    return FeedReel(
      slug: _string(json['slug']) ?? _string(json['reference']) ?? '',
      reference: _string(json['reference']),
      caption: _string(json['caption']) ?? '',
      sellerName: _string(json['seller_name']) ?? '',
      videoUrl: videoUrl,
      photoUrls: photoUrls,
      posterUrl:
          firstPhoto ??
          MediaUrlResolver.resolve(_string(json['thumbnail_url'])) ??
          MediaUrlResolver.resolve(_string(json['poster_url'])) ??
          MediaUrlResolver.resolve(_string(json['cover_url'])) ??
          (videoUrl == null ? (sellerAvatarUrl ?? '') : ''),
      categoryName: category is Map
          ? _string(category['name']) ?? ''
          : _string(category) ?? '',
      businessSlug: _string(json['business_slug']),
      sellerPublicId:
          _string(json['seller_public_id']) ??
          _string(
            (json['seller'] is Map
                ? json['seller'] as Map
                : const {})['public_id'],
          ),
      sellerProfileUrl: _string(json['seller_profile_url']),
      intent: _string(json['intent']),
      city: _string(json['city']),
      vehicleHeadline: _string(json['vehicle_headline']),
      vehicleSubtitle: _string(json['vehicle_subtitle']),
      make: _string(json['make']),
      model: _string(json['model']),
      generationName: _string(json['generation_name']),
      trimName: _string(json['trim_name']),
      year: _integer(json['year']),
      mileageBand: _string(json['mileage_band']),
      mileageLabel: _string(json['mileage_label']),
      price: json['price'],
      priceFormatted: _string(json['price_formatted']),
      mediaMode: _string(json['media_mode']),
      mediaRatioCompliant: json['media_ratio_compliant'] == true,
      ctaLabel: _string(json['cta_label']),
      phone: _string(json['phone']),
      whatsapp: _string(json['whatsapp']),
      whatsappUrl: _string(json['whatsapp_url']),
      viewsCount: _integer(json['views_count']) ?? 0,
      leadPrompts: json['lead_prompts'] is List
          ? (json['lead_prompts'] as List)
                .whereType<Map>()
                .map(
                  (item) =>
                      ReelLeadPrompt.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : const [],
      leadPromptHelper: _string(json['lead_prompt_helper']),
      listingBadge: json['listing_badge'],
      campaignBadge: json['campaign_badge'],
      sellerCampaignBadge: json['seller_campaign_badge'],
      displayBadge: json['display_badge'],
      overlayCtaLabel: _string(json['overlay_cta_label']),
      sellerAvatarUrl: sellerAvatarUrl,
      categorySlug: category is Map ? _string(category['slug']) : null,
      phoneUrl: _string(json['phone_url']),
      shareUrl: _string(json['share_url']) ?? _string(json['feed_url']),
      overlayCtaHref: _string(json['overlay_cta_href']),
      isBusinessListing: json['is_business_listing'] == true,
      isVerified: json['verified'] == true || json['is_verified'] == true,
      isGeneral: json['is_general'] == true,
      isSold: json['is_sold'] == true,
      isOwnReel: json['is_own_reel'] == true,
      isContactable: json['is_contactable'] == true,
      hasContactOptions: json['has_contact_options'] == true,
      offersInquiry: json['offers_inquiry'] == true,
      overlayCtaMode: _string(json['overlay_cta_mode']) ?? 'none',
      likesCount: _integer(json['likes_count']) ?? 0,
      commentsCount: _integer(json['comments_count']) ?? 0,
      isLiked: json['is_liked'] == true,
      isSaved: json['is_saved'] == true,
      showFollowProvider: json['show_follow_provider'] == true,
      canFollowProvider: json['can_follow_provider'] == true,
      isFollowingProvider: json['is_following_provider'] == true,
    );
  }

  static String? _mediaUrl(dynamic value) {
    if (value is String) return MediaUrlResolver.resolve(_string(value));
    if (value is Map) {
      return MediaUrlResolver.resolve(
        _string(value['url']) ?? _string(value['path']),
      );
    }
    return null;
  }
}

class ReelLeadPrompt {
  const ReelLeadPrompt({required this.key, required this.label});

  final String key;
  final String label;

  factory ReelLeadPrompt.fromJson(Map<String, dynamic> json) => ReelLeadPrompt(
    key: _string(json['key']) ?? '',
    label: _string(json['label']) ?? '',
  );
}

String? _string(dynamic value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

int? _integer(dynamic value) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '');
}
