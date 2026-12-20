import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/injection_container.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/explore/data/discovery_api.dart';
import 'package:roadik/features/explore/presentation/pages/explore_screen.dart';
import 'package:roadik/features/home/presentation/widgets/explore_car_brands_section.dart';
import 'package:roadik/features/home/presentation/widgets/roadik_categories_grid.dart';
import 'package:roadik/features/home/presentation/widgets/roadik_reels_horizontal_feed.dart';
import 'package:roadik/features/main_screen/presentation/widgets/custom_bottom_nav_bar.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';

class _FakeDiscoveryApi extends DiscoveryApi {
  _FakeDiscoveryApi() : super(apiClient: ApiClient(dio: Dio()));

  @override
  Future<DiscoveryPage<BusinessSummary>> getBusinesses(
    FeedQuery filters, {
    int page = 1,
    int perPage = 12,
  }) async {
    return const DiscoveryPage(
      items: [],
      currentPage: 1,
      lastPage: 1,
      total: 0,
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

  @override
  Future<List<DiscoveryCategory>> getCategories({String? locale}) async => [];

  @override
  Future<List<VehicleMakeItem>> getVehicleMakes({String? locale}) async => [
        const VehicleMakeItem(id: 1, slug: 'Toyota', name: 'Toyota'),
        const VehicleMakeItem(id: 2, slug: 'hyundai', name: 'Hyundai'),
      ];

  @override
  Future<List<VehicleModelItem>> getVehicleModels({
    required String make,
    String? locale,
  }) async =>
      [
        const VehicleModelItem(id: 10, slug: 'elantra', name: 'Elantra'),
      ];

  @override
  Future<List<VehicleYearItem>> getVehicleYears({
    required String make,
    required String model,
    int? modelId,
    int? generationId,
  }) async =>
      [
        const VehicleYearItem(value: 2020, label: '2020'),
      ];

  @override
  Future<List<VehicleLookupItem>> getVehicleGenerations({
    required String make,
    required String model,
    required int year,
    int? modelId,
  }) async =>
      [
        const VehicleLookupItem(id: 20, slug: 'ad', name: 'AD (2016–2020)'),
      ];
}

void main() {
  setUpAll(() {
    if (!sl.isRegistered<DiscoveryApi>()) {
      sl.registerLazySingleton<DiscoveryApi>(() => _FakeDiscoveryApi());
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
      expect(find.text(AppStringsCatalog01.home), findsOneWidget);
      expect(find.text(AppStringsCatalog01.explore), findsOneWidget);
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

  testWidgets('vehicle filter opens the dependent make and model controls', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          theme: ThemeData(splashFactory: NoSplash.splashFactory),
          home: const ExploreScreen(openFiltersInitially: true),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text('فلاتر التصفية والتصنيف'), findsOneWidget);
    expect(find.text('تطبيق الفلاتر'), findsOneWidget);
    expect(find.text('إعادة ضبط'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home vehicle brand prefilters the reels and can be cleared', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          theme: ThemeData(splashFactory: NoSplash.splashFactory),
          home: const ExploreScreen(initialVehicleBrand: 'Toyota'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Toyota'), findsWidgets);
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    expect(find.byIcon(Icons.close_rounded), findsNothing);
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
}
