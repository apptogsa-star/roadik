import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';
import 'package:roadik/features/reels/services/reel_thumbnail_service.dart';

Future<void> _waitUntil(
  bool Function() predicate, {
  Duration timeout = const Duration(seconds: 2),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!predicate()) {
    if (DateTime.now().isAfter(deadline)) break;
    await Future<void>.delayed(const Duration(milliseconds: 15));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const thumbChannel = MethodChannel('com.goroadik.app/video_thumbnail');
  const pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');

  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('roadik_thumb_test_');
    ReelThumbnailService.instance.resetForTesting();

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, (call) async {
          if (call.method == 'getApplicationCacheDirectory' ||
              call.method == 'getTemporaryDirectory') {
            return tempDir.path;
          }
          return null;
        });
  });

  tearDown(() async {
    await ReelThumbnailService.instance.flushMetaForTesting();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(thumbChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, null);
    ReelThumbnailService.instance.resetForTesting();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('runs up to 3 extractions in parallel and queues the rest', () async {
    var active = 0;
    var maxObservedActive = 0;
    final completers = <String, Completer<String?>>{};

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(thumbChannel, (call) async {
          final args = Map<String, dynamic>.from(call.arguments as Map);
          final outPath = args['outputPath'] as String;
          active++;
          if (active > maxObservedActive) maxObservedActive = active;
          final c = Completer<String?>();
          completers[outPath] = c;
          final res = await c.future;
          active--;
          return res;
        });

    final service = ReelThumbnailService.instance;
    final futures = List.generate(
      6,
      (i) => service.getThumbnailPath(
        cacheKey: 'reel_$i',
        videoUrl: 'https://example.com/v$i.mp4',
      ),
    );

    // Let initial disk checks settle and fill the 3 concurrent slots.
    await _waitUntil(() => completers.length == 3);
    expect(maxObservedActive, 3);
    expect(completers.length, 3);

    // Complete first batch; remaining 3 should start automatically.
    for (final entry in List.of(completers.entries)) {
      final f = File(entry.key);
      await f.parent.create(recursive: true);
      await f.writeAsBytes([1, 2, 3, 4]);
      entry.value.complete(entry.key);
    }

    await _waitUntil(() => completers.length == 6);
    expect(completers.length, 6);
    expect(maxObservedActive, 3);

    for (final entry in List.of(completers.entries)) {
      if (!entry.value.isCompleted) {
        final f = File(entry.key);
        await f.parent.create(recursive: true);
        await f.writeAsBytes([1, 2, 3, 4]);
        entry.value.complete(entry.key);
      }
    }

    final results = await Future.wait(futures);
    expect(results.every((p) => p != null && File(p).existsSync()), isTrue);
    expect(service.getCachedPathSync('reel_0'), isNotNull);
  });

  test('cancelPending removes queued items before native invocation', () async {
    final completers = <String, Completer<String?>>{};
    final startedUrls = <String>[];

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(thumbChannel, (call) async {
          final args = Map<String, dynamic>.from(call.arguments as Map);
          final videoUrl = args['videoUrl'] as String;
          final outPath = args['outputPath'] as String;
          startedUrls.add(videoUrl);
          final c = Completer<String?>();
          completers[outPath] = c;
          return c.future;
        });

    final service = ReelThumbnailService.instance;
    await service.warmUp();
    final f0 = service.getThumbnailPath(
      cacheKey: 'k0',
      videoUrl: 'https://example.com/0.mp4',
    );
    final f1 = service.getThumbnailPath(
      cacheKey: 'k1',
      videoUrl: 'https://example.com/1.mp4',
    );
    final f2 = service.getThumbnailPath(
      cacheKey: 'k2',
      videoUrl: 'https://example.com/2.mp4',
    );
    final f3 = service.getThumbnailPath(
      cacheKey: 'k3',
      videoUrl: 'https://example.com/3.mp4',
    );

    await _waitUntil(() => startedUrls.length == 3);
    expect(startedUrls.length, 3);

    // Cancel k3 while it is still waiting in queue.
    service.cancelPending('k3');
    expect(await f3, isNull);

    // Finish active 3; k3 must never reach the native channel.
    for (final c in completers.values) {
      c.complete(null);
    }
    await Future.wait([f0, f1, f2]);
    expect(startedUrls.contains('https://example.com/3.mp4'), isFalse);
  });

  test('sets failure cooldown and warmUp indexes existing disk cache', () async {
    var calls = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(thumbChannel, (call) async {
          calls++;
          return null;
        });

    final service = ReelThumbnailService.instance;
    final first = await service.getThumbnailPath(
      cacheKey: 'broken_reel',
      videoUrl: 'https://example.com/broken.mp4',
    );
    expect(first, isNull);
    expect(calls, 1);
    expect(service.isInFailureCooldown('broken_reel'), isTrue);

    // Second call during cooldown skips native extraction completely.
    final second = await service.getThumbnailPath(
      cacheKey: 'broken_reel',
      videoUrl: 'https://example.com/broken.mp4',
    );
    expect(second, isNull);
    expect(calls, 1);

    // Pre-populate a file on disk, reset in-memory state, and verify warmUp.
    final sep = Platform.pathSeparator;
    final thumbDir = Directory('${tempDir.path}${sep}reel_thumbs');
    await thumbDir.create(recursive: true);
    final preCached = File('${thumbDir.path}${sep}saved_slug.jpg');
    await preCached.writeAsBytes([9, 8, 7, 6]);

    service.resetForTesting();
    expect(service.getCachedPathSync('saved_slug'), isNull);
    await service.warmUp();
    final indexed = service.getCachedPathSync('saved_slug');
    expect(indexed, isNotNull);
    expect(File(indexed!).existsSync(), isTrue);
  });

  test(
    'resolveCoverBySlug seeds sibling reels and extracts video frame once',
    () async {
      var feedCalls = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(thumbChannel, (call) async {
            final args = Map<String, dynamic>.from(call.arguments as Map);
            final outPath = args['outputPath'] as String;
            final f = File(outPath);
            await f.parent.create(recursive: true);
            await f.writeAsBytes([1, 2, 3, 4]);
            return outPath;
          });

      Future<FeedPage> fakeFeed(String slug) async {
        feedCalls++;
        return FeedPage.fromData({
          'tab': 'for_you',
          'has_more': false,
          'items': [
            {
              'slug': 'home-video-1',
              'caption': 'Video 1',
              'seller_name': 'Roadik',
              'video_url': 'https://example.com/v1.mp4',
              'photos': <String>[],
              'seller_avatar': 'https://example.com/logo1.webp',
            },
            {
              'slug': 'home-photo-2',
              'caption': 'Photo 2',
              'seller_name': 'Roadik',
              'video_url': null,
              'photos': ['https://example.com/photo2.jpg'],
              'seller_avatar': 'https://example.com/logo2.webp',
            },
          ],
        });
      }

      final service = ReelThumbnailService.instance;
      final res1 = await service.resolveCoverBySlug(
        slug: 'home-video-1',
        feedLoader: fakeFeed,
      );
      expect(res1?.localFilePath, isNotNull);
      expect(res1?.businessLogoUrl, 'https://example.com/logo1.webp');
      expect(feedCalls, 1);

      // Sibling reel was seeded by the first response: zero extra feed calls!
      final res2 = await service.resolveCoverBySlug(
        slug: 'home-photo-2',
        feedLoader: fakeFeed,
      );
      expect(res2?.remotePosterUrl, 'https://example.com/photo2.jpg');
      expect(feedCalls, 1);
    },
  );

  test(
    'persists cover metadata across restarts and hits synchronously on warmUp',
    () async {
      final service = ReelThumbnailService.instance;
      service.seedFromFeedReels([
        FeedReel.fromJson({
          'slug': 'photo-persisted',
          'caption': 'Photo',
          'seller_name': 'Dealer',
          'photos': ['https://example.com/persisted.webp'],
          'seller_avatar': 'https://example.com/avatar.webp',
        }),
      ]);
      await service.flushMetaForTesting();

      service.resetForTesting();
      expect(service.getCachedCoverSync('photo-persisted'), isNull);

      await service.warmUp();
      final hit = service.getCachedCoverSync('photo-persisted');
      expect(hit?.remotePosterUrl, 'https://example.com/persisted.webp');
      expect(hit?.businessLogoUrl, 'https://example.com/avatar.webp');
    },
  );

  test(
    'prefetchHomeReels uses one batch call and skips already-covered items',
    () async {
      var discoveryCalls = 0;
      final extractedUrls = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(thumbChannel, (call) async {
            final args = Map<String, dynamic>.from(call.arguments as Map);
            final outPath = args['outputPath'] as String;
            extractedUrls.add(args['videoUrl'] as String);
            final f = File(outPath);
            await f.parent.create(recursive: true);
            await f.writeAsBytes([1, 2, 3, 4]);
            return outPath;
          });

      final section = HomeSection.fromJson({
        'id': 'latest-reels',
        'type': 'reels_rail',
        'title': 'أحدث الريلز',
        'data': {
          'items': [
            {'slug': 'r1', 'thumbnail_url': ''},
            {'slug': 'r2', 'thumbnail_url': ''},
            {'slug': 'r3-has-poster', 'thumbnail_url': 'https://example.com/ok.webp'},
          ],
        },
      });

      Future<List<FeedReel>> fakeDiscovery(String locale) async {
        discoveryCalls++;
        return [
          FeedReel.fromJson({
            'slug': 'r1',
            'caption': 'One',
            'seller_name': 'A',
            'video_url': 'https://example.com/r1.mp4',
          }),
          FeedReel.fromJson({
            'slug': 'r2',
            'caption': 'Two',
            'seller_name': 'B',
            'photos': ['https://example.com/r2.webp'],
          }),
        ];
      }

      final service = ReelThumbnailService.instance;
      await service.prefetchHomeReels([section], discoveryLoader: fakeDiscovery);
      await _waitUntil(() => service.getCachedPathSync('r1') != null);

      expect(discoveryCalls, 1);
      expect(extractedUrls, ['https://example.com/r1.mp4']);
      expect(service.getCachedCoverSync('r2')?.remotePosterUrl, 'https://example.com/r2.webp');

      // Second run finds everything already cached and makes ZERO network calls.
      await service.prefetchHomeReels([section], discoveryLoader: fakeDiscovery);
      expect(discoveryCalls, 1);
    },
  );

  test(
    'cancelPending keeps a shared queued job alive while another waiter remains',
    () async {
      final completers = <String, Completer<String?>>{};
      final startedUrls = <String>[];

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(thumbChannel, (call) async {
            final args = Map<String, dynamic>.from(call.arguments as Map);
            final videoUrl = args['videoUrl'] as String;
            final outPath = args['outputPath'] as String;
            startedUrls.add(videoUrl);
            final c = Completer<String?>();
            completers[outPath] = c;
            return c.future;
          });

      final service = ReelThumbnailService.instance;
      final activeFutures = [
        service.getThumbnailPath(cacheKey: 'a0', videoUrl: 'https://example.com/a0.mp4'),
        service.getThumbnailPath(cacheKey: 'a1', videoUrl: 'https://example.com/a1.mp4'),
        service.getThumbnailPath(cacheKey: 'a2', videoUrl: 'https://example.com/a2.mp4'),
      ];
      await _waitUntil(() => startedUrls.length == 3);

      // Two sibling cards queue the same reel while all 3 active slots are busy.
      final waiter1 = service.getThumbnailPath(
        cacheKey: 'shared',
        videoUrl: 'https://example.com/shared.mp4',
      );
      final waiter2 = service.getThumbnailPath(
        cacheKey: 'shared',
        videoUrl: 'https://example.com/shared.mp4',
      );
      await _waitUntil(() => service.isInFailureCooldown('shared') == false);

      // First card scrolls off-screen and cancels; second card must still succeed!
      service.cancelPending('shared');

      for (final entry in List.of(completers.entries)) {
        entry.value.complete(null);
      }
      await Future.wait(activeFutures);
      await _waitUntil(() => startedUrls.contains('https://example.com/shared.mp4'));

      final sharedEntry = completers.entries.last;
      final f = File(sharedEntry.key);
      await f.parent.create(recursive: true);
      await f.writeAsBytes([7, 8, 9]);
      sharedEntry.value.complete(sharedEntry.key);

      expect(await waiter1, sharedEntry.key);
      expect(await waiter2, sharedEntry.key);
    },
  );
}
