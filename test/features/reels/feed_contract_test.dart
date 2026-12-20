import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';

void main() {
  test('parses a live photo reel and suppresses contact for sold items', () {
    final reel = FeedReel.fromJson({
      'slug': 'polish-offer',
      'reference': 'RLD-17',
      'caption': 'عرض تلميع',
      'seller_name': 'مركز التلميع',
      'business_slug': 'polish-center',
      'is_business_listing': true,
      'media_mode': 'photos',
      'photos': ['https://example.com/photo.webp'],
      'video_url': null,
      'is_general': false,
      'is_sold': true,
      'is_own_reel': false,
      'is_contactable': true,
      'has_contact_options': true,
      'offers_inquiry': true,
      'overlay_cta_mode': 'detail',
      'phone_url': 'tel:201234567890',
      'likes_count': 7,
      'is_liked': true,
      'is_saved': false,
      'show_follow_provider': true,
      'can_follow_provider': true,
      'is_following_provider': false,
    });

    expect(reel.slug, 'polish-offer');
    expect(reel.posterUrl, 'https://example.com/photo.webp');
    expect(reel.photoUrls, ['https://example.com/photo.webp']);
    expect(reel.isPhotoOnly, isTrue);
    expect(reel.canContact, isFalse);
    expect(reel.canShowFollow, isTrue);
    expect(reel.likesCount, 7);
    expect(reel.isLiked, isTrue);
  });

  test('general reels and own reels never allow commercial contact', () {
    final base = <String, dynamic>{
      'slug': 'example',
      'is_contactable': true,
      'has_contact_options': true,
      'offers_inquiry': true,
      'overlay_cta_mode': 'detail',
    };
    expect(
      FeedReel.fromJson({...base, 'is_general': true}).canContact,
      isFalse,
    );
    expect(
      FeedReel.fromJson({...base, 'is_own_reel': true}).canContact,
      isFalse,
    );
    expect(
      FeedReel.fromJson({...base, 'overlay_cta_mode': 'none'}).canContact,
      isFalse,
    );
    expect(
      FeedReel.fromJson({...base, 'overlay_cta_mode': 'link'}).canContact,
      isFalse,
    );
  });

  test('a page without next cursor cannot request the same page forever', () {
    final page = FeedPage.fromData({
      'items': <dynamic>[],
      'tab': 'for_you',
      'tabs': ['for_you', 'following'],
      'has_more': true,
      'next_cursor': null,
      'next_cycle': 0,
    });

    expect(page.tabs, ['for_you', 'following']);
    expect(page.hasLoadableNextPage, isFalse);
  });

  test('Feed query sends documented filters and paired cursor values', () {
    const query = FeedQuery(
      locale: 'ar',
      tab: 'following',
      category: 'detailing',
      near: true,
      make: 'toyota',
      model: 'corolla',
      cursor: 'next-token',
      cycle: 2,
    );

    expect(query.toParameters(), {
      'locale': 'ar',
      'tab': 'following',
      'per_page': 10,
      'category': 'detailing',
      'near': 1,
      'make': 'toyota',
      'model': 'corolla',
      'cursor': 'next-token',
      'cycle': 2,
    });
  });

  test(
    'video reel without thumbnail or photos leaves posterUrl empty instead of seller_avatar',
    () {
      final reel = FeedReel.fromJson({
        'id': 11,
        'slug': 'video-without-cover',
        'caption': 'Toyota Corolla 2019',
        'video_url': 'https://www.goroadik.com/reels/video-without-cover/stream',
        'photos': <dynamic>[],
        'thumbnail_url': null,
        'poster_url': null,
        'cover_url': null,
        'seller_avatar': 'https://www.goroadik.com/storage/logo.webp',
      });

      expect(reel.posterUrl, isEmpty);
      expect(
        reel.videoUrl,
        'https://www.goroadik.com/reels/video-without-cover/stream',
      );
    },
  );

  test(
    'reel posterUrl resolves from photos, thumbnail_url, poster_url, or cover_url when present',
    () {
      final fromPhoto = FeedReel.fromJson({
        'id': 12,
        'slug': 'photo-reel',
        'photos': ['https://www.goroadik.com/storage/car-1.webp'],
        'seller_avatar': 'https://www.goroadik.com/storage/logo.webp',
      });
      final fromCover = FeedReel.fromJson({
        'id': 13,
        'slug': 'cover-reel',
        'video_url': 'https://www.goroadik.com/reels/cover-reel/stream',
        'cover_url': 'https://www.goroadik.com/storage/custom-cover.webp',
        'seller_avatar': 'https://www.goroadik.com/storage/logo.webp',
      });

      expect(
        fromPhoto.posterUrl,
        'https://www.goroadik.com/storage/car-1.webp',
      );
      expect(
        fromCover.posterUrl,
        'https://www.goroadik.com/storage/custom-cover.webp',
      );
    },
  );
}
