import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/features/map/domain/map_discovery_camera.dart';

void main() {
  group('MapDiscoveryCamera', () {
    test('selectNearbyTargets puts user first and picks nearest places within radius', () {
      const userLat = 30.0444;
      const userLng = 31.2357;

      final places = <Map<String, dynamic>>[
        {'id': 'far', 'latitude': 31.2001, 'longitude': 29.9187}, // ~180km away
        {'id': 'mid', 'latitude': 30.0626, 'longitude': 31.2497}, // ~2.4km away
        {'id': 'near', 'latitude': 30.0480, 'longitude': 31.2390}, // ~0.5km away
        {'id': 'third', 'latitude': 30.0800, 'longitude': 31.2900}, // ~6.5km away
        {'id': 'fourth', 'latitude': 30.1000, 'longitude': 31.3200}, // ~10.2km away
        {'id': 'invalid', 'latitude': null, 'longitude': 31.2357},
      ];

      final targets = MapDiscoveryCamera.selectNearbyTargets(
        userLat: userLat,
        userLng: userLng,
        places: places,
      );

      // User coordinate + up to 3 nearest valid places within 12km
      expect(targets.length, equals(4));
      expect(targets[0].latitude, equals(userLat));
      expect(targets[0].longitude, equals(userLng));
      expect(targets[1].latitude, equals(30.0480));
      expect(targets[2].latitude, equals(30.0626));
      expect(targets[3].latitude, equals(30.0800));
    });

    test('selectNearbyTargets returns only user coordinate when all places are outside radius', () {
      final targets = MapDiscoveryCamera.selectNearbyTargets(
        userLat: 30.0444,
        userLng: 31.2357,
        places: [
          {'id': 'alex', 'latitude': 31.2001, 'longitude': 29.9187},
        ],
      );

      expect(targets.length, equals(1));
      expect(targets.first.latitude, equals(30.0444));
    });

    test('clampDiscoveryZoom keeps zoom in neighborhood discovery band', () {
      expect(
        MapDiscoveryCamera.clampDiscoveryZoom(null),
        equals(MapDiscoveryCamera.defaultDiscoveryZoom),
      );
      expect(
        MapDiscoveryCamera.clampDiscoveryZoom(17.5),
        equals(MapDiscoveryCamera.maxDiscoveryZoom),
      );
      expect(
        MapDiscoveryCamera.clampDiscoveryZoom(8.0),
        equals(MapDiscoveryCamera.minDiscoveryZoom),
      );
      expect(MapDiscoveryCamera.clampDiscoveryZoom(12.6), equals(12.6));
    });
  });
}
