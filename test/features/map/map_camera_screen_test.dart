import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/location/domain/device_location.dart';
import 'package:roadik/core/localization/map_filter_strings.dart';
import 'package:roadik/features/map/data/map_view_session.dart';
import 'package:roadik/features/map/domain/entities/map_camera_pose.dart';
import 'package:roadik/features/map/domain/entities/map_filter_result.dart';
import 'package:roadik/features/map/presentation/controllers/map_camera_controller.dart';
import 'package:roadik/features/map/presentation/pages/roadik_map_screen.dart';
import 'package:roadik/features/map/presentation/widgets/map_location_button.dart';
import '../../core/location/location_test_fakes.dart';
import 'map_camera_test_driver.dart';
import 'map_filter_test_app.dart';
import 'map_search_test_repository.dart';

void main() {
  Future<void> mount(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(mapTestApp(child));
    await tester.pumpAndSettle();
  }

  MapLocationButton button(WidgetTester tester) =>
      tester.widget(find.byKey(const Key('map-my-location')));

  testWidgets(
    'map button reflects camera, gestures and recenter, not permission',
    (tester) async {
      final location = FakeLocationRepository()
        ..result = LocationAccess.available(locationFix());
      final session = MapViewSession();
      final camera = MapCameraController(session);
      final driver = TestMapCameraDriver()..controller = camera;
      await camera.attach(driver);
      await mount(
        tester,
        RoadikMapScreen(
          mapRepository: SearchTestRepository(),
          locationRepository: location,
          viewSession: session,
          cameraController: camera,
        ),
      );
      expect(button(tester).isCentered, isTrue);
      camera.userGesture();
      camera.cameraChanged(
        const MapCameraPose(latitude: 31.2, longitude: 29.9, zoom: 14),
      );
      await tester.pump();
      expect(button(tester).isCentered, isFalse);
      await tester.tap(find.byKey(const Key('map-my-location')));
      await tester.pumpAndSettle();
      expect(location.requests, contains(LocationRequest.userRefresh));
      expect(button(tester).isCentered, isTrue);
      expect(driver.moves.last.latitude, 30.0444);
      expect(driver.moves.last.longitude, 31.2357);
      expect(driver.moves.last.zoom, 15);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      camera.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets(
    'fallback never claims a real user dot or centered native map',
    (tester) async {
      await mount(
        tester,
        RoadikMapScreen(
          mapRepository: SearchTestRepository(),
          locationRepository: FakeLocationRepository()
            ..result = LocationAccess.available(locationFix()),
        ),
      );
      expect(button(tester).isCentered, isFalse);
      expect(find.text('أنت'), findsNothing);
      expect(find.text('موقعك بدقة'), findsNothing);
      expect(
        find.text(MapFilterStrings.ar[MapFilterStrings.schematicMap]!),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets(
    'recreated map restores view, filters and search; deep link can override search',
    (tester) async {
      final session = MapViewSession()
        ..filters = const MapFilterResult(
          selectedCategory: 'mechanics',
          categoryLabel: 'ميكانيكا',
          governorate: 'القاهرة',
          onlyNear: true,
          nearbyRadiusKm: 15,
        );
      final location = FakeLocationRepository()
        ..result = LocationAccess.available(locationFix());
      final repository = SearchTestRepository();
      final camera = MapCameraController(session);
      final driver = TestMapCameraDriver()..controller = camera;
      await camera.attach(driver);
      await mount(
        tester,
        RoadikMapScreen(
          key: const Key('first-map'),
          viewSession: session,
          mapRepository: repository,
          locationRepository: location,
          cameraController: camera,
        ),
      );
      await tester.enterText(find.byType(TextField).first, 'care');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      const away = MapCameraPose(
        latitude: 31.2,
        longitude: 29.9,
        zoom: 13.7,
        bearing: 48,
      );
      camera.userGesture();
      camera.cameraChanged(away);
      await tester.pumpWidget(const SizedBox.shrink());
      camera.dispose();
      expect(session.filters?.searchQuery, 'care');

      final restored = MapCameraController(session);
      final restoredDriver = TestMapCameraDriver()..controller = restored;
      await restored.attach(restoredDriver);
      await tester.pumpWidget(
        mapTestApp(
          RoadikMapScreen(
            key: const Key('second-map'),
            viewSession: session,
            mapRepository: repository,
            locationRepository: location,
            cameraController: restored,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(repository.queries.last.search, 'care');
      expect(repository.queries.last.category, 'mechanics');
      expect(repository.queries.last.onlyNear, isTrue);
      expect(repository.queries.last.radiusKm, 15);
      expect(session.filters?.governorate, 'القاهرة');
      expect(restoredDriver.moves.single, same(away));
      expect(button(tester).isCentered, isFalse);
      await tester.pumpWidget(const SizedBox.shrink());
      restored.dispose();

      await tester.pumpWidget(
        mapTestApp(
          RoadikMapScreen(
            key: const Key('linked-map'),
            viewSession: session,
            initialSearch: 'new query',
            mapRepository: repository,
            locationRepository: location,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(repository.queries.last.search, 'new query');
      expect(session.camera, same(away));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets(
    'permission revoked on return clears active location and near filter without resetting view',
    (tester) async {
      final session = MapViewSession();
      final location = FakeLocationRepository()
        ..result = LocationAccess.available(locationFix());
      final camera = MapCameraController(session);
      final driver = TestMapCameraDriver()..controller = camera;
      await camera.attach(driver);
      final repository = SearchTestRepository();
      Widget screen(bool active) => RoadikMapScreen(
        mapRepository: repository,
        locationRepository: location,
        cameraController: camera,
        viewSession: session,
        isActive: active,
      );
      await mount(tester, screen(true));
      final saved = session.camera;
      await tester.pumpWidget(mapTestApp(screen(false)));
      await tester.pumpAndSettle();
      location.result = const LocationAccess(LocationAccessStatus.denied);
      await tester.pumpWidget(mapTestApp(screen(true)));
      await tester.pumpAndSettle();
      expect(button(tester).isCentered, isFalse);
      expect(session.camera, same(saved));
      expect(find.byType(AlertDialog), findsNothing);
      expect(driver.moves, hasLength(1));
      await tester.pumpWidget(const SizedBox.shrink());
      camera.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );
}
