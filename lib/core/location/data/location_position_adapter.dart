import 'package:geolocator/geolocator.dart';
import '../domain/device_location.dart';

extension DeviceLocationPosition on DeviceLocation {
  Position toPosition() => Position(
    latitude: latitude,
    longitude: longitude,
    timestamp: measuredAt,
    accuracy: accuracy,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
}
