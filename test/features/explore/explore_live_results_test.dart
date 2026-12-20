import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/network/api_client.dart';
import 'package:roadik/features/explore/data/discovery_api.dart';
import 'package:roadik/features/explore/presentation/pages/explore_screen.dart';
import 'package:roadik/features/reels/data/feed_contract.dart';
import 'package:roadik/features/home/presentation/cubit/home_location_service.dart';

class _FakeLocationService extends HomeLocationService {
  const _FakeLocationService();

  @override
  Future<Position?> getCurrentLocation() async => Position(
    longitude: 31.2357,
    latitude: 30.0444,
    timestamp: DateTime.now(),
    accuracy: 1,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
}

class _FakeDiscoveryApi extends DiscoveryApi {
  _FakeDiscoveryApi({this.categories = const []})
      : super(apiClient: ApiClient(dio: Dio()));

  final List<DiscoveryCategory> categories;
  FeedQuery? lastBusinessFilters;
  String? lastCategoriesLocale;

  @override
  Future<DiscoveryPage<BusinessSummary>> getBusinesses(
    FeedQuery filters, {
    int page = 1,
    int perPage = 12,
  }) async {
    lastBusinessFilters = filters;
    return DiscoveryPage(
      items: const [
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
  }) async => DiscoveryPage(
    items: [
      FeedReel.fromJson({
        'slug': 'live-reel',
        'caption': 'ريل حي للتلميع',
        'seller_name': 'مركز تلميع حي',
        'photos': ['https://example.com/reel.webp'],
      }),
    ],
    currentPage: 1,
    lastPage: 1,
    total: 1,
  );

  @override
  Future<List<DiscoveryCategory>> getCategories({
    required String locale,
  }) async {
    lastCategoriesLocale = locale;
    return categories;
  }

  @override
  Future<List<VehicleMakeItem>> getVehicleMakes({String? locale}) async => const [
    VehicleMakeItem(id: 1, slug: 'toyota', name: 'Toyota'),
    VehicleMakeItem(id: 2, slug: 'bmw', name: 'BMW'),
  ];

  @override
  Future<List<VehicleModelItem>> getVehicleModels({
    required String make,
    String? locale,
  }) async => const [
    VehicleModelItem(id: 10, slug: 'corolla', name: 'Corolla'),
  ];

  @override
  Future<List<VehicleYearItem>> getVehicleYears({
    required String make,
    required String model,
    int? modelId,
    int? generationId,
  }) async => const [
    VehicleYearItem(value: 2024, label: '2024'),
  ];

  @override
  Future<List<VehicleLookupItem>> getVehicleGenerations({
    required String make,
    required String model,
    required int year,
    int? modelId,
  }) async => const [];

  @override
  Future<List<VehicleLookupItem>> getVehicleTrims({
    required String make,
    required String model,
    required int year,
    int? generationId,
    String? generation,
  }) async => const [];
}

Widget _buildTestApp(Widget home, {Locale locale = const Locale('ar')}) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (_, _) => MaterialApp(
      theme: ThemeData(splashFactory: NoSplash.splashFactory, useMaterial3: false),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar'), Locale('en')],
      locale: locale,
      home: home,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Explore shows live business and reel instead of demo samples', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _buildTestApp(ExploreScreen(discoveryApi: _FakeDiscoveryApi())),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(find.text('ريل حي للتلميع'), findsWidgets);
    expect(find.text('ورشة القاهرة للسيارات'), findsNothing);
  });

  testWidgets('near chip sends paired coordinates to live discovery', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = _FakeDiscoveryApi();

    await tester.pumpWidget(
      _buildTestApp(
        ExploreScreen(
          discoveryApi: api,
          locationService: const _FakeLocationService(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    await tester.tap(find.byKey(const Key('explore_near_me_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(api.lastBusinessFilters?.near, isTrue);
    expect(api.lastBusinessFilters?.locationHeaders, {
      'X-Device-Lat': '30.0444',
      'X-Device-Lng': '31.2357',
    });
  });

  testWidgets('Explore 3-way tabs switch properly between All, Reels and Businesses without View All buttons', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = _FakeDiscoveryApi();

    await tester.pumpWidget(
      _buildTestApp(ExploreScreen(discoveryApi: api)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    // Verify top tabs exist
    expect(find.text('الكل'), findsWidgets);
    expect(find.text('الريلات'), findsWidgets);
    expect(find.text('الأنشطة'), findsWidgets);

    // Tap on 'الكل' tab
    await tester.tap(find.text('الكل').first);
    await tester.pumpAndSettle();

    // In 'All' view, both sections appear
    expect(find.text('أحدث الريلات'), findsOneWidget);
    expect(find.text('مركز تلميع حي'), findsWidgets);
    // 'عرض الكل' is NOT present in either section
    expect(find.text('عرض الكل'), findsNothing);

    // Tap on 'الأنشطة' tab
    await tester.tap(find.text('الأنشطة').first);
    await tester.pumpAndSettle();
    expect(find.text('مركز تلميع حي'), findsWidgets);
  });

  testWidgets('Explore shows shimmer skeleton during initial loading instead of circular spinner', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _buildTestApp(ExploreScreen(discoveryApi: _FakeDiscoveryApi())),
    );
    await tester.pump();

    // Shimmer skeletons should be visible during loading
    expect(find.byKey(const Key('explore_reels_shimmer')), findsOneWidget);
    expect(find.byKey(const Key('explore_businesses_shimmer')), findsOneWidget);

    // Complete loading
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    // Shimmers replaced with actual loaded data
    expect(find.byKey(const Key('explore_reels_shimmer')), findsNothing);
    expect(find.byKey(const Key('explore_businesses_shimmer')), findsNothing);
    expect(find.text('ريل حي للتلميع'), findsWidgets);
    expect(find.text('مركز تلميع حي'), findsWidgets);
  });

  testWidgets(
    'Explore forwards subcategory, intent, and search deep-link params immediately',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = _FakeDiscoveryApi();

      await tester.pumpWidget(
        _buildTestApp(
          ExploreScreen(
            discoveryApi: api,
            initialFocus: 'businesses',
            initialCategorySlug: 'oil-change',
            initialIntent: 'sale',
            initialSearch: 'tucson',
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(api.lastBusinessFilters?.category, 'oil-change');
      expect(api.lastBusinessFilters?.intent, 'sale');
      expect(api.lastBusinessFilters?.search, 'tucson');
    },
  );

  testWidgets(
    'Explore displays backend category names directly without static override',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final api = _FakeDiscoveryApi(
        categories: const [
          DiscoveryCategory(
            id: 1,
            slug: 'vehicles',
            name: 'Dealerships & Cars',
            children: [],
          ),
          DiscoveryCategory(
            id: 9,
            slug: 'roadside-assistance',
            name: 'Roadside Assistance',
            children: [],
          ),
          DiscoveryCategory(
            id: 14,
            slug: 'detailing-protection',
            name: 'Protection and Care',
            children: [],
          ),
        ],
      );

      await tester.pumpWidget(
        _buildTestApp(
          ExploreScreen(discoveryApi: api),
          locale: const Locale('en'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(api.lastCategoriesLocale, 'en');
      expect(find.text('Dealerships & Cars'), findsOneWidget);
      expect(find.text('Roadside Assistance'), findsOneWidget);
      await tester.drag(
        find.text('Dealerships & Cars'),
        const Offset(-280, 0),
      );
      await tester.pump();
      expect(find.text('Protection and Care'), findsOneWidget);
      expect(find.text('المساعدة على الطريق'), findsNothing);
      expect(find.text('Showrooms & Cars'), findsNothing);
    },
  );
}
