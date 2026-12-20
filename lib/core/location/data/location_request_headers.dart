import '../domain/device_location.dart';
import '../domain/device_location_repository.dart';
import 'geolocator_location_repository.dart';

/// Only used by location-aware read endpoints. A network request can reuse
/// foreground permission, but cannot ask for permission or open settings.
class LocationRequestHeaders {
  const LocationRequestHeaders({DeviceLocationRepository? repository})
    : _repository = repository;
  final DeviceLocationRepository? _repository;

  Future<Map<String, String>> load({
    Map<String, String> explicit = const {},
  }) async {
    final latText = explicit['X-Device-Lat'];
    final lngText = explicit['X-Device-Lng'];
    final hasExplicit = latText != null || lngText != null;
    final lat = double.tryParse(latText ?? '');
    final lng = double.tryParse(lngText ?? '');
    if (hasExplicit &&
        (lat == null ||
            lng == null ||
            !lat.isFinite ||
            !lng.isFinite ||
            lat.abs() > 90 ||
            lng.abs() > 180)) {
      return {};
    }
    final result = await (_repository ?? GeolocatorLocationRepository.shared)
        .readCached();
    if (result.status == LocationAccessStatus.denied ||
        result.status == LocationAccessStatus.settingsRequired ||
        result.status == LocationAccessStatus.serviceDisabled) {
      return {};
    }
    final fix = result.location;
    if (hasExplicit) {
      // Keep request-specific coordinates together; do not mix them with cache.
      if (fix?.latitude == lat && fix?.longitude == lng) return fix!.headers;
      return {'X-Device-Lat': latText!, 'X-Device-Lng': lngText!};
    }
    return fix?.headers ?? {};
  }
}
