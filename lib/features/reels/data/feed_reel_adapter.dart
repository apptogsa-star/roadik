import 'package:roadik/features/reels/services/reel_cache_service.dart';

import 'feed_contract.dart';

ReelVideoItem feedReelToPlayerItem(FeedReel reel) {
  return ReelVideoItem(
    id: reel.slug,
    backendReference: reel.slug,
    videoUrl: reel.videoUrl ?? '',
    thumbnailUrl: reel.posterUrl,
    photoUrls: reel.photoUrls,
    authorName: reel.sellerName,
    authorCategory: reel.categoryName,
    authorCity: reel.city,
    sellerAvatarUrl: reel.sellerAvatarUrl,
    title: reel.caption,
    brandName: reel.sellerName,
    likesCount: reel.likesCount,
    commentsCount: reel.commentsCount,
    sharesCount: 0,
    audioTitle: '',
    hasAudio: reel.videoUrl != null && reel.videoUrl!.isNotEmpty,
    phoneUrl: reel.canContact ? reel.phoneUrl : null,
    canContact: reel.canContact,
    showVerified: reel.isVerified,
    showFollow: reel.canShowFollow,
    canFollowProvider: reel.canFollowProvider,
    initiallyLiked: reel.isLiked,
    initiallySaved: reel.isSaved,
    initiallyFollowing: reel.isFollowingProvider,
    businessSlug: reel.businessSlug,
    sellerPublicId: reel.sellerPublicId,
    shareUrl: reel.shareUrl,
    overlayCtaMode: reel.overlayCtaMode,
    overlayCtaHref: reel.overlayCtaHref,
    isOwnReel: reel.isOwnReel,
    isBusinessListing: reel.isBusinessListing,
    intent: reel.intent,
  );
}
