import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/navigation/app_navigator.dart';
import 'package:roadik/features/reels/presentation/widgets/tiktok_style_reel_player.dart';
import 'package:roadik/features/reels/services/reel_cache_service.dart';

ReelVideoItem _reel(String id, {String videoUrl = '', String? businessSlug}) {
  return ReelVideoItem(
    id: id,
    videoUrl: videoUrl,
    thumbnailUrl: '',
    authorName: 'Giza Motors',
    authorCategory: 'Dealership',
    title: 'Sample reel $id',
    businessSlug: businessSlug,
    canContact: false,
    showFollow: false,
    showVerified: false,
  );
}

void main() {
  test(
    'ReelCacheService.computeWindowIndices preloads 2 upcoming videos while skipping photo-only reels',
    () {
      final reels = [
        _reel('0', videoUrl: 'https://cdn.example/v0.mp4'),
        _reel('1', videoUrl: ''), // photo-only
        _reel('2', videoUrl: 'https://cdn.example/v2.mp4'),
        _reel('3', videoUrl: ''), // photo-only
        _reel('4', videoUrl: 'https://cdn.example/v4.mp4'),
        _reel('5', videoUrl: 'https://cdn.example/v5.mp4'),
        _reel('6', videoUrl: 'https://cdn.example/v6.mp4'),
      ];

      // At index 2 (video): keep 0 (1 behind), 2 (current), 4 & 5 (2 ahead, skipping photo at 3)
      expect(
        ReelCacheService.computeWindowIndices(currentIndex: 2, reels: reels),
        equals({0, 2, 4, 5}),
      );

      // At index 1 (photo-only): keep 0 (1 behind) and 2, 4 (2 upcoming videos)
      expect(
        ReelCacheService.computeWindowIndices(currentIndex: 1, reels: reels),
        equals({0, 2, 4}),
      );
    },
  );

  testWidgets(
    'TikTokStyleReelPlayer pauses when opening business profile and resumes on return',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final cache = ReelCacheService();
      final reels = [
        _reel('r1', businessSlug: 'giza-motors'),
      ];

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, _) => MaterialApp(
            navigatorObservers: [AppNavigator.routeObserver],
            locale: const Locale('en'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            onGenerateRoute: (settings) {
              if (settings.name == AppRoutes.sellerProfile) {
                return MaterialPageRoute(
                  builder: (ctx) => Scaffold(
                    body: TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('BackFromProfile'),
                    ),
                  ),
                );
              }
              return null;
            },
            home: TikTokStyleReelPlayer(
              reels: reels,
              cacheService: cache,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(cache.isPlaybackEnabled, isTrue);

      // Tap author name to open business profile
      await tester.tap(find.text('Giza Motors'));
      await tester.pumpAndSettle();

      // Playback must pause while profile screen is visible
      expect(find.text('BackFromProfile'), findsOneWidget);
      expect(cache.isPlaybackEnabled, isFalse);

      // Return from profile -> playback resumes
      await tester.tap(find.text('BackFromProfile'));
      await tester.pumpAndSettle();

      expect(cache.isPlaybackEnabled, isTrue);
    },
  );

  testWidgets(
    'TikTokStyleReelPlayer pauses when isActive becomes false (tab switched away)',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final cache = ReelCacheService();
      final reels = [_reel('r1')];
      var active = true;
      late StateSetter rebuild;

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, _) => MaterialApp(
            locale: const Locale('en'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: StatefulBuilder(
              builder: (context, setState) {
                rebuild = setState;
                return TikTokStyleReelPlayer(
                  reels: reels,
                  isActive: active,
                  cacheService: cache,
                );
              },
            ),
          ),
        ),
      );
      await tester.pump();

      expect(cache.isPlaybackEnabled, isTrue);

      rebuild(() => active = false);
      await tester.pump();
      expect(cache.isPlaybackEnabled, isFalse);

      rebuild(() => active = true);
      await tester.pump();
      expect(cache.isPlaybackEnabled, isTrue);
    },
  );
}
