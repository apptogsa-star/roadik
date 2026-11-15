import 'package:flutter/material.dart';
import '../widgets/tiktok_style_reel_player.dart';
import '../../services/reel_cache_service.dart';
import '../../data/reel_demo_media.dart';
import '../../../home/presentation/widgets/roadik_reels_horizontal_feed.dart';

class ReelsScreen extends StatelessWidget {
  final int initialIndex;

  const ReelsScreen({super.key, this.initialIndex = 0});

  static List<ReelVideoItem> get defaultReels {
    return RoadikReelsHorizontalFeed.reels.map((r) {
      return ReelVideoItem(
        id: r.id,
        videoUrl: ReelDemoMedia.videoForPoster(r.thumbnailPath),
        thumbnailUrl: r.thumbnailPath,
        authorName: r.authorName,
        authorCategory: r.authorCategory,
        title: '${r.title} — السعر: ${r.price} ج.م',
        likesCount: r.likes * 100,
        phoneUrl: '+201000000000',
        isDemoData: true,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: TikTokStyleReelPlayer(
        reels: defaultReels,
        initialIndex: initialIndex,
      ),
    );
  }
}
