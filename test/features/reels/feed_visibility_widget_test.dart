import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/widgets/verified_badge.dart';
import 'package:roadik/features/add_request/presentation/pages/add_request_screen.dart';
import 'package:roadik/features/reels/presentation/widgets/tiktok_style_reel_player.dart';
import 'package:roadik/features/reels/services/reel_cache_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  testWidgets('demo reel keeps follow and verified badge while bottom CTA stays hidden', (tester) async {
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

    expect(find.byKey(const ValueKey('reel-primary-cta-demo')), findsNothing);
    expect(find.byKey(const ValueKey('follow-author-Demo')), findsOneWidget);
    expect(find.byType(RoadikVerifiedBadge), findsOneWidget);
  });

  testWidgets(
    'own live reel shows Like, Comments, Share and Save while hiding Report and bottom CTA',
    (tester) async {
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
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('reel-comments-button-own-live')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('reel-share-button')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('reel-bookmark-button-own-live')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('reel-more-menu')), findsNothing);
      expect(
        find.byKey(const ValueKey('reel-primary-cta-own-live')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('reel-business-cta-own-live')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'individual reel shows person fallback avatar while business reel shows storefront fallback',
    (tester) async {
      await pumpPlayer(
        tester,
        const ReelVideoItem(
          id: 'individual-reel',
          videoUrl: '',
          thumbnailUrl: '',
          authorName: 'Ahmed',
          authorCategory: '',
          title: 'Individual post',
          canContact: false,
          isBusinessListing: false,
          showFollow: false,
          showVerified: false,
        ),
      );

      expect(find.byIcon(Icons.person_rounded), findsOneWidget);
      expect(find.byIcon(Icons.storefront_rounded), findsNothing);

      await pumpPlayer(
        tester,
        const ReelVideoItem(
          id: 'business-reel',
          videoUrl: '',
          thumbnailUrl: '',
          authorName: 'Giza Motors',
          authorCategory: '',
          title: 'Business post',
          canContact: false,
          isBusinessListing: true,
          showFollow: false,
          showVerified: false,
        ),
      );

      expect(find.byIcon(Icons.storefront_rounded), findsOneWidget);
      expect(find.byIcon(Icons.person_rounded), findsNothing);
    },
  );

  testWidgets('bottom CTA button stays hidden for link CTA reels too', (tester) async {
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
      findsNothing,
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

  testWidgets('photo-only reel hides the bottom video loading bar', (
    tester,
  ) async {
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
                id: 'photo-only-reel',
                videoUrl: '',
                thumbnailUrl: '',
                authorName: 'Giza Motors',
                authorCategory: 'سيارات',
                title: 'Toyota Camry 2020',
                canContact: false,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const ValueKey('reel-video-loading-bar')), findsNothing);
  });

  testWidgets('AddRequestScreen never shows a back button even when Navigator canPop', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddRequestScreen()),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsNothing);
  });
}
