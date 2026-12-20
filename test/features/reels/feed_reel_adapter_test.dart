import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';
import 'package:roadik/features/reels/data/feed_reel_adapter.dart';
import 'package:roadik/features/reels/services/reel_cache_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('maps live feed flags into the mobile player without demo defaults', () {
    final reel = FeedReel.fromJson({
      'slug': 'general-roadik',
      'caption': 'General Roadik update',
      'seller_name': 'Roadik',
      'business_slug': 'roadik',
      'is_business_listing': true,
      'is_general': true,
      'is_sold': false,
      'is_own_reel': false,
      'is_contactable': false,
      'has_contact_options': false,
      'offers_inquiry': false,
      'overlay_cta_mode': 'none',
      'photos': ['https://example.com/poster.webp'],
      'video_url': null,
      'likes_count': 3,
      'is_liked': true,
      'is_saved': true,
      'show_follow_provider': true,
      'can_follow_provider': false,
      'is_following_provider': false,
    });

    final item = feedReelToPlayerItem(reel);
    expect(item.backendReference, 'general-roadik');
    expect(item.videoUrl, isEmpty);
    expect(item.thumbnailUrl, 'https://example.com/poster.webp');
    expect(item.shouldShowContact, isFalse);
    expect(item.shouldShowVerified, isFalse);
    expect(item.shouldShowFollow, isTrue);
    expect(item.initiallyLiked, isTrue);
    expect(item.initiallySaved, isTrue);
    expect(item.isBusinessListing, isTrue);
    expect(item.isDemoData, isFalse);
  });

  test('normalizes relative seller avatar and defaults isBusinessListing to false', () {
    final reel = FeedReel.fromJson({
      'slug': 'individual-1',
      'caption': 'Personal car',
      'seller_name': 'Omar',
      'seller_avatar': '/user/avatar-1.jpg',
      'is_business_listing': false,
      'is_general': false,
      'is_sold': false,
      'is_own_reel': false,
      'is_contactable': false,
      'has_contact_options': false,
      'offers_inquiry': false,
      'overlay_cta_mode': 'none',
      'photos': ['/storage/reels/car.webp'],
      'video_url': null,
      'likes_count': 0,
      'is_liked': false,
      'is_saved': false,
      'show_follow_provider': false,
      'can_follow_provider': false,
      'is_following_provider': false,
    });

    final item = feedReelToPlayerItem(reel);
    expect(item.isBusinessListing, isFalse);
    expect(
      item.sellerAvatarUrl,
      'https://www.goroadik.com/storage/user/avatar-1.jpg',
    );
    expect(item.thumbnailUrl, 'https://www.goroadik.com/storage/reels/car.webp');
  });

  test('photo-only feed items do not trigger a video playback error', () async {
    final cache = ReelCacheService();
    addTearDown(cache.disposeAll);
    await cache.updateActiveIndex(
      currentIndex: 0,
      reels: const [
        ReelVideoItem(
          id: 'photo-only',
          videoUrl: '',
          thumbnailUrl: 'https://example.com/photo.webp',
          authorName: 'Business',
          authorCategory: '',
          title: 'Photo reel',
        ),
      ],
      onControllerReady: () {},
    );

    expect(cache.hasError(0), isFalse);
    expect(cache.getController(0), isNull);
  });
}
