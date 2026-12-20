import 'device_location.dart';

abstract class DeviceLocationRepository {
  Future<LocationAccess> locate({
    LocationRequest request = LocationRequest.passive,
  });
  Future<LocationAccess> readCached();
  Future<bool> openAppSettings();
  Future<bool> openLocationSettings();
}
