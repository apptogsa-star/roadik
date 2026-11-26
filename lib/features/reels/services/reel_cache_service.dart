import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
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
  final String? sellerAvatarUrl;
  final String? authorCity;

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
    this.sellerAvatarUrl,
    this.authorCity,
  });
}

/// TikTok-Inspired Smart Video Pre-Caching & Sliding Window Controller Manager
/// Keeps only 3 controllers in memory: [previous (i-1), current (i), next (i+1)]
/// Pre-downloads the next video chunk into local disk cache to eliminate buffering.
class ReelCacheService {
  late final DefaultCacheManager _cacheManager = DefaultCacheManager();
  final Map<int, VideoPlayerController> _controllers = {};
  final Set<int> _initializing = {};
  final Set<int> _failed = {};
  int? _activeIndex;
  bool _disposed = false;
  bool _playbackEnabled = true;

  /// Pre-cache and prepare sliding window around [currentIndex]
  Future<void> updateActiveIndex({
    required int currentIndex,
    required List<ReelVideoItem> reels,
    required VoidCallback onControllerReady,
  }) async {
    if (_disposed || currentIndex < 0 || currentIndex >= reels.length) return;
    _activeIndex = currentIndex;

    // Only the visible reel is allowed to keep playing.
    final indicesToKeep = {currentIndex - 1, currentIndex, currentIndex + 1};
    for (final entry in _controllers.entries) {
      if (entry.key != currentIndex) {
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

    if (currentIndex + 1 < reels.length) {
      unawaited(_initializeIndex(currentIndex + 1, reels, onControllerReady));
    }

    if (currentIndex - 1 >= 0) {
      unawaited(_initializeIndex(currentIndex - 1, reels, onControllerReady));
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
        // TikTok Disk Caching: Fetch from disk cache or download in background
        final fileInfo = await _cacheManager.getFileFromCache(reel.videoUrl);
        File videoFile;
        if (fileInfo != null) {
          videoFile = fileInfo.file;
        } else {
          // Pre-fetch into cache
          videoFile = await _cacheManager.getSingleFile(reel.videoUrl);
        }
        controller = VideoPlayerController.file(videoFile);
      } else {
        // Local Asset / Demo Video
        controller = VideoPlayerController.asset(reel.videoUrl);
      }

      await controller.initialize();
      if (_disposed ||
          _activeIndex == null ||
          (index - _activeIndex!).abs() > 1) {
        await controller.dispose();
        return;
      }
      await controller.setLooping(true);
      await controller.setVolume(1.0);
      _controllers[index] = controller;
      if (index == _activeIndex && _playbackEnabled) await controller.play();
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
    if (_disposed || _activeIndex == null) return;
    final controller = _controllers[_activeIndex];
    if (controller == null || !controller.value.isInitialized) return;
    if (enabled) {
      await controller.play();
    } else {
      await controller.pause();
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
