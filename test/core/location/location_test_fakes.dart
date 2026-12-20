import 'package:geolocator/geolocator.dart';
import 'package:roadik/core/location/domain/device_location.dart';
import 'package:roadik/core/location/domain/device_location_repository.dart';

DeviceLocation locationFix([DateTime? at]) => DeviceLocation(
  latitude: 30.0444,
  longitude: 31.2357,
  measuredAt: at ?? DateTime.now(),
  accuracy: 20,
);

class FakeLocationPlatform extends GeolocatorPlatform {
  bool enabled = true;
  LocationPermission permission = LocationPermission.denied;
  LocationPermission requestedPermission = LocationPermission.whileInUse;
  int prompts = 0;
  int reads = 0;
  int appSettings = 0;
  int locationSettings = 0;
  int lastKnownReads = 0;
  Future<Position> Function()? position;
  Future<Position?> Function()? lastKnownPosition;

  @override
  Future<bool> isLocationServiceEnabled() async => enabled;
  @override
  Future<LocationPermission> checkPermission() async => permission;
  @override
  Future<LocationPermission> requestPermission() async {
    prompts++;
    permission = requestedPermission;
    return permission;
  }

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    reads++;
    if (position != null) return position!();
    if (!enabled) throw const LocationServiceDisabledException();
    return Position(
      latitude: 30.0444,
      longitude: 31.2357,
      timestamp: DateTime.now(),
      accuracy: 20,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
  }

  @override
  Future<Position?> getLastKnownPosition({
    bool forceLocationManager = false,
  }) async {
    lastKnownReads++;
    if (lastKnownPosition != null) return lastKnownPosition!();
    return null;
  }

  @override
  Future<bool> openAppSettings() async {
    appSettings++;
    return true;
  }

  @override
  Future<bool> openLocationSettings() async {
    locationSettings++;
    return true;
  }
}

class FakeLocationRepository implements DeviceLocationRepository {
  LocationAccess result = const LocationAccess(LocationAccessStatus.denied);
  final requests = <LocationRequest>[];
  int cachedReads = 0;
  int appSettings = 0;
  int locationSettings = 0;
  bool opensSettings = true;

  @override
  Future<LocationAccess> locate({
    LocationRequest request = LocationRequest.passive,
  }) async {
    requests.add(request);
    return result;
  }

  @override
  Future<LocationAccess> readCached() async {
    cachedReads++;
    return result;
  }

  @override
  Future<bool> openAppSettings() async {
    appSettings++;
    return opensSettings;
  }

  @override
  Future<bool> openLocationSettings() async {
    locationSettings++;
    return opensSettings;
  }
}
