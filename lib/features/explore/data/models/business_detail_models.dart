import 'package:roadik/features/explore/data/models/discovery_models.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';

class FollowingBusinessPage {
  const FollowingBusinessPage({
    required this.items,
    required this.page,
    required this.hasMore,
  });

  final List<BusinessSummary> items;
  final int page;
  final bool hasMore;
}

class BusinessReviewPage {
  const BusinessReviewPage({
    required this.items,
    required this.page,
    required this.hasMore,
  });

  final List<BusinessReview> items;
  final int page;
  final bool hasMore;
}

class BusinessDetail {
  const BusinessDetail({
    required this.slug,
    required this.name,
    required this.verified,
    required this.showFollow,
    required this.canFollow,
    required this.isFollowing,
    required this.canReview,
    required this.hasReview,
    required this.requiresLead,
    required this.hasQualifyingLead,
    required this.reels,
    required this.reviews,
    required this.branches,
    this.id,
    this.tagline,
    this.description,
    this.city,
    this.businessType,
    this.logoUrl,
    this.coverUrl,
    this.phoneUrl,
    this.campaignBadge,
    this.reviewsAverage,
    this.reviewsCount = 0,
    this.followersCount = 0,
    this.hasWhatsapp = false,
    this.leadPrompts = const [],
    this.leadPromptHelper,
    this.reelsTotalCount = 0,
    this.feedParams = const {},
    this.isOwner = false,
    this.canReport = true,
  });

  final Object? id;
  final String slug;
  final String name;
  final bool verified;
  final bool showFollow;
  final bool canFollow;
  final bool isFollowing;
  final bool canReview;
  final bool hasReview;
  final bool requiresLead;
  final bool hasQualifyingLead;
  final List<FeedReel> reels;
  final List<BusinessReview> reviews;
  final List<BusinessBranch> branches;
  final String? tagline;
  final String? description;
  final String? city;
  final String? businessType;
  final String? logoUrl;
  final String? coverUrl;
  final String? phoneUrl;
  final String? campaignBadge;
  final double? reviewsAverage;
  final int reviewsCount;
  final int followersCount;
  final bool hasWhatsapp;
  final List<ReelLeadPrompt> leadPrompts;
  final String? leadPromptHelper;
  final int reelsTotalCount;
  final Map<String, dynamic> feedParams;
  final bool isOwner;
  final bool canReport;

  bool get canCall => phoneUrl?.trim().isNotEmpty == true;

  factory BusinessDetail.fromJson(Map<String, dynamic> json) {
    final contact = _map(json['contact']);
    final follow = _map(json['follow']);
    final reviewState = _map(json['review_state']);
    final feedParams = _map(json['feed_params']);
    final isOwner =
        json['is_owner'] == true ||
        json['is_own_business'] == true ||
        json['is_mine'] == true;
    final canReport = json.containsKey('can_report')
        ? json['can_report'] == true
        : !isOwner;
    return BusinessDetail(
      id: json['id'],
      slug: _str(json['slug']) ?? '',
      name: _str(json['name']) ?? '',
      verified: json['verified'] == true,
      showFollow: follow['show_button'] == true,
      canFollow: follow['can_follow'] == true,
      isFollowing: follow['is_following'] == true,
      canReview: reviewState['can_submit'] == true,
      hasReview: reviewState['has_review'] == true,
      requiresLead: reviewState['requires_lead'] == true,
      hasQualifyingLead: reviewState['has_qualifying_lead'] == true,
      tagline: _str(json['tagline']),
      description: _str(json['description']),
      city: _str(json['city']),
      businessType: _str(json['business_type']),
      logoUrl: _str(json['logo_url']),
      coverUrl: _str(json['cover_url']),
      phoneUrl: contact['has_phone'] == true
          ? _str(contact['phone_url'])
          : null,
      hasWhatsapp: contact['has_whatsapp'] == true,
      campaignBadge: _str(json['campaign_badge']),
      reviewsAverage: double.tryParse(json['reviews_avg']?.toString() ?? ''),
      reviewsCount: _number(json['reviews_count']),
      followersCount: _number(json['followers_count']),
      reels: _list(json['reels']).map(FeedReel.fromJson).toList(),
      reviews: _list(json['reviews']).map(BusinessReview.fromJson).toList(),
      branches: _list(json['branches']).map(BusinessBranch.fromJson).toList(),
      leadPrompts: _list(
        json['lead_prompts'],
      ).map(ReelLeadPrompt.fromJson).toList(),
      leadPromptHelper: _str(json['lead_prompt_helper']),
      reelsTotalCount: _number(json['reels_total_count']),
      feedParams: feedParams,
      isOwner: isOwner,
      canReport: canReport,
    );
  }
}

class BusinessReview {
  const BusinessReview({
    required this.rating,
    required this.authorName,
    this.id,
    this.comment,
    this.createdAt,
    this.status,
  });
  final Object? id;
  final int rating;
  final String authorName;
  final String? comment;
  final String? createdAt;
  final String? status;

  factory BusinessReview.fromJson(Map<String, dynamic> json) => BusinessReview(
    id: json['id'],
    rating: _number(json['rating']),
    authorName: _str(json['author_name']) ?? '',
    comment: _str(json['comment']),
    createdAt: _str(json['created_at']),
    status: _str(json['status']),
  );
}

class BusinessBranch {
  const BusinessBranch({
    required this.name,
    required this.city,
    this.id,
    this.address,
    this.latitude,
    this.longitude,
    this.phone,
  });
  final Object? id;
  final String name;
  final String city;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? phone;

  factory BusinessBranch.fromJson(Map<String, dynamic> json) => BusinessBranch(
    id: json['id'],
    name: _str(json['name']) ?? '',
    city: _str(json['city']) ?? '',
    address: _str(json['address']),
    latitude: double.tryParse(json['latitude']?.toString() ?? ''),
    longitude: double.tryParse(json['longitude']?.toString() ?? ''),
    phone: _str(json['phone']),
  );
}

Map<String, dynamic> _map(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

List<Map<String, dynamic>> _list(dynamic value) => value is List
    ? value
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList()
    : const [];

String? _str(dynamic value) {
  final result = value?.toString().trim();
  return result == null || result.isEmpty ? null : result;
}

int _number(dynamic value) =>
    value is int ? value : int.tryParse(value?.toString() ?? '') ?? 0;
