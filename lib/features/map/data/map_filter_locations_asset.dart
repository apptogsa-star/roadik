import 'dart:convert';
import 'package:flutter/services.dart';
import '../domain/entities/map_location_catalog.dart';

/// Local snapshot of the website's location dropdowns, not a mobile API.
class MapFilterLocationsAsset {
  static Future<MapLocationCatalog>? _cached;

  static Future<MapLocationCatalog> load() => _cached ??= _read();

  static Future<MapLocationCatalog> _read() async {
    final raw =
        jsonDecode(
              await rootBundle.loadString('assets/data/map_locations.json'),
            )
            as Map;
    return MapLocationCatalog([
      for (final region in raw['regions'] as List)
        MapLocationRegion(
          name: region['name'] as String,
          cities: [
            for (final city in region['cities'] as List)
              MapLocationCity(
                slug: city['slug'] as String,
                name: city['name'] as String,
              ),
          ],
        ),
    ]);
  }
}
