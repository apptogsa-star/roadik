import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/home/presentation/cubit/home_state.dart';

class HomeFilterHelper {
  static Filters buildUpdatedFilters(
    Filters current, {
    String? searchBody,
    String? category,
    String? filtration,
    String? brand,
    String? minPrice,
    String? maxPrice,
    String? isDiscounted,
  }) {
    return current.copyWith(
      search: searchBody,
      category: category,
      sort: filtration,
      brand: brand,
      minPrice: minPrice,
      maxPrice: maxPrice,
      isDiscounted: isDiscounted,
    );
  }

  static bool requiresNearestLocation(Filters filters) {
    return filters.sort == AppStringsCatalog01.nearest;
  }

  static Filters withCoordinates(
    Filters filters, {
    required double latitude,
    required double longitude,
  }) {
    return filters.copyWith(
      lat: latitude.toString(),
      lng: longitude.toString(),
    );
  }

  static Filters clearCoordinates(Filters filters) {
    if (filters.lat == null && filters.lng == null) {
      return filters;
    }

    return Filters(
      search: filters.search,
      category: filters.category,
      sort: filters.sort,
      brand: filters.brand,
      lat: null,
      lng: null,
      minPrice: filters.minPrice,
      maxPrice: filters.maxPrice,
      isDiscounted: filters.isDiscounted,
    );
  }
}
