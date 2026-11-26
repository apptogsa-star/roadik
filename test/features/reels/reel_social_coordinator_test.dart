import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/reels/data/feed_api.dart';
import 'package:roadik/features/reels/presentation/reel_social_coordinator.dart';
import 'package:roadik/features/reels/services/reel_cache_service.dart';

class _RecordingFeedApi extends FeedApi {
  _RecordingFeedApi() : super(apiClient: ApiClient(dio: Dio()));
  String? likedReel;

  @override
  Future<FeedToggleResult> toggleLike(String reel) async {
    likedReel = reel;
    return const FeedToggleResult(active: true, count: 8);
  }
}

void main() {
  test('deferred Like is sent once after login', () async {
    final coordinator = ReelSocialCoordinator();
    final api = _RecordingFeedApi();
    coordinator.defer(reelSlug: 'live-reel', action: ReelSocialAction.like);

    expect(coordinator.hasPendingAction, isTrue);
    expect(coordinator.pendingReelSlug, 'live-reel');
    expect(await coordinator.resume(api), isTrue);
    expect(api.likedReel, 'live-reel');
    expect(coordinator.hasPendingAction, isFalse);
    expect(await coordinator.resume(api), isFalse);
  });
}
