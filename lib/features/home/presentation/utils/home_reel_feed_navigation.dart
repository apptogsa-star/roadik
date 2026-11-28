import 'package:flutter/widgets.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/features/reels/data/reel_demo_media.dart';
import 'package:roadik/features/reels/presentation/widgets/tiktok_style_reel_player.dart';
import 'package:roadik/features/reels/services/reel_cache_service.dart';

class HomeReelFeedNavigation {
  const HomeReelFeedNavigation._();

  static void open(
    BuildContext context, {
    required List<HomeSectionItem> items,
    required int initialIndex,
  }) {
    final demoPosters = ReelDemoMedia.videoByPoster.keys.toList();
    final reels = List.generate(items.length, (index) {
      final raw = items[index].raw;
      final demoPoster = demoPosters[index % demoPosters.length];
      final thumbnail = raw['thumbnail_url']?.toString();
      final reference = (raw['slug'] ?? raw['id'] ?? raw['reference'])
          ?.toString();
      final remoteVideo =
          (raw['video_url'] ?? raw['media_url'])?.toString() ?? '';
      final remoteVideoUri = Uri.tryParse(remoteVideo);
      final hasRemoteVideo =
          remoteVideoUri != null &&
          (remoteVideoUri.scheme == 'https' || remoteVideoUri.scheme == 'http');
      final isDemo =
          reference == null || reference.isEmpty || raw['is_demo'] == true;

      return ReelVideoItem(
        id: reference?.isNotEmpty == true ? reference! : 'demo-$index',
        videoUrl: hasRemoteVideo
            ? remoteVideo
            : ReelDemoMedia.videoForPoster(demoPoster),
        thumbnailUrl: thumbnail?.isNotEmpty == true ? thumbnail! : demoPoster,
        authorName:
            raw['seller_name']?.toString() ??
            raw['business_name']?.toString() ??
            'Roadik',
        authorCategory:
            raw['business_type']?.toString() ?? raw['city']?.toString() ?? '',
        title: raw['caption']?.toString() ?? raw['title']?.toString() ?? '',
        likesCount: _asInt(raw['likes_count']),
        backendReference: isDemo ? null : reference,
        phoneUrl: isDemo ? '+201000000000' : null,
        isDemoData: isDemo,
      );
    });
    TikTokStyleReelPlayer.open(
      context,
      reels: reels,
      initialIndex: initialIndex,
    );
  }

  static int _asInt(dynamic value) =>
      value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? 0;
}
