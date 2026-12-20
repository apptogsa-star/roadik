import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:video_player/video_player.dart';

enum ReelSocialAction { like, save, follow }

class ReelSocialResult {
  const ReelSocialResult({required this.active, this.count});

  final bool active;
  final int? count;
}

class ReelVideoItem {
  final String id;
  final String videoUrl; // Can be https:// or asset path
  final String thumbnailUrl;
  final List<String> photoUrls;
  final String authorName;
  final String authorCategory;
  final String title;
  final String brandName;
  final int likesCount;
  final int commentsCount;
  final int sharesCount;
  final String audioTitle;
  final bool hasAudio;
  final String? backendReference;
  final String? phoneUrl;
  final bool isDemoData;
  final bool? canContact;
  final bool? showVerified;
  final bool? showFollow;
  final bool canFollowProvider;
  final bool initiallyLiked;
  final bool initiallySaved;
  final bool initiallyFollowing;
  final String? businessSlug;
  final String? sellerPublicId;
  final String? shareUrl;
  final String overlayCtaMode;
  final String? overlayCtaHref;
  final bool isOwnReel;
  final bool isBusinessListing;
  final String? sellerAvatarUrl;
  final String? authorCity;
  final String? intent;

  bool get shouldShowContact => canContact ?? true;
  bool get shouldShowVerified => showVerified ?? true;
  bool get shouldShowFollow => showFollow ?? true;
  bool get isLiveFeedItem => canContact != null;
  bool get shouldOpenBusiness =>
      isLiveFeedItem &&
      overlayCtaMode == 'link' &&
      businessSlug?.isNotEmpty == true;

  const ReelVideoItem({
    required this.id,
    required this.videoUrl,
    required this.thumbnailUrl,
    this.photoUrls = const [],
    required this.authorName,
    required this.authorCategory,
    required this.title,
    this.brandName = 'Roadik Auto',
    this.likesCount = 1240,
    this.commentsCount = 89,
    this.sharesCount = 142,
    this.audioTitle = 'عرض تجريبي بدون صوت',
    this.hasAudio = false,
    this.backendReference,
    this.phoneUrl,
    this.isDemoData = false,
    this.canContact,
    this.showVerified,
    this.showFollow,
    this.canFollowProvider = true,
    this.initiallyLiked = false,
    this.initiallySaved = false,
    this.initiallyFollowing = false,
    this.businessSlug,
    this.sellerPublicId,
    this.shareUrl,
    this.overlayCtaMode = 'detail',
    this.overlayCtaHref,
    this.isOwnReel = false,
    this.isBusinessListing = false,
    this.sellerAvatarUrl,
    this.authorCity,
    this.intent,
  });
}

/// TikTok-Inspired Smart Video Pre-Buffering & Sliding Window Controller Manager
/// Keeps up to 4 video controllers in memory: [previous 1 video, current, next 2 videos],
/// skipping photo-only items so upcoming videos are already buffered before swiping.
/// Streams remote MP4s progressively over HTTP 206 byte ranges so playback starts immediately.
class ReelCacheService {
  static const int _preloadAheadVideos = 2;
  static const int _keepBehindVideos = 1;

  final Map<int, VideoPlayerController> _controllers = {};
  final Set<int> _initializing = {};
  final Set<int> _failed = {};
  Set<int> _windowIndices = const {};
  int? _activeIndex;
  bool _disposed = false;
  bool _playbackEnabled = true;

  bool get isPlaybackEnabled => _playbackEnabled;

  /// Computes which reel indices should hold video controllers around [currentIndex]:
  /// the current item (if video), up to [_preloadAheadVideos] upcoming video items,
  /// and up to [_keepBehindVideos] previous video items (skipping photo-only reels).
  @visibleForTesting
  static Set<int> computeWindowIndices({
    required int currentIndex,
    required List<ReelVideoItem> reels,
    int preloadAhead = _preloadAheadVideos,
    int keepBehind = _keepBehindVideos,
  }) {
    if (currentIndex < 0 || currentIndex >= reels.length) return const {};
    final keep = <int>{};
    if (reels[currentIndex].videoUrl.isNotEmpty) {
      keep.add(currentIndex);
    }

    var aheadFound = 0;
    for (var i = currentIndex + 1;
        i < reels.length && aheadFound < preloadAhead;
        i++) {
      if (reels[i].videoUrl.isNotEmpty) {
        keep.add(i);
        aheadFound++;
      }
    }

    var behindFound = 0;
    for (var i = currentIndex - 1; i >= 0 && behindFound < keepBehind; i--) {
      if (reels[i].videoUrl.isNotEmpty) {
        keep.add(i);
        behindFound++;
      }
    }
    return keep;
  }

  /// Pre-cache and prepare sliding window around [currentIndex]
  Future<void> updateActiveIndex({
    required int currentIndex,
    required List<ReelVideoItem> reels,
    required VoidCallback onControllerReady,
  }) async {
    if (_disposed || currentIndex < 0 || currentIndex >= reels.length) return;
    _activeIndex = currentIndex;

    final indicesToKeep = computeWindowIndices(
      currentIndex: currentIndex,
      reels: reels,
    );
    _windowIndices = indicesToKeep;

    // Only the visible reel is allowed to keep playing.
    for (final entry in _controllers.entries) {
      if (entry.key != currentIndex && entry.value.value.isInitialized) {
        unawaited(entry.value.pause());
      }
    }
    final keysToRemove = _controllers.keys
        .where((k) => !indicesToKeep.contains(k))
        .toList();
    for (final k in keysToRemove) {
      final controller = _controllers.remove(k);
      if (controller != null) await controller.dispose();
    }

    await _initializeIndex(currentIndex, reels, onControllerReady);
    if (_disposed || _activeIndex != currentIndex) return;

    // Pre-warm upcoming videos in order (nearest first), then previous video.
    final upcoming = indicesToKeep.where((i) => i > currentIndex).toList()
      ..sort();
    for (final index in upcoming) {
      unawaited(_initializeIndex(index, reels, onControllerReady));
    }
    final previous = indicesToKeep.where((i) => i < currentIndex).toList()
      ..sort((a, b) => b.compareTo(a));
    for (final index in previous) {
      unawaited(_initializeIndex(index, reels, onControllerReady));
    }
  }

  Future<void> _initializeIndex(
    int index,
    List<ReelVideoItem> reels,
    VoidCallback onReady,
  ) async {
    if (_disposed ||
        index < 0 ||
        index >= reels.length ||
        _initializing.contains(index)) {
      return;
    }
    if (reels[index].videoUrl.isEmpty) {
      _failed.remove(index);
      return;
    }
    final existing = _controllers[index];
    if (existing != null) {
      if (index == _activeIndex &&
          _playbackEnabled &&
          !existing.value.isPlaying) {
        await existing.play();
        if (!_disposed) {
          onReady();
        }
      }
      return;
    }

    _initializing.add(index);
    _failed.remove(index);
    final reel = reels[index];
    VideoPlayerController? controller;

    try {
      if (reel.videoUrl.startsWith('http://') ||
          reel.videoUrl.startsWith('https://')) {
        // Stream progressively via native ExoPlayer / AVPlayer HTTP 206 range requests
        // instead of blocking playback to download entire multi-MB signed MP4 files first.
        controller = VideoPlayerController.networkUrl(
          Uri.parse(reel.videoUrl),
          httpHeaders: const {'User-Agent': 'RoadikMobile/1.0'},
        );
      } else {
        // Local Asset / Demo Video
        controller = VideoPlayerController.asset(reel.videoUrl);
      }

      await controller.initialize();
      if (_disposed ||
          _activeIndex == null ||
          !_windowIndices.contains(index)) {
        await controller.dispose();
        return;
      }
      await controller.setLooping(true);
      await controller.setVolume(1.0);
      _controllers[index] = controller;
      if (index == _activeIndex && _playbackEnabled) {
        await controller.play();
      }
      onReady();
    } catch (e) {
      debugPrint('ReelCacheService: Error initializing index $index: $e');
      if (!_disposed) {
        _failed.add(index);
        onReady();
      }
      if (controller != null && !_controllers.containsKey(index)) {
        await controller.dispose();
      }
    } finally {
      _initializing.remove(index);
    }
  }

  VideoPlayerController? getController(int index) => _controllers[index];
  bool hasError(int index) => _failed.contains(index);

  Future<void> setPlaybackEnabled(bool enabled) async {
    _playbackEnabled = enabled;
    if (_disposed) return;
    if (!enabled) {
      for (final controller in _controllers.values) {
        if (controller.value.isInitialized && controller.value.isPlaying) {
          await controller.pause();
        }
      }
      return;
    }
    if (_activeIndex == null) return;
    final controller = _controllers[_activeIndex];
    if (controller == null || !controller.value.isInitialized) return;
    if (!controller.value.isPlaying) {
      await controller.play();
    }
  }

  Future<void> retryIndex({
    required int index,
    required List<ReelVideoItem> reels,
    required VoidCallback onControllerReady,
  }) async {
    _failed.remove(index);
    await _initializeIndex(index, reels, onControllerReady);
  }

  void disposeAll() {
    _disposed = true;
    _activeIndex = null;
    for (final c in _controllers.values) {
      unawaited(c.dispose());
    }
    _controllers.clear();
    _initializing.clear();
    _failed.clear();
  }
}
