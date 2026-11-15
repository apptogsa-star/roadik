import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/features/reels/domain/reel_social_demo.dart';

void main() {
  test('following a creator can be toggled off again', () {
    final following = ReelFollowDemoState();

    expect(following.isFollowing('creator-1'), isFalse);
    following.toggle('creator-1');
    expect(following.isFollowing('creator-1'), isTrue);
    following.toggle('creator-1');
    expect(following.isFollowing('creator-1'), isFalse);
  });
}
