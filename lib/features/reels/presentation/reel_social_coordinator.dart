import 'package:roadik/features/reels/data/feed_api.dart';
import 'package:roadik/features/reels/services/reel_cache_service.dart';

class ReelSocialCoordinator {
  ReelSocialCoordinator();

  static final ReelSocialCoordinator instance = ReelSocialCoordinator();

  _PendingSocialAction? _pending;

  bool get hasPendingAction => _pending != null;
  String? get pendingReelSlug => _pending?.reelSlug;

  void defer({
    required String reelSlug,
    required ReelSocialAction action,
    String? businessSlug,
    bool wasFollowing = false,
  }) {
    _pending = _PendingSocialAction(
      reelSlug: reelSlug,
      action: action,
      businessSlug: businessSlug,
      wasFollowing: wasFollowing,
    );
  }

  Future<bool> resume(FeedApi api) async {
    final pending = _pending;
    if (pending == null) return false;
    _pending = null;
    try {
      switch (pending.action) {
        case ReelSocialAction.like:
          await api.toggleLike(pending.reelSlug);
        case ReelSocialAction.save:
          await api.toggleSave(pending.reelSlug);
        case ReelSocialAction.follow:
          final slug = pending.businessSlug;
          if (slug == null || slug.isEmpty) return false;
          await api.setFollowing(
            businessSlug: slug,
            follow: !pending.wasFollowing,
          );
      }
      return true;
    } catch (_) {
      return false;
    }
  }
}

class _PendingSocialAction {
  const _PendingSocialAction({
    required this.reelSlug,
    required this.action,
    required this.businessSlug,
    required this.wasFollowing,
  });

  final String reelSlug;
  final ReelSocialAction action;
  final String? businessSlug;
  final bool wasFollowing;
}
