import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Lightweight, device-safe on-device video first-frame extractor & disk cache.
///
/// Key optimizations:
/// - Parallel native decoding bounded to safe hardware codec limits.
/// - Instant in-memory + persistent disk cache index so revisited screens
///   render covers synchronously with zero shimmer flash.
/// - Per-item timeout & failure cooldown so a slow/broken video never blocks
///   the rest of the grid.
/// - Cancellable pending queue entries when off-screen cards are disposed.
/// - Automatic LRU disk cache pruning to keep storage footprint tiny (~3MB).
class ReelThumbnailService {
  ReelThumbnailService._();

  static final ReelThumbnailService instance = ReelThumbnailService._();

  static const MethodChannel _channel = MethodChannel(
    'com.goroadik.app/video_thumbnail',
  );

  static const int _maxConcurrent = 3;
  static const int _maxCachedFiles = 180;
  static const int _defaultMaxWidth = 320;
  static const Duration _extractTimeout = Duration(seconds: 12);
  static const Duration _failureCooldown = Duration(minutes: 2);

  final Map<String, String> _memoryCache = <String, String>{};
  final Map<String, Future<String?>> _inFlight = <String, Future<String?>>{};
  final Map<String, DateTime> _failedUntil = <String, DateTime>{};
  final Queue<_ThumbJob> _pendingQueue = Queue<_ThumbJob>();
  final Map<String, _ThumbJob> _pendingByKey = <String, _ThumbJob>{};

  int _activeCount = 0;
  Directory? _cacheDir;
  Future<void>? _warmUpFuture;
  bool _pruneScheduled = false;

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

  /// Cancels a queued (not yet started) extraction if the card left the viewport.
  void cancelPending(String cacheKey) {
    final normalized = _normalizeKey(cacheKey);
    final job = _pendingByKey.remove(normalized);
    if (job != null) {
      job.cancelled = true;
      _pendingQueue.remove(job);
      _inFlight.remove(normalized);
      if (!job.completer.isCompleted) {
        job.completer.complete(null);
      }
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
    if (pending != null) return pending;

    // 4. Fast disk check before consuming a native worker slot.
    final diskHit = await _checkDiskCache(normalized);
    if (diskHit != null) return diskHit;

    // Re-check inFlight after async disk check.
    final racing = _inFlight[normalized];
    if (racing != null) return racing;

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
    } catch (_) {
      // Non-fatal; individual requests still check disk on demand.
    }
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
  void resetForTesting() {
    _memoryCache.clear();
    _inFlight.clear();
    _failedUntil.clear();
    _pendingQueue.clear();
    _pendingByKey.clear();
    _activeCount = 0;
    _cacheDir = null;
    _warmUpFuture = null;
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
