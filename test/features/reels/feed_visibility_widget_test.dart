import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/widgets/verified_badge.dart';
import 'package:roadik/features/reels/presentation/widgets/tiktok_style_reel_player.dart';
import 'package:roadik/features/reels/services/reel_cache_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpPlayer(WidgetTester tester, ReelVideoItem item) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) =>
            MaterialApp(home: TikTokStyleReelPlayer(reels: [item])),
      ),
    );
    await tester.pump();
  }

  testWidgets('live general reel hides contact, follow and unverified badge', (
    tester,
  ) async {
    await pumpPlayer(
      tester,
      const ReelVideoItem(
        id: 'live-general',
        backendReference: 'live-general',
        videoUrl: '',
        thumbnailUrl: '',
        authorName: 'Roadik',
        authorCategory: '',
        title: 'General update',
        canContact: false,
        showFollow: false,
        showVerified: false,
      ),
    );

    expect(
      find.byKey(const ValueKey('reel-primary-cta-live-general')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('follow-author-Roadik')), findsNothing);
    expect(find.byType(RoadikVerifiedBadge), findsNothing);
  });

  testWidgets('demo reel keeps its preview actions', (tester) async {
    await pumpPlayer(
      tester,
      const ReelVideoItem(
        id: 'demo',
        videoUrl: '',
        thumbnailUrl: '',
        authorName: 'Demo',
        authorCategory: '',
        title: 'Demo reel',
        isDemoData: true,
      ),
    );

    expect(find.byKey(const ValueKey('reel-primary-cta-demo')), findsOneWidget);
    expect(find.byKey(const ValueKey('follow-author-Demo')), findsOneWidget);
    expect(find.byType(RoadikVerifiedBadge), findsOneWidget);
  });

  testWidgets('own live reel hides buyer like, save and contact actions', (
    tester,
  ) async {
    await pumpPlayer(
      tester,
      const ReelVideoItem(
        id: 'own-live',
        videoUrl: '',
        thumbnailUrl: '',
        authorName: 'Owner',
        authorCategory: '',
        title: 'Own reel',
        canContact: false,
        isOwnReel: true,
        showFollow: false,
      ),
    );
    expect(
      find.byKey(const ValueKey('reel-like-button-own-live')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('reel-bookmark-button-own-live')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('reel-primary-cta-own-live')),
      findsNothing,
    );
  });

  testWidgets('link CTA leads to the live business profile', (tester) async {
    await pumpPlayer(
      tester,
      const ReelVideoItem(
        id: 'link-live',
        videoUrl: '',
        thumbnailUrl: '',
        authorName: 'Business',
        authorCategory: '',
        title: 'Listing',
        canContact: false,
        overlayCtaMode: 'link',
        businessSlug: 'auto-care',
        showFollow: false,
      ),
    );
    expect(
      find.byKey(const ValueKey('reel-business-cta-link-live')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('reel-primary-cta-link-live')),
      findsNothing,
    );
  });

  testWidgets('live Like uses the server result rather than a local toggle', (
    tester,
  ) async {
    var requests = 0;
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          home: TikTokStyleReelPlayer(
            reels: const [
              ReelVideoItem(
                id: 'live-like',
                videoUrl: '',
                thumbnailUrl: '',
                authorName: 'Business',
                authorCategory: '',
                title: 'Live reel',
                canContact: false,
                initiallyLiked: true,
                likesCount: 5,
              ),
            ],
            onSocialAction: (_, action) async {
              expect(action, ReelSocialAction.like);
              requests++;
              return const ReelSocialResult(active: false, count: 4);
            },
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('reel-like-button-live-like')));
    await tester.pump();

    expect(requests, 1);
    expect(find.text('4'), findsOneWidget);
  });
}
