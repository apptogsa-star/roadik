import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/features/map/data/map_filter_locations_asset.dart';
import 'package:roadik/features/map/domain/entities/map_branch_filters.dart';
import 'package:roadik/features/map/domain/map_category_filter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('reset omits all optional filters and nearby coordinates', () {
    expect(const MapBranchFilters().toQueryParameters(), isEmpty);
  });
  test(
    'coordinates allow distance calculation without a radius restriction',
    () {
      expect(
        const MapBranchFilters(latitude: 0, longitude: 0).toQueryParameters(),
        {'lat': 0.0, 'lng': 0.0},
      );
    },
  );
  test('nearby requires a valid coordinate pair', () {
    for (final filters in [
      const MapBranchFilters(onlyNear: true),
      const MapBranchFilters(latitude: 30),
      const MapBranchFilters(latitude: 91, longitude: 31),
      const MapBranchFilters(latitude: 30, longitude: double.nan),
    ]) {
      expect(filters.toQueryParameters, throwsArgumentError);
    }
  });
  test('radius follows the mobile slider limits', () {
    expect(
      const MapBranchFilters(
        latitude: 30,
        longitude: 31,
        onlyNear: true,
        radiusKm: 100,
      ).toQueryParameters()['radius_km'],
      50,
    );
  });
  test('shortcuts resolve to API slugs and all clears the category', () {
    expect(MapCategoryFilter.slug('الكل'), isNull);
    expect(MapCategoryFilter.slug('user'), isNull);
    expect(MapCategoryFilter.slug('الصيانة والإصلاح'), 'maintenance-repair');
    expect(MapCategoryFilter.slug('معرض سيارات'), 'car-dealership');
    expect(
      MapCategoryFilter.slug(
        'العناية والتجميل',
        popularType: 'مركز تلميع وبوليش',
      ),
      'polish-cleaning',
    );
    expect(
      MapCategoryFilter.slug('new-server-category'),
      'new-server-category',
    );
  });
  test(
    'local location snapshot resolves actual city slugs and governorates',
    () async {
      final catalog = await MapFilterLocationsAsset.load();
      expect(catalog.regions.length, 27);
      expect(catalog.citySlug('القاهرة', 'مدينة نصر'), 'nasr-city');
      expect(catalog.citySlug('القاهرة', 'nasr-city'), 'nasr-city');
      expect(catalog.citySlug('الجيزة', 'مدينة نصر'), isNull);
      expect(catalog.citySlug('القاهرة', 'كل المناطق'), isNull);
      expect(catalog.matchesRegion('القاهرة', {'city': 'Cairo'}), isTrue);
      expect(catalog.matchesRegion('الإسكندرية', {'city': 'Cairo'}), isFalse);
    },
  );
}
