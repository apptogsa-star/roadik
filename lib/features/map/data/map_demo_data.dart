import 'map_demo_places_first.dart';
import 'map_demo_places_second.dart';

export 'map_demo_categories.dart' show roadikMapDemoCategories;

final roadikMapDemoPlaces = <Map<String, dynamic>>[
  ...roadikMapDemoPlacesFirst,
  ...roadikMapDemoPlacesSecond,
];
