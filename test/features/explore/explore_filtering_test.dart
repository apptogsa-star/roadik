import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/features/explore/domain/explore_filtering.dart';

void main() {
  group('matchesVehicleFilters', () {
    const reel = {
      'make': 'hyundai',
      'model': 'elantra',
      'year': '2020',
      'generation': 'ad',
      'trim': 'premium',
    };

    test('matches the selected vehicle cascade', () {
      expect(
        matchesVehicleFilters(
          reel,
          make: 'hyundai',
          model: 'elantra',
          year: '2020',
          generation: 'ad',
          trim: 'premium',
        ),
        isTrue,
      );
    });

    test('rejects a reel with a different selected year', () {
      expect(
        matchesVehicleFilters(reel, make: 'hyundai', year: '2021'),
        isFalse,
      );
    });
  });

  test('map filters match governorate, area, category and search together', () {
    const place = {
      'name': 'ورشة مدينة نصر',
      'category': 'ورشة ميكانيكا',
      'city': 'القاهرة',
      'address': 'شارع عباس العقاد، مدينة نصر',
    };

    expect(
      matchesMapPlaceFilters(
        place,
        governorate: 'القاهرة',
        area: 'مدينة نصر',
        category: 'الصيانة والإصلاح',
        searchQuery: 'عباس',
      ),
      isTrue,
    );
    expect(matchesMapPlaceFilters(place, governorate: 'الإسكندرية'), isFalse);
  });
}
