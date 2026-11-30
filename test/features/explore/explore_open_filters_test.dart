import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/explore/data/discovery_api.dart';
import 'package:roadik/features/explore/presentation/pages/explore_screen.dart';
import 'package:roadik/features/home/presentation/cubit/home_location_service.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';
import 'package:roadik/features/reels/presentation/pages/reels_screen.dart';

class _FakeDiscoveryApi extends DiscoveryApi {
  _FakeDiscoveryApi() : super(apiClient: ApiClient(dio: Dio()));

  @override
  Future<DiscoveryPage<BusinessSummary>> getBusinesses(
    FeedQuery filters, {
    int page = 1,
    int perPage = 12,
  }) async {
    return const DiscoveryPage(
      items: [
        BusinessSummary(
          slug: 'live-polish',
          name: 'مركز تلميع حي',
          businessType: 'تلميع',
          city: 'القاهرة',
          verified: false,
          reviewsAverage: null,
          reviewsCount: 0,
        ),
      ],
      currentPage: 1,
      lastPage: 1,
      total: 1,
    );
  }

  @override
  Future<DiscoveryPage<FeedReel>> getReels(
    FeedQuery filters, {
    int page = 1,
    int perPage = 20,
  }) async {
    return const DiscoveryPage(
      items: [],
      currentPage: 1,
      lastPage: 1,
      total: 0,
    );
  }
}

void main() {
  Widget buildApp(Widget home) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: home,
      ),
    );
  }

  testWidgets(
    'ExploreScreen with openFiltersInitially: true automatically presents Filter Bottom Sheet',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        buildApp(
          ExploreScreen(
            discoveryApi: _FakeDiscoveryApi(),
            locationService: const HomeLocationService(),
            openFiltersInitially: true,
          ),
        ),
      );

      // Initial pump
      await tester.pump();
      // Allow the 300ms delayed bottom sheet to trigger and animate
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      // Verify that the Filter Sheet with Apply button is visible
      expect(find.text('فلاتر التصفية والتصنيف'), findsOneWidget);
      expect(find.text('تطبيق الفلاتر'), findsOneWidget);
      expect(find.text('إعادة ضبط'), findsOneWidget);
    },
  );
}
