import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:roadik/config/shared_preference/shared_preference.dart';
import 'package:roadik/core/location/data/geolocator_location_repository.dart';
import 'package:roadik/core/location/domain/device_location.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'location_test_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeLocationPlatform platform;
  late GeolocatorLocationRepository repository;
  late bool prompted;
  setUp(() {
    platform = FakeLocationPlatform();
    prompted = false;
    repository = GeolocatorLocationRepository(
      platform: platform,
      hasPrompted: () => prompted,
      markPrompted: () async {
        prompted = true;
      },
    );
  });

  test(
    'passive reads never ask; first Home asks once and shares granted fix',
    () async {
      expect((await repository.locate()).status, LocationAccessStatus.denied);
      expect(platform.prompts, 0);
      final home = await repository.locate(
        request: LocationRequest.firstHomeVisit,
      );
      final map = await repository.locate(request: LocationRequest.userAction);
      expect(home.location, isNotNull);
      expect(identical(home.location, map.location), isTrue);
      expect(platform.prompts, 1);
      expect(platform.reads, 1);
      expect(prompted, isTrue);
    },
  );

  test(
    'denial allows fallback and Home refresh/restart does not nag',
    () async {
      platform.requestedPermission = LocationPermission.denied;
      final result = await repository.locate(
        request: LocationRequest.firstHomeVisit,
      );
      expect(result.status, LocationAccessStatus.denied);
      expect(result.location, isNull);
      await repository.locate(request: LocationRequest.firstHomeVisit);
      repository = GeolocatorLocationRepository(
        platform: platform,
        hasPrompted: () => prompted,
        markPrompted: () async {
          prompted = true;
        },
      );
      await repository.locate(request: LocationRequest.firstHomeVisit);
      expect(platform.prompts, 1);
      expect(platform.reads, 0);
      expect(platform.appSettings, 0);
      await repository.locate(request: LocationRequest.userAction);
      expect(platform.prompts, 2);
    },
  );

  test(
    'existing permission needs no prompt or previously cached OS position',
    () async {
      platform.permission = LocationPermission.whileInUse;
      final result = await repository.locate(
        request: LocationRequest.firstHomeVisit,
      );
      expect(result.location?.latitude, 30.0444);
      expect(platform.prompts, 0);
      expect(platform.reads, 1);
    },
  );

  test(
    'system blocked permission offers recovery without automatically opening settings',
    () async {
      platform.requestedPermission = LocationPermission.deniedForever;
      final blocked = await repository.locate(
        request: LocationRequest.userAction,
      );
      expect(blocked.status, LocationAccessStatus.settingsRequired);
      expect(platform.appSettings, 0);
      // Android may only report denied on subsequent checkPermission calls.
      platform.permission = LocationPermission.denied;
      await repository.locate(request: LocationRequest.userAction);
      expect(platform.prompts, 1);
      platform.permission = LocationPermission.whileInUse;
      expect((await repository.locate()).location, isNotNull);
    },
  );

  test('GPS off and GPS failure return a usable no-location outcome', () async {
    // Passive and iOS flows never prompt or invoke getCurrentPosition when GPS is off.
    platform.enabled = false;
    expect(
      (await repository.locate()).status,
      LocationAccessStatus.serviceDisabled,
    );
    expect(platform.prompts, 0);
    expect(platform.reads, 0);

    final iosRepo = GeolocatorLocationRepository(
      platform: platform,
      hasPrompted: () => prompted,
      markPrompted: () async => prompted = true,
      canResolveLocationServiceInApp: false,
    );
    expect(
      (await iosRepo.locate(request: LocationRequest.userAction)).status,
      LocationAccessStatus.serviceDisabled,
    );
    expect(platform.prompts, 0);
    expect(platform.reads, 0);

    platform.enabled = true;
    platform.permission = LocationPermission.whileInUse;
    platform.position = () async => throw TimeoutException('GPS unavailable');
    expect(
      (await repository.locate()).status,
      LocationAccessStatus.unavailable,
    );
    expect(platform.locationSettings, 0);
  });

  test(
    'Android explicit action asks permission first and resolves GPS in-app when possible',
    () async {
      final androidRepo = GeolocatorLocationRepository(
        platform: platform,
        hasPrompted: () => prompted,
        markPrompted: () async => prompted = true,
        canResolveLocationServiceInApp: true,
      );
      platform.enabled = false;
      platform.permission = LocationPermission.denied;
      platform.requestedPermission = LocationPermission.whileInUse;
      // Simulate Google Play Services turning GPS on after user taps "Turn on".
      platform.position = () async {
        platform.enabled = true;
        return Position(
          latitude: 30.05,
          longitude: 31.24,
          timestamp: DateTime.now(),
          accuracy: 15,
          altitude: 0,
          altitudeAccuracy: 0,
          heading: 0,
          headingAccuracy: 0,
          speed: 0,
          speedAccuracy: 0,
        );
      };

      final result = await androidRepo.locate(
        request: LocationRequest.userRefresh,
      );
      expect(result.status, LocationAccessStatus.available);
      expect(result.location?.latitude, 30.05);
      expect(platform.prompts, 1);
      expect(platform.reads, 1);
      expect(platform.locationSettings, 0);
    },
  );

  test(
    'Android explicit action falls back to serviceDisabled if user declines in-app GPS prompt or lacks GMS',
    () async {
      final androidRepo = GeolocatorLocationRepository(
        platform: platform,
        hasPrompted: () => prompted,
        markPrompted: () async => prompted = true,
        canResolveLocationServiceInApp: true,
      );
      platform.enabled = false;
      platform.permission = LocationPermission.whileInUse;

      final result = await androidRepo.locate(
        request: LocationRequest.userRefresh,
      );
      expect(result.status, LocationAccessStatus.serviceDisabled);
      expect(platform.prompts, 0);
      expect(platform.reads, 1);
      expect(platform.locationSettings, 0);
    },
  );

  test(
    'slight GPS forward clock skew is accepted and indoor timeout falls back to fresh last-known fix',
    () async {
      final now = DateTime.now();
      platform.permission = LocationPermission.whileInUse;
      repository = GeolocatorLocationRepository(
        platform: platform,
        now: () => now,
      );
      platform.position = () async => throw TimeoutException('Indoors timeout');
      platform.lastKnownPosition = () async => Position(
        latitude: 30.06,
        longitude: 31.25,
        timestamp: now.add(const Duration(seconds: 5)),
        accuracy: 25,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0,
      );

      final result = await repository.locate(
        request: LocationRequest.userRefresh,
      );
      expect(result.status, LocationAccessStatus.available);
      expect(result.location?.latitude, 30.06);
      expect(platform.lastKnownReads, 1);
    },
  );

  test(
    'revoking permission clears a shared fix before it can be reused',
    () async {
      platform.permission = LocationPermission.whileInUse;
      await repository.locate();
      platform.permission = LocationPermission.denied;
      expect((await repository.readCached()).location, isNull);
      expect(platform.prompts, 0);
      platform.permission = LocationPermission.whileInUse;
      expect((await repository.readCached()).location, isNull);
      await repository.locate();
      expect(platform.reads, 2);
    },
  );

  test(
    'cached read does not start GPS and expired fixes are not reused',
    () async {
      var now = DateTime.now();
      platform.permission = LocationPermission.whileInUse;
      repository = GeolocatorLocationRepository(
        platform: platform,
        now: () => now,
      );
      expect((await repository.readCached()).location, isNull);
      expect(platform.reads, 0);
      await repository.locate();
      now = now.add(const Duration(minutes: 6));
      expect((await repository.readCached()).location, isNull);
      expect(platform.reads, 1);
      // Reject an outdated fix returned by the provider as well.
      expect((await repository.locate()).location, isNull);
    },
  );

  test(
    'concurrent Home and map request one permission and one GPS read',
    () async {
      final pending = Completer<Position>();
      platform.position = () => pending.future;
      final requests = [
        repository.locate(request: LocationRequest.firstHomeVisit),
        repository.locate(request: LocationRequest.userAction),
      ];
      pending.complete(await FakeLocationPlatform().getCurrentPosition());
      final results = await Future.wait(requests);
      expect(results.every((r) => r.location != null), isTrue);
      expect(platform.prompts, 1);
      expect(platform.reads, 1);
    },
  );

  test(
    'explicit tap queued behind passive denial still asks permission',
    () async {
      final results = await Future.wait([
        repository.locate(),
        repository.locate(request: LocationRequest.userAction),
      ]);
      expect(results.first.status, LocationAccessStatus.denied);
      expect(results.last.location, isNotNull);
      expect(platform.prompts, 1);
    },
  );

  test(
    'map recenter refreshes GPS while ordinary reads still reuse the fix',
    () async {
      platform.permission = LocationPermission.whileInUse;
      await repository.locate();
      await repository.locate();
      expect(platform.reads, 1);
      await repository.locate(request: LocationRequest.userRefresh);
      expect(platform.reads, 2);
      expect(platform.prompts, 0);
    },
  );

  test('logout preserves automatic Home prompt history', () async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await AppPreferences.init();
    await AppPreferences().setBool(
      GeolocatorLocationRepository.homePromptKey,
      true,
    );
    await AppPreferences().logout();
    expect(
      AppPreferences().getBool(GeolocatorLocationRepository.homePromptKey),
      isTrue,
    );
  });
}
