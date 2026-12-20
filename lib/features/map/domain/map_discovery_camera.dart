import 'dart:math' as math;

/// Coordinates and zoom calculation for framing the user alongside nearby places.
class MapCoord {
  const MapCoord(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}

class MapDiscoveryCamera {
  static const double defaultDiscoveryZoom = 13.2;
  static const double maxDiscoveryZoom = 13.5;
  static const double minDiscoveryZoom = 11.2;
  static const double nearbyRadiusMeters = 12000.0;

  /// Returns the user's coordinate followed by up to [maxPlaces] nearest places
  /// within [maxDistanceMeters], so discovery zoom frames nearby services.
  static List<MapCoord> selectNearbyTargets({
    required double userLat,
    required double userLng,
    required List<Map<String, dynamic>> places,
    int maxPlaces = 3,
    double maxDistanceMeters = nearbyRadiusMeters,
  }) {
    final candidates = <({MapCoord coord, double distance})>[];
    for (final place in places) {
      final lat = (place['latitude'] as num?)?.toDouble();
      final lng = (place['longitude'] as num?)?.toDouble();
      if (lat == null || lng == null) continue;

      final distance = haversineMeters(userLat, userLng, lat, lng);
      if (distance <= maxDistanceMeters) {
        candidates.add((coord: MapCoord(lat, lng), distance: distance));
      }
    }

    candidates.sort((a, b) => a.distance.compareTo(b.distance));

    return [
      MapCoord(userLat, userLng),
      ...candidates.take(maxPlaces).map((entry) => entry.coord),
    ];
  }

  /// Keeps discovery camera zoom wide enough to show surrounding places
  /// while never zooming out beyond [minDiscoveryZoom].
  static double clampDiscoveryZoom(double? computedZoom) {
    if (computedZoom == null || computedZoom.isNaN) {
      return defaultDiscoveryZoom;
    }
    return computedZoom.clamp(minDiscoveryZoom, maxDiscoveryZoom);
  }

  static double haversineMeters(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadiusMeters = 6371000.0;
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusMeters * c;
  }

  static double _toRadians(double degrees) => degrees * (math.pi / 180.0);
}
