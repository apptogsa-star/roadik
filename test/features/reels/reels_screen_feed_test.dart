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
          home: ReelsScreen(feedApi: api, initialFilters: filters),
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
}
