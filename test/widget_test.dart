import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/features/home/presentation/widgets/roadik_reels_horizontal_feed.dart';
import 'package:roadik/features/home/presentation/widgets/explore_car_brands_section.dart';
import 'package:roadik/features/home/presentation/widgets/roadik_categories_grid.dart';
import 'package:roadik/features/explore/presentation/pages/explore_screen.dart';
import 'package:roadik/features/main_screen/widgets/custom_bottom_nav_bar.dart';
import 'package:roadik/features/reels/data/reel_demo_media.dart';
import 'package:roadik/features/reels/presentation/widgets/tiktok_style_reel_player.dart';

void main() {
  test('each demo reel has a bundled MP4', () {
    expect(ReelDemoMedia.videoByPoster.length, 7);
    for (final entry in ReelDemoMedia.videoByPoster.entries) {
      expect(File(entry.key).existsSync(), isTrue, reason: entry.key);
      expect(File(entry.value).existsSync(), isTrue, reason: entry.value);
      expect(File(entry.value).lengthSync(), greaterThan(1000));
      expect(ReelDemoMedia.videoForPoster(entry.key), entry.value);
    }
  });

  for (final size in [const Size(320, 640), const Size(375, 812)]) {
    testWidgets('bottom navigation fits ${size.width.toInt()}px phone', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, _) => MaterialApp(
            home: Scaffold(
              bottomNavigationBar: CustomBottomNavBar(
                selectedIndex: 0,
                onItemTapped: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('الرئيسية'), findsOneWidget);
      expect(find.text('الشات'), findsOneWidget);
    });
  }

  testWidgets('businesses entry opens the businesses tab on a small phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) =>
            const MaterialApp(home: ExploreScreen(initialFocus: 'businesses')),
      ),
    );
    await tester.pump();

    expect(find.text('الأنشطة والتجار الموثوقون'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home discovery sections fit a 320px light phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  RoadikCategoriesGrid(),
                  ExploreCarBrandsSection(),
                  RoadikReelsHorizontalFeed(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('home reel opens a player backed by MP4 clips', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: RoadikReelsHorizontalFeed()),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('عرض الكل'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final player = tester.widget<TikTokStyleReelPlayer>(
      find.byType(TikTokStyleReelPlayer, skipOffstage: false),
    );
    expect(player.reels, isNotEmpty);
    expect(
      player.reels.every((reel) => reel.videoUrl.endsWith('.mp4')),
      isTrue,
    );
  });
}
