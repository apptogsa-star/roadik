import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/reels/data/feed_api.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';
import 'package:roadik/features/reels/presentation/pages/reels_screen.dart';

class _FakeFeedApi extends FeedApi {
  _FakeFeedApi(this.load) : super(apiClient: ApiClient(dio: Dio()));

  final Future<FeedPage> Function(FeedQuery) load;

  @override
  Future<FeedPage> getFeed(FeedQuery query) => load(query);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpFeed(
    WidgetTester tester,
    FeedApi api, {
    FeedQuery? filters,
    String? initialReelSlug,
    String? scopeTitle,
  }) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          theme: ThemeData(splashFactory: NoSplash.splashFactory),
          home: ReelsScreen(
            feedApi: api,
            initialFilters: filters,
            initialReelSlug: initialReelSlug,
            scopeTitle: scopeTitle,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('an empty successful Feed has a dedicated empty state', (
    tester,
  ) async {
    final api = _FakeFeedApi(
      (_) async => FeedPage.fromData({
        'items': <dynamic>[],
        'tab': 'for_you',
        'tabs': ['for_you', 'following'],
        'has_more': false,
      }),
    );

    await pumpFeed(tester, api);
    await tester.pump();

    expect(find.byKey(const ValueKey('feed-empty-state')), findsOneWidget);
    expect(find.byKey(const ValueKey('feed-tab-following')), findsOneWidget);
  });

  testWidgets('a failed Feed request offers retry and removes demo fallback', (
    tester,
  ) async {
    var calls = 0;
    final api = _FakeFeedApi((_) async {
      calls++;
      if (calls == 1) throw Exception('network unavailable');
      return FeedPage.fromData({
        'items': <dynamic>[],
        'tab': 'for_you',
        'has_more': false,
      });
    });

    await pumpFeed(tester, api);
    await tester.pump();
    expect(find.byKey(const ValueKey('feed-retry-button')), findsOneWidget);
    expect(find.byKey(const ValueKey('feed-demo-button')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('feed-retry-button')));
    await tester.pump();
    await tester.pump();
    expect(calls, 2);
    expect(find.byKey(const ValueKey('feed-empty-state')), findsOneWidget);
  });

  testWidgets('switching to Following requests its own server tab', (
    tester,
  ) async {
    final requested = <String>[];
    final api = _FakeFeedApi((query) async {
      requested.add(query.tab);
      return FeedPage.fromData({
        'items': <dynamic>[],
        'tab': query.tab,
        'tabs': ['for_you', 'following'],
        'has_more': false,
      });
    });
    await pumpFeed(tester, api);
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('feed-tab-following')));
    await tester.pump();
    await tester.pump();
    expect(requested, ['for_you', 'following']);
  });

  testWidgets('Explore near coordinates continue into Feed', (tester) async {
    FeedQuery? requested;
    final api = _FakeFeedApi((query) async {
      requested = query;
      return FeedPage.fromData({
        'items': <dynamic>[],
        'tab': query.tab,
        'has_more': false,
      });
    });
    await pumpFeed(
      tester,
      api,
      filters: const FeedQuery(
        near: true,
        latitude: 30.0444,
        longitude: 31.2357,
      ),
    );
    await tester.pump();
    expect(requested?.locationHeaders, {
      'X-Device-Lat': '30.0444',
      'X-Device-Lng': '31.2357',
    });
  });

  testWidgets(
    'exact vehicle IDs survive Feed query rebuilding and tab changes',
    (tester) async {
      final requests = <FeedQuery>[];
      final api = _FakeFeedApi((query) async {
        requests.add(query);
        return FeedPage.fromData({
          'items': [],
          'tab': query.tab,
          'has_more': false,
        });
      });
      await pumpFeed(
        tester,
        api,
        filters: const FeedQuery(
          modelId: 72,
          generationId: 80,
          trimId: 121,
          year: 2018,
        ),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('feed-tab-following')));
      await tester.pump();
      await tester.pump();
      expect(requests, hasLength(2));
      for (final query in requests) {
        expect(query.toParameters()['model_id'], 72);
        expect(query.toParameters()['generation_id'], 80);
        expect(query.toParameters()['trim_id'], 121);
        expect(query.year, 2018);
      }
    },
  );

  testWidgets(
    'business-scoped feed sends business slug and reel slug, hides tabs, and shows scope title',
    (tester) async {
      final requests = <FeedQuery>[];
      final api = _FakeFeedApi((query) async {
        requests.add(query);
        return FeedPage.fromData({
          'items': [],
          'tab': 'for_you',
          'has_more': false,
        });
      });

      await pumpFeed(
        tester,
        api,
        initialReelSlug: 'reel-81',
        filters: const FeedQuery(business: 'roadik-qa-polish-2026'),
        scopeTitle: 'Roadik QA Center',
      );
      await tester.pump();

      expect(requests, hasLength(1));
      expect(requests.first.toParameters()['business'], 'roadik-qa-polish-2026');
      expect(requests.first.toParameters()['reel'], 'reel-81');
      expect(find.byKey(const ValueKey('feed-tab-for_you')), findsNothing);
      expect(find.byKey(const ValueKey('feed-tab-following')), findsNothing);
      expect(find.byKey(const ValueKey('feed-scope-title')), findsOneWidget);
      expect(find.text('Roadik QA Center'), findsOneWidget);
    },
  );

  testWidgets(
    'seller-scoped feed sends seller public_id and hides For You / Following tabs',
    (tester) async {
      final requests = <FeedQuery>[];
      final api = _FakeFeedApi((query) async {
        requests.add(query);
        return FeedPage.fromData({
          'items': [],
          'tab': 'for_you',
          'has_more': false,
        });
      });

      await pumpFeed(
        tester,
        api,
        initialReelSlug: 'seller-reel-1',
        filters: const FeedQuery(seller: '126090004'),
        scopeTitle: 'Ahmed Seller',
      );
      await tester.pump();

      expect(requests, hasLength(1));
      expect(requests.first.toParameters()['seller'], '126090004');
      expect(requests.first.toParameters()['reel'], 'seller-reel-1');
      expect(find.byKey(const ValueKey('feed-tab-for_you')), findsNothing);
      expect(find.byKey(const ValueKey('feed-tab-following')), findsNothing);
      expect(find.text('Ahmed Seller'), findsOneWidget);
    },
  );
}
