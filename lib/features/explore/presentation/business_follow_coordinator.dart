import 'package:roadik/features/reels/data/feed_api.dart';

class BusinessFollowCoordinator {
  BusinessFollowCoordinator();

  static final instance = BusinessFollowCoordinator();
  String? _pendingBusinessSlug;

  String? get pendingBusinessSlug => _pendingBusinessSlug;

  void defer(String businessSlug) {
    if (businessSlug.isNotEmpty) _pendingBusinessSlug = businessSlug;
  }

  Future<bool> resume(String businessSlug, FeedApi api) async {
    if (_pendingBusinessSlug != businessSlug) return false;
    _pendingBusinessSlug = null;
    try {
      final result = await api.setFollowing(
        businessSlug: businessSlug,
        follow: true,
      );
      return result.active == true;
    } catch (_) {
      return false;
    }
  }
}
