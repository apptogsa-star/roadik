import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/widgets/custom_dropdown.dart';
import 'package:roadik/features/explore/data/discovery_api.dart';
import 'package:roadik/features/explore/presentation/pages/explore_screen.dart';
import 'package:roadik/features/home/presentation/cubit/home_location_service.dart';
import 'vehicle_filter_test_api.dart';

class _Location extends HomeLocationService {
  const _Location();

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

Widget _app(
  VehicleFilterTestApi api, {
  String locale = 'ar',
  bool dark = false,
}) => ScreenUtilInit(
  designSize: const Size(375, 812),
  builder: (_, _) => MaterialApp(
    locale: Locale(locale),
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
    home: ExploreScreen(
      discoveryApi: api,
      locationService: const _Location(),
      openFiltersInitially: true,
    ),
  ),
);

Future<void> _pick(WidgetTester tester, String field, String label) async {
  final finder = find.byKey(Key('vehicle_filter_$field'));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'mobile filter flow applies exact IDs and restores them on reopen',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = VehicleFilterTestApi();
      await tester.pumpWidget(_app(api));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      await _pick(tester, 'make', 'BMW');
      await _pick(tester, 'model', '3 Series');
      // Additional filters (generation & trim) start collapsed until tapped.
      expect(find.byKey(const Key('vehicle_filter_generation')), findsNothing);
      final moreTile = find.byKey(const Key('vehicle_filter_more'));
      await tester.ensureVisible(moreTile);
      await tester.pumpAndSettle();
      await tester.tap(moreTile);
      await tester.pumpAndSettle();
      await _pick(tester, 'generation', 'G20');
      await _pick(tester, 'trim', '320i');
      await _pick(tester, 'year', '2018');
      await tester.tap(find.text('تطبيق الفلاتر'));
      await tester.pumpAndSettle();
      expect(
        api.lastQuery?.toDiscoveryParameters(),
        containsPair('model_id', 72),
      );
      expect(api.lastQuery?.generationId, 80);
      expect(api.lastQuery?.trimId, 121);
      expect(api.lastQuery?.year, 2018);

      final dynamic screen = tester.state(find.byType(ExploreScreen));
      final reopening = screen.showVehicleFilterSheet() as Future<void>;
      await tester.pumpAndSettle();
      expect(find.text('G20'), findsOneWidget);
      expect(find.text('320i'), findsOneWidget);
      expect(find.text('2018'), findsOneWidget);

      await _pick(tester, 'make', 'Toyota');
      expect(find.text('G20'), findsNothing);
      expect(find.text('320i'), findsNothing);
      expect(find.text('2018'), findsNothing);
      // Dismissing this draft keeps the previously applied BMW filter.
      Navigator.of(tester.element(find.byType(ExploreScreen))).pop();
      await tester.pumpAndSettle();
      await reopening;
      expect(api.lastQuery?.modelId, 72);
      final clearing = screen.showVehicleFilterSheet() as Future<void>;
      await tester.pumpAndSettle();
      await tester.tap(find.text('إعادة ضبط'));
      await tester.pumpAndSettle();
      await clearing;
      expect(api.lastQuery?.make, isNull);
      expect(api.lastQuery?.modelId, isNull);
      expect(api.lastQuery?.generationId, isNull);
      expect(api.lastQuery?.trimId, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('closing the English dark filter sheet during a lookup is safe', (
    tester,
  ) async {
    final api = VehicleFilterTestApi();
    final pending = Completer<List<VehicleModelItem>>();
    api.modelRequests['bmw'] = pending.future;
    await tester.pumpWidget(_app(api, locale: 'en', dark: true));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Generation & Trim (optional)'), findsOneWidget);
    await _pick(tester, 'make', 'BMW');
    final dropdown = tester.widget<CustomDropdown<String>>(
      find.byKey(const Key('vehicle_filter_model')),
    );
    expect(dropdown.enabled, isFalse);
    Navigator.of(tester.element(find.byType(ExploreScreen))).pop();
    await tester.pumpAndSettle();
    pending.complete(const [
      VehicleModelItem(id: 72, slug: '3-series', name: '3 Series'),
    ]);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'applying Near from the filter sheet obtains and keeps the GPS pair',
    (tester) async {
      final api = VehicleFilterTestApi();
      await tester.pumpWidget(_app(api));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(Switch));
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تطبيق الفلاتر'));
      await tester.pumpAndSettle();
      expect(api.lastQuery?.near, isTrue);
      expect(api.lastQuery?.locationHeaders, {
        'X-Device-Lat': '30.0444',
        'X-Device-Lng': '31.2357',
      });
      expect(tester.takeException(), isNull);
    },
  );
}
