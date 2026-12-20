import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/location/domain/device_location.dart';
import 'package:roadik/features/map/data/map_view_session.dart';
import 'package:roadik/features/map/domain/entities/map_camera_pose.dart';
import 'package:roadik/features/map/presentation/controllers/map_camera_controller.dart';
import 'map_camera_test_driver.dart';

void main() {
  late MapViewSession session;
  late MapCameraController camera;
  late TestMapCameraDriver driver;
  late DateTime now;
  DeviceLocation fix() =>
      DeviceLocation(latitude: 31.2, longitude: 29.9, measuredAt: now);
  const away = MapCameraPose(
    latitude: 26.8,
    longitude: 33.9,
    zoom: 13.7,
    bearing: 42,
    pitch: 25,
  );

  setUp(() {
    now = DateTime.now();
    session = MapViewSession();
    camera = MapCameraController(session, now: () => now);
    driver = TestMapCameraDriver()..controller = camera;
    addTearDown(camera.dispose);
  });

  for (final gpsFirst in [true, false]) {
    test('first fix centers exactly once, GPS first: $gpsFirst', () async {
      if (gpsFirst) await camera.updateLocation(fix());
      await camera.attach(driver);
      if (!gpsFirst) await camera.updateLocation(fix());
      expect(driver.moves, hasLength(1));
      expect(driver.moves.single.latitude, 31.2);
      expect(driver.moves.single.longitude, 29.9);
      expect(driver.moves.single.zoom, 15);
      expect(camera.isCenteredOnUser, isTrue);
      await camera.updateLocation(fix());
      expect(driver.moves, hasLength(1));
    });
  }

  test(
    'coordinates alone never activate the button or invent a camera fix',
    () async {
      driver.reportsCamera = false;
      await camera.updateLocation(fix());
      expect(camera.isCenteredOnUser, isFalse);
      await camera.attach(driver);
      expect(camera.isCenteredOnUser, isFalse);
      camera.cameraChanged(MapCameraPose.overview);
      expect(camera.isCenteredOnUser, isFalse);
      camera.cameraChanged(driver.moves.single);
      expect(camera.isCenteredOnUser, isTrue);
    },
  );

  test(
    'tap before native layout queues exact centering until camera is ready',
    () async {
      final revision = camera.beginLocationAction();
      await camera.updateLocation(fix());
      await camera.centerOnUser(revision: revision);
      camera.cameraChanged(MapCameraPose.overview);
      expect(camera.isCenteredOnUser, isFalse);
      await camera.attach(driver);
      expect(driver.moves.single.latitude, 31.2);
      expect(driver.moves.single.longitude, 29.9);
      expect(camera.isCenteredOnUser, isTrue);
    },
  );

  test('leaving before native readiness cancels a queued recenter', () async {
    final revision = camera.beginLocationAction();
    await camera.updateLocation(fix());
    await camera.centerOnUser(revision: revision);
    camera.suspend();
    camera.cameraChanged(away);
    await camera.attach(driver);
    expect(driver.moves.single, same(away));
    expect(camera.isCenteredOnUser, isFalse);
  });

  test('no GPS keeps a general overview with an inactive button', () async {
    await camera.attach(driver);
    await camera.updateLocation(null);
    expect(driver.moves, isEmpty);
    expect(camera.initialPose.zoom, 5);
    expect(camera.isCenteredOnUser, isFalse);
  });

  test(
    'gesture deactivates; refresh retains view; explicit tap recenters',
    () async {
      await camera.attach(driver);
      await camera.updateLocation(fix());
      camera.userGesture();
      camera.cameraChanged(away);
      expect(camera.isCenteredOnUser, isFalse);
      await camera.updateLocation(fix());
      expect(driver.moves, hasLength(1));
      expect(session.camera, same(away));
      final revision = camera.beginLocationAction();
      await camera.updateLocation(fix());
      await camera.centerOnUser(revision: revision);
      expect(driver.moves, hasLength(2));
      expect(camera.isCenteredOnUser, isTrue);
    },
  );

  test('late GPS does not override a gesture during initial load', () async {
    await camera.attach(driver);
    camera.userGesture();
    camera.cameraChanged(away);
    await camera.updateLocation(fix());
    expect(driver.moves, isEmpty);
    expect(session.camera, same(away));
  });

  test(
    'late locate result cannot override a newer selection or leaving the tab',
    () async {
      await camera.attach(driver);
      final revision = camera.beginLocationAction();
      await camera.showPlace(away);
      await camera.updateLocation(fix());
      await camera.centerOnUser(revision: revision);
      expect(driver.moves.single, same(away));
      final next = camera.beginLocationAction();
      camera.suspend();
      await camera.centerOnUser(revision: next);
      expect(driver.moves, hasLength(1));
    },
  );

  test(
    'session restores position, zoom, bearing and tilt instead of GPS',
    () async {
      session.camera = away;
      final restored = MapCameraController(session, now: () => now);
      addTearDown(restored.dispose);
      driver.controller = restored;
      await restored.updateLocation(fix());
      await restored.attach(driver);
      expect(driver.moves.single, same(away));
      expect(restored.isCenteredOnUser, isFalse);
      expect(session.camera?.bearing, 42);
      expect(session.camera?.pitch, 25);
    },
  );

  test(
    'revoked or expired location deactivates without moving the camera',
    () async {
      await camera.attach(driver);
      await camera.updateLocation(fix());
      expect(camera.isCenteredOnUser, isTrue);
      now = now.add(const Duration(minutes: 6));
      expect(camera.isCenteredOnUser, isFalse);
      await camera.updateLocation(null);
      expect(driver.moves, hasLength(1));
      expect(camera.isCenteredOnUser, isFalse);
    },
  );

  test('failed native move never claims centering succeeded', () async {
    driver.fails = true;
    await camera.attach(driver);
    await camera.updateLocation(fix());
    expect(camera.isCenteredOnUser, isFalse);
    expect(session.camera, isNull);
  });
}
