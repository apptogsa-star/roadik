enum LocationAccessStatus {
  available,
  denied,
  settingsRequired,
  serviceDisabled,
  unavailable,
}

enum LocationRequest { passive, firstHomeVisit, userAction, userRefresh }

class DeviceLocation {
  const DeviceLocation({
    required this.latitude,
    required this.longitude,
    required this.measuredAt,
    this.accuracy = 0,
  });

  final double latitude;
  final double longitude;
  final DateTime measuredAt;
  final double accuracy;

  bool get isValid =>
      latitude.isFinite &&
      longitude.isFinite &&
      latitude.abs() <= 90 &&
      longitude.abs() <= 180;

  bool isFresh(DateTime now) {
    final age = now.difference(measuredAt);
    return isValid &&
        age >= const Duration(seconds: -30) &&
        age <= const Duration(minutes: 5);
  }

  Map<String, String> get headers => {
    'X-Device-Lat': latitude.toString(),
    'X-Device-Lng': longitude.toString(),
    'X-Device-Location-At': measuredAt.toUtc().toIso8601String(),
    'X-Device-Location-Source': 'gps',
  };
}

class LocationAccess {
  const LocationAccess(this.status, {this.location});
  const LocationAccess.available(DeviceLocation fix)
    : status = LocationAccessStatus.available,
      location = fix;

  final LocationAccessStatus status;
  final DeviceLocation? location;

  bool get offersSettings =>
      status == LocationAccessStatus.settingsRequired ||
      status == LocationAccessStatus.serviceDisabled;
}
