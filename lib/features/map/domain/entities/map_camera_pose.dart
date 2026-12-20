import 'dart:math' as math;

/// Geographic camera state, independent of the native map SDK.
class MapCameraPose {
  const MapCameraPose({
    required this.latitude,
    required this.longitude,
    required this.zoom,
    this.bearing = 0,
    this.pitch = 0,
  });

  // A country overview, never presented as the user's location.
  static const overview = MapCameraPose(
    latitude: 27.5,
    longitude: 30.5,
    zoom: 5,
  );

  final double latitude;
  final double longitude;
  final double zoom;
  final double bearing;
  final double pitch;

  bool isCenteredOn(double lat, double lng) {
    const radians = math.pi / 180;
    final dLat = (lat - latitude) * radians;
    final dLng = (lng - longitude) * radians;
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(latitude * radians) *
            math.cos(lat * radians) *
            math.pow(math.sin(dLng / 2), 2);
    final meters = 12742000 * math.asin(math.sqrt(a.clamp(0, 1)));
    return zoom >= 12 && meters <= 35;
  }
}
