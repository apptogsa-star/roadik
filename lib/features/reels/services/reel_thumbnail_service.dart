import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/features/explore/data/discovery_api.dart';
import 'package:roadik/features/reels/data/feed_api.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';
import 'package:roadik/injection_container.dart';

class ReelCoverResolution {
  const ReelCoverResolution({
    this.localFilePath,
    this.remotePosterUrl,
    this.businessLogoUrl,
  });

  final String? localFilePath;
  final String? remotePosterUrl;
  final String? businessLogoUrl;

  bool get hasCover =>
      (localFilePath != null && localFilePath!.isNotEmpty) ||
      (remotePosterUrl != null && remotePosterUrl!.isNotEmpty);
}

class _ResolvedReelMeta {
  const _ResolvedReelMeta({
    this.posterUrl,
    this.videoUrl,
    this.businessLogoUrl,
  });

  final String? posterUrl;
  final String? videoUrl;
  final String? businessLogoUrl;

  Map<String, dynamic> toJson({required bool includeVideoUrl}) => {
    if (posterUrl != null) 'p': posterUrl,
    if (includeVideoUrl && videoUrl != null) 'v': videoUrl,
    if (businessLogoUrl != null) 'l': businessLogoUrl,
  };

  static _ResolvedReelMeta? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final p = _httpOrNull(raw['p']);
    final v = _httpOrNull(raw['v']);
    final l = _httpOrNull(raw['l']);
    if (p == null && v == null && l == null) return null;
    return _ResolvedReelMeta(posterUrl: p, videoUrl: v, businessLogoUrl: l);
  }

  static String? _httpOrNull(dynamic value) {
    final text = value?.toString().trim() ?? '';
    return text.startsWith('http') ? text : null;
  }
}

/// Lightweight, device-safe on-device video first-frame extractor & disk cache.
///
/// Key optimizations:
/// - Parallel native decoding bounded to safe hardware codec limits.
/// - Instant in-memory + persistent disk cache index (frames + cover metadata)
///   so revisited screens render covers synchronously with zero shimmer flash.
/// - Single-request latest-reels batch seeding for Home rail items that omit
///   `thumbnail_url` / `video_url`, eliminating sequential per-card HTTP chains.
/// - Per-item timeout & failure cooldown so a slow/broken video never blocks
///   the rest of the grid.
/// - Reference-counted cancellable pending queue entries when off-screen cards
///   are disposed.
/// - Automatic LRU disk cache pruning to keep storage footprint tiny (~3MB).
class ReelThumbnailService {
  ReelThumbnailService._();

  static final ReelThumbnailService instance = ReelThumbnailService._();

  static const MethodChannel _channel = MethodChannel(
    'com.goroadik.app/video_thumbnail',
  );

  static const int _maxConcurrent = 3;
  static const int _maxCachedFiles = 180;
  static const int _maxMetaEntries = 240;
  static const int _defaultMaxWidth = 320;
  static const int _discoveryBatchSize = 20;
  static const String _metaIndexFileName = '_meta_index.json';
  static const Duration _extractTimeout = Duration(seconds: 12);
  static const Duration _failureCooldown = Duration(minutes: 2);
  static const Duration _discoverySeedCooldown = Duration(minutes: 3);

  final Map<String, String> _memoryCache = <String, String>{};
  final Map<String, Future<String?>> _inFlight = <String, Future<String?>>{};
  final Map<String, DateTime> _failedUntil = <String, DateTime>{};
  final Queue<_ThumbJob> _pendingQueue = Queue<_ThumbJob>();
  final Map<String, _ThumbJob> _pendingByKey = <String, _ThumbJob>{};
  final Map<String, int> _pendingWaiters = <String, int>{};

  final LinkedHashMap<String, _ResolvedReelMeta> _resolvedMetaBySlug =
      LinkedHashMap<String, _ResolvedReelMeta>();
  final Map<String, Future<ReelCoverResolution?>> _slugInFlight =
      <String, Future<ReelCoverResolution?>>{};
  Future<void> _feedLookupChain = Future<void>.value();
  Future<void>? _discoverySeedInFlight;
  DateTime? _lastDiscoverySeedAt;
  String? _lastDiscoverySeedLocale;

  int _activeCount = 0;
  Directory? _cacheDir;
  Future<void>? _warmUpFuture;
  bool _diskIndexReady = false;
  bool _pruneScheduled = false;
  Future<void>? _metaPersistInFlight;
  bool _metaDirty = false;

  /// True when a [FeedApi] or [DiscoveryApi] is registered and can resolve
  /// missing cover/video URLs by reel slug (e.g. for `/home` rail items).
  bool get canResolveBySlug =>
      sl.isRegistered<FeedApi>() || sl.isRegistered<DiscoveryApi>();

  /// Synchronously returns an already-known cover (disk-cached extracted frame
  /// or remote poster URL) so cards render on frame 1 with zero shimmer flash.
  ReelCoverResolution? getCachedCoverSync(String slug) {
    final trimmed = slug.trim();
    if (trimmed.isEmpty) return null;
    final meta = _resolvedMetaBySlug[trimmed];
    final syncPath = getCachedPathSync(trimmed);
    if (syncPath != null) {
      return ReelCoverResolution(
        localFilePath: syncPath,
        businessLogoUrl: meta?.businessLogoUrl,
      );
    }
    if (meta?.posterUrl != null) {
      return ReelCoverResolution(
        remotePosterUrl: meta!.posterUrl,
        businessLogoUrl: meta.businessLogoUrl,
      );
    }
    return null;
  }

  /// Populates in-memory & disk-backed metadata from any loaded reel list so
  /// Home, Explore, and Business Profile cards immediately reuse `posterUrl`,
  /// `videoUrl`, and `sellerAvatarUrl` without extra network calls.
  void seedFromFeedReels(Iterable<FeedReel> reels) {
    var changed = false;
    for (final reel in reels) {
      final slug = reel.slug.trim();
      if (slug.isEmpty) continue;

      final poster = reel.posterUrl.trim();
      final video = reel.videoUrl?.trim() ?? '';
      final avatar = reel.sellerAvatarUrl?.trim() ?? '';
      final existing = _resolvedMetaBySlug.remove(slug);
      final next = _ResolvedReelMeta(
        posterUrl: poster.startsWith('http') ? poster : existing?.posterUrl,
        videoUrl: video.startsWith('http') ? video : existing?.videoUrl,
        businessLogoUrl: avatar.startsWith('http')
            ? avatar
            : existing?.businessLogoUrl,
      );
      if (next.posterUrl != null ||
          next.videoUrl != null ||
          next.businessLogoUrl != null) {
        _resolvedMetaBySlug[slug] = next;
        while (_resolvedMetaBySlug.length > _maxMetaEntries) {
          _resolvedMetaBySlug.remove(_resolvedMetaBySlug.keys.first);
        }
        changed = true;
      }
    }
    if (changed) {
      _metaDirty = true;
      _schedulePersistMeta();
    }
  }

  /// Seeds metadata from [reels] and starts bounded background frame extraction
  /// for up to [maxCount] video reels that lack a remote poster or cached frame.
  /// Ideal for Business Profile so covers are ready before scrolling down.
  Future<void> prewarmReels(
    Iterable<FeedReel> reels, {
    int maxCount = 9,
  }) async {
    seedFromFeedReels(reels);
    await warmUp();
    var started = 0;
    for (final reel in reels) {
      if (started >= maxCount) break;
      if (reel.posterUrl.trim().isNotEmpty) continue;
      final videoUrl = reel.videoUrl?.trim() ?? '';
      if (!videoUrl.startsWith('http')) continue;
      final slug = reel.slug.trim();
      final cacheKey = slug.isNotEmpty ? slug : videoUrl;
      if (getCachedPathSync(cacheKey) != null ||
          isInFailureCooldown(cacheKey)) {
        continue;
      }
      started++;
      unawaited(getThumbnailPath(cacheKey: cacheKey, videoUrl: videoUrl));
    }
  }

  /// Prefetches cover metadata & frames for Home reel sections (`reels_rail` /
  /// `sale_reels`) as soon as the Home payload is available — using at most ONE
  /// lightweight latest-reels batch call when uncached items omit `thumbnail_url`
  /// and `video_url`, and ZERO calls once covers are cached or returned by API.
  Future<void> prefetchHomeReels(
    Iterable<HomeSection> sections, {
    String locale = 'ar',
    int maxPrewarmPerSection = 6,
    Future<List<FeedReel>> Function(String locale)? discoveryLoader,
  }) async {
    await warmUp();
    final missingSlugs = <String>[];
    final directVideos = <(String, String)>[];
    final seenSlugs = <String>{};

    for (final section in sections) {
      if (section.type != 'reels_rail' && section.type != 'sale_reels') {
        continue;
      }
      var sectionCount = 0;
      for (final item in section.items) {
        if (sectionCount >= maxPrewarmPerSection) break;
        final raw = item.raw;
        if (raw['is_demo'] == true) continue;
        sectionCount++;

        if (_rawItemHasPoster(raw)) continue;
        final slug = _extractItemSlug(item);
        if (slug.isEmpty || !seenSlugs.add(slug)) continue;
        if (getCachedCoverSync(slug) != null || isInFailureCooldown(slug)) {
          continue;
        }

        final videoUrl = raw['video_url']?.toString().trim() ?? '';
        if (videoUrl.startsWith('http')) {
          directVideos.add((slug, videoUrl));
        } else {
          missingSlugs.add(slug);
        }
      }
    }

    for (final (slug, videoUrl) in directVideos) {
      unawaited(getThumbnailPath(cacheKey: slug, videoUrl: videoUrl));
    }

    if (missingSlugs.isEmpty) return;

    final needsSeed = missingSlugs.any(
      (slug) => _resolvedMetaBySlug[slug] == null,
    );
    if (needsSeed) {
      await _ensureDiscoverySeeded(
        locale: locale,
        discoveryLoader: discoveryLoader,
      );
    }

    for (final slug in missingSlugs) {
      if (getCachedPathSync(slug) != null || isInFailureCooldown(slug)) {
        continue;
      }
      final meta = _resolvedMetaBySlug[slug];
      if (meta != null && meta.posterUrl == null && meta.videoUrl != null) {
        unawaited(getThumbnailPath(cacheKey: slug, videoUrl: meta.videoUrl!));
      }
    }
  }

  /// Resolves a cover image (remote poster or extracted video frame) for a reel
  /// that only has a [slug] (such as `/home` latest/popular reel items where
  /// `thumbnail_url` is null and `video_url` is omitted).
  Future<ReelCoverResolution?> resolveCoverBySlug({
    required String slug,
    String locale = 'ar',
    Future<FeedPage> Function(String slug)? feedLoader,
    Future<List<FeedReel>> Function(String locale)? discoveryLoader,
  }) async {
    final trimmedSlug = slug.trim();
    if (trimmedSlug.isEmpty) return null;

    // 1. Instant local disk/memory hit (extracted frame or cached poster URL).
    final syncCover = getCachedCoverSync(trimmedSlug);
    if (syncCover != null) return syncCover;

    // 2. Fast disk check before touching the network (skipped once warmUp
    // has already indexed disk thumbnails into memory).
    if (!_diskIndexReady) {
      final normalized = _normalizeKey(trimmedSlug);
      final diskHit = await _checkDiskCache(normalized);
      if (diskHit != null) {
        return ReelCoverResolution(
          localFilePath: diskHit,
          businessLogoUrl: _resolvedMetaBySlug[trimmedSlug]?.businessLogoUrl,
        );
      }
    }

    if (isInFailureCooldown(trimmedSlug)) return null;

    final existing = _slugInFlight[trimmedSlug];
    if (existing != null) return existing;

    final future = _resolveCoverBySlugInternal(
      slug: trimmedSlug,
      locale: locale,
      feedLoader: feedLoader,
      discoveryLoader: discoveryLoader,
    );
    _slugInFlight[trimmedSlug] = future;
    try {
      return await future;
    } finally {
      _slugInFlight.remove(trimmedSlug);
    }
  }

  Future<void> _ensureDiscoverySeeded({
    required String locale,
    Future<List<FeedReel>> Function(String locale)? discoveryLoader,
  }) async {
    final active = _discoverySeedInFlight;
    if (active != null) {
      await active;
      return;
    }
    final lastAt = _lastDiscoverySeedAt;
    if (lastAt != null &&
        _lastDiscoverySeedLocale == locale &&
        DateTime.now().difference(lastAt) < _discoverySeedCooldown) {
      return;
    }
    final loader = discoveryLoader ??
        (sl.isRegistered<DiscoveryApi>()
            ? (String loc) async {
                final page = await sl<DiscoveryApi>().getReels(
                  FeedQuery(locale: loc),
                  page: 1,
                  perPage: _discoveryBatchSize,
                );
                return page.items;
              }
            : null);
    if (loader == null) return;

    final completer = Completer<void>();
    _discoverySeedInFlight = completer.future;
    try {
      final items = await loader(locale).timeout(const Duration(seconds: 8));
      seedFromFeedReels(items);
      _lastDiscoverySeedAt = DateTime.now();
      _lastDiscoverySeedLocale = locale;
    } catch (_) {
      // Fall back gracefully to per-slug feed lookup when discovery fails.
    } finally {
      _discoverySeedInFlight = null;
      if (!completer.isCompleted) completer.complete();
    }
  }

  Future<ReelCoverResolution?> _resolveCoverBySlugInternal({
    required String slug,
    required String locale,
    Future<FeedPage> Function(String slug)? feedLoader,
    Future<List<FeedReel>> Function(String locale)? discoveryLoader,
  }) async {
    var meta = _resolvedMetaBySlug[slug];

    // Prefer a single batch fetch of the latest reels catalog (GET /reels)
    // before falling back to per-slug /feed requests.
    if (meta == null &&
        (discoveryLoader != null ||
            (feedLoader == null && sl.isRegistered<DiscoveryApi>()))) {
      await _ensureDiscoverySeeded(
        locale: locale,
        discoveryLoader: discoveryLoader,
      );
      meta = _resolvedMetaBySlug[slug];
    }

    if (meta == null) {
      final loader = feedLoader ??
          (sl.isRegistered<FeedApi>()
              ? (String s) => sl<FeedApi>().getFeed(
                  FeedQuery(tab: 'for_you', locale: locale, reel: s),
                )
              : null);
      if (loader == null) return null;

      // Serialize fallback metadata lookups so any response seeds siblings
      // and avoids redundant HTTP requests.
      final completer = Completer<void>();
      final previous = _feedLookupChain;
      _feedLookupChain = completer.future;
      try {
        await previous;
        meta = _resolvedMetaBySlug[slug];
        if (meta == null && !isInFailureCooldown(slug)) {
          try {
            final page = await loader(slug).timeout(
              const Duration(seconds: 8),
            );
            seedFromFeedReels(page.items);
            meta = _resolvedMetaBySlug[slug];
          } catch (_) {
            // Fall through to failure cooldown below.
          }
        }
      } finally {
        if (!completer.isCompleted) completer.complete();
      }
    }

    if (meta == null) {
      _failedUntil[_normalizeKey(slug)] = DateTime.now().add(_failureCooldown);
      return null;
    }

    if (meta.posterUrl != null) {
      return ReelCoverResolution(
        remotePosterUrl: meta.posterUrl,
        businessLogoUrl: meta.businessLogoUrl,
      );
    }

    if (meta.videoUrl != null) {
      final extracted = await getThumbnailPath(
        cacheKey: slug,
        videoUrl: meta.videoUrl!,
      );
      return ReelCoverResolution(
        localFilePath: extracted,
        businessLogoUrl: meta.businessLogoUrl,
      );
    }

    return ReelCoverResolution(businessLogoUrl: meta.businessLogoUrl);
  }

  /// Pre-indexes already-cached thumbnails from disk into memory so
  /// [getCachedPathSync] can hit synchronously across app restarts.
  Future<void> warmUp() {
    return _warmUpFuture ??= _indexDiskCache();
  }

  String? getCachedPathSync(String cacheKey) {
    final normalized = _normalizeKey(cacheKey);
    final cached = _memoryCache[normalized];
    if (cached != null) {
      if (File(cached).existsSync()) {
        return cached;
      }
      _memoryCache.remove(normalized);
    }
    return null;
  }

  bool isInFailureCooldown(String cacheKey) {
    final normalized = _normalizeKey(cacheKey);
    final until = _failedUntil[normalized];
    if (until == null) return false;
    if (DateTime.now().isAfter(until)) {
      _failedUntil.remove(normalized);
      return false;
    }
    return true;
  }

  /// Cancels a queued (not yet started) extraction if the last waiting card
  /// left the viewport. Shared jobs stay alive while any sibling card waits.
  void cancelPending(String cacheKey) {
    final normalized = _normalizeKey(cacheKey);
    final job = _pendingByKey[normalized];
    if (job == null) return;
    final remaining = (_pendingWaiters[normalized] ?? 1) - 1;
    if (remaining > 0) {
      _pendingWaiters[normalized] = remaining;
      return;
    }
    _pendingWaiters.remove(normalized);
    _pendingByKey.remove(normalized);
    job.cancelled = true;
    _pendingQueue.remove(job);
    _inFlight.remove(normalized);
    if (!job.completer.isCompleted) {
      job.completer.complete(null);
    }
  }

  Future<String?> getThumbnailPath({
    required String cacheKey,
    required String videoUrl,
    int maxWidth = _defaultMaxWidth,
  }) async {
    final trimmedUrl = videoUrl.trim();
    if (!trimmedUrl.startsWith('http')) return null;

    final normalized = _normalizeKey(cacheKey.isNotEmpty ? cacheKey : trimmedUrl);

    // 1. Fast in-memory hit.
    final syncHit = getCachedPathSync(normalized);
    if (syncHit != null) return syncHit;

    // 2. Avoid hammering broken/unreachable video URLs repeatedly while scrolling.
    if (isInFailureCooldown(normalized)) return null;

    // 3. Coalesce duplicate requests for the same reel.
    final pending = _inFlight[normalized];
    if (pending != null) {
      if (_pendingByKey.containsKey(normalized)) {
        _pendingWaiters[normalized] = (_pendingWaiters[normalized] ?? 1) + 1;
      }
      return pending;
    }

    // 4. Fast disk check before consuming a native worker slot (skip once
    // warmUp has already indexed all disk thumbnails into memory, avoiding
    // redundant disk I/O and preserving strict visual FIFO order).
    if (!_diskIndexReady) {
      final diskHit = await _checkDiskCache(normalized);
      if (diskHit != null) return diskHit;

      // Re-check inFlight after async disk check.
      final racing = _inFlight[normalized];
      if (racing != null) {
        if (_pendingByKey.containsKey(normalized)) {
          _pendingWaiters[normalized] = (_pendingWaiters[normalized] ?? 1) + 1;
        }
        return racing;
      }
    }

    final job = _ThumbJob(
      key: normalized,
      videoUrl: trimmedUrl,
      maxWidth: maxWidth,
    );
    _inFlight[normalized] = job.completer.future;

    if (_activeCount < _maxConcurrent) {
      _runJob(job);
    } else {
      _pendingByKey[normalized] = job;
      _pendingWaiters[normalized] = 1;
      _pendingQueue.addLast(job);
    }

    return job.completer.future;
  }

  Future<void> _runJob(_ThumbJob job) async {
    if (job.cancelled) {
      _inFlight.remove(job.key);
      if (!job.completer.isCompleted) job.completer.complete(null);
      return;
    }

    _activeCount++;
    String? result;
    try {
      result = await _extractNative(
        key: job.key,
        videoUrl: job.videoUrl,
        maxWidth: job.maxWidth,
      );
      if (result != null) {
        _memoryCache[job.key] = result;
        _failedUntil.remove(job.key);
        _schedulePruneIfNeeded();
      } else {
        _failedUntil[job.key] = DateTime.now().add(_failureCooldown);
      }
    } catch (_) {
      _failedUntil[job.key] = DateTime.now().add(_failureCooldown);
      result = null;
    } finally {
      _activeCount--;
      _inFlight.remove(job.key);
      if (!job.completer.isCompleted) {
        job.completer.complete(result);
      }
      _pumpQueue();
    }
  }

  void _pumpQueue() {
    while (_activeCount < _maxConcurrent && _pendingQueue.isNotEmpty) {
      final next = _pendingQueue.removeFirst();
      _pendingByKey.remove(next.key);
      _pendingWaiters.remove(next.key);
      if (next.cancelled) continue;
      unawaited(_runJob(next));
    }
  }

  Future<String?> _checkDiskCache(String key) async {
    try {
      final dir = await _ensureCacheDir();
      final outPath = '${dir.path}/$key.jpg';
      final file = File(outPath);
      if (await file.exists() && await file.length() > 0) {
        _memoryCache[key] = outPath;
        return outPath;
      }
    } catch (_) {
      // Ignore transient filesystem errors.
    }
    return null;
  }

  Future<String?> _extractNative({
    required String key,
    required String videoUrl,
    required int maxWidth,
  }) async {
    try {
      final dir = await _ensureCacheDir();
      final outPath = '${dir.path}/$key.jpg';
      final file = File(outPath);
      if (await file.exists() && await file.length() > 0) {
        return outPath;
      }

      final extracted = await _channel
          .invokeMethod<String>('extractFrame', {
            'videoUrl': videoUrl,
            'outputPath': outPath,
            'maxWidth': maxWidth,
          })
          .timeout(_extractTimeout, onTimeout: () => null);

      if (extracted != null &&
          extracted.isNotEmpty &&
          await File(extracted).exists() &&
          await File(extracted).length() > 0) {
        return extracted;
      }
    } on MissingPluginException {
      return null;
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<void> _indexDiskCache() async {
    try {
      final dir = await _ensureCacheDir();
      if (!await dir.exists()) return;
      await _loadMetaIndex(dir);
      await for (final entity in dir.list(followLinks: false)) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.isNotEmpty
            ? entity.uri.pathSegments.last
            : '';
        if (!name.endsWith('.jpg')) continue;
        final key = name.substring(0, name.length - 4);
        if (key.isEmpty) continue;
        try {
          if (await entity.length() > 0) {
            _memoryCache[key] = entity.path;
          }
        } catch (_) {}
      }
      _diskIndexReady = true;
    } catch (_) {
      // Non-fatal; individual requests still check disk on demand.
    }
  }

  Future<void> _loadMetaIndex(Directory dir) async {
    try {
      final file = File('${dir.path}/$_metaIndexFileName');
      if (!await file.exists()) return;
      final raw = await file.readAsString();
      if (raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      for (final entry in decoded.entries) {
        final slug = entry.key.toString().trim();
        if (slug.isEmpty || _resolvedMetaBySlug.containsKey(slug)) continue;
        final meta = _ResolvedReelMeta.fromJson(entry.value);
        if (meta != null) {
          _resolvedMetaBySlug[slug] = meta;
        }
      }
    } catch (_) {
      // Ignore corrupt/partial cache files.
    }
  }

  void _schedulePersistMeta() {
    if (_metaPersistInFlight != null) return;
    _metaPersistInFlight = Future<void>.microtask(_persistMetaIndex);
    unawaited(_metaPersistInFlight);
  }

  Future<void> _persistMetaIndex() async {
    try {
      while (_metaDirty) {
        _metaDirty = false;
        final dir = await _ensureCacheDir();
        final payload = <String, dynamic>{};
        for (final entry in _resolvedMetaBySlug.entries) {
          final videoUrl = entry.value.videoUrl;
          final includeVideo = videoUrl != null && !_isExpiringUrl(videoUrl);
          final serialized = entry.value.toJson(includeVideoUrl: includeVideo);
          if (serialized.isNotEmpty) {
            payload[entry.key] = serialized;
          }
        }
        final target = File('${dir.path}/$_metaIndexFileName');
        final tmp = File('${dir.path}/$_metaIndexFileName.tmp');
        await tmp.writeAsString(jsonEncode(payload), flush: true);
        if (await tmp.exists()) {
          await tmp.rename(target.path);
        }
      }
    } catch (_) {
      // Best-effort persistence.
    } finally {
      _metaPersistInFlight = null;
    }
  }

  static bool _isExpiringUrl(String url) {
    final lower = url.toLowerCase();
    return lower.contains('signature=') ||
        lower.contains('x-amz-signature=') ||
        lower.contains('expires=') ||
        lower.contains('token=');
  }

  static bool _rawItemHasPoster(Map<String, dynamic> raw) {
    final photos = raw['photos'];
    if (photos is List && photos.isNotEmpty) {
      final first = photos.first;
      if (first is String && first.trim().isNotEmpty) return true;
      if (first is Map) {
        final url = (first['url'] ?? first['path'])?.toString().trim() ?? '';
        if (url.isNotEmpty) return true;
      }
    }
    for (final key in const ['thumbnail_url', 'poster_url', 'cover_url']) {
      final val = raw[key]?.toString().trim() ?? '';
      if (val.isNotEmpty) return true;
    }
    return false;
  }

  static String _extractItemSlug(HomeSectionItem item) {
    final link = item.deepLink;
    final fromParams = link?['params'] is Map
        ? (link!['params'] as Map)['reel']?.toString().trim()
        : null;
    if (fromParams != null && fromParams.isNotEmpty) return fromParams;
    for (final key in const ['slug', 'reference', 'id']) {
      final val = item.raw[key]?.toString().trim() ?? '';
      if (val.isNotEmpty) return val;
    }
    return '';
  }

  void _schedulePruneIfNeeded() {
    if (_pruneScheduled || _memoryCache.length <= _maxCachedFiles) return;
    _pruneScheduled = true;
    unawaited(_pruneOldestFiles());
  }

  Future<void> _pruneOldestFiles() async {
    try {
      final dir = await _ensureCacheDir();
      if (!await dir.exists()) return;
      final entries = <(File, DateTime)>[];
      await for (final entity in dir.list(followLinks: false)) {
        if (entity is! File || !entity.path.endsWith('.jpg')) continue;
        try {
          final stat = await entity.stat();
          entries.add((entity, stat.modified));
        } catch (_) {}
      }
      if (entries.length <= _maxCachedFiles) return;

      entries.sort((a, b) => a.$2.compareTo(b.$2));
      final toRemove = entries.length - _maxCachedFiles;
      for (var i = 0; i < toRemove; i++) {
        final file = entries[i].$1;
        final name = file.uri.pathSegments.isNotEmpty
            ? file.uri.pathSegments.last
            : '';
        if (name.endsWith('.jpg')) {
          _memoryCache.remove(name.substring(0, name.length - 4));
        }
        try {
          await file.delete();
        } catch (_) {}
      }
    } catch (_) {
      // Best-effort cleanup.
    } finally {
      _pruneScheduled = false;
    }
  }

  Future<Directory> _ensureCacheDir() async {
    if (_cacheDir != null) return _cacheDir!;
    Directory base;
    try {
      base = await getApplicationCacheDirectory();
    } catch (_) {
      base = await getTemporaryDirectory();
    }
    final dir = Directory('${base.path}/reel_thumbs');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _cacheDir = dir;
    return dir;
  }

  String _normalizeKey(String raw) {
    final sanitized = raw.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    if (sanitized.length <= 64) return sanitized;
    return '${sanitized.substring(0, 48)}_${raw.hashCode.abs()}';
  }

  @visibleForTesting
  Future<void> flushMetaForTesting() async {
    final inFlight = _metaPersistInFlight;
    if (inFlight != null) {
      await inFlight;
    }
    if (_metaDirty) {
      await _persistMetaIndex();
    }
  }

  @visibleForTesting
  void resetForTesting() {
    _metaPersistInFlight = null;
    _metaDirty = false;
    _memoryCache.clear();
    _inFlight.clear();
    _failedUntil.clear();
    _pendingQueue.clear();
    _pendingByKey.clear();
    _pendingWaiters.clear();
    _resolvedMetaBySlug.clear();
    _slugInFlight.clear();
    _feedLookupChain = Future<void>.value();
    _discoverySeedInFlight = null;
    _lastDiscoverySeedAt = null;
    _lastDiscoverySeedLocale = null;
    _activeCount = 0;
    _cacheDir = null;
    _warmUpFuture = null;
    _diskIndexReady = false;
    _pruneScheduled = false;
  }
}

class _ThumbJob {
  _ThumbJob({
    required this.key,
    required this.videoUrl,
    required this.maxWidth,
  });

  final String key;
  final String videoUrl;
  final int maxWidth;
  final Completer<String?> completer = Completer<String?>();
  bool cancelled = false;
}
