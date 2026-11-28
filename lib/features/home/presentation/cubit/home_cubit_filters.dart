import 'package:roadik/features/home/presentation/cubit/home_cubit.dart';
import 'package:roadik/features/home/presentation/cubit/home_filter_helper.dart';
import 'package:roadik/features/home/presentation/cubit/home_state.dart';

extension HomeCubitFilters on HomeCubit {
  void selectCategory(int index) {
    if (index == state.selectedCategoryIndex) return;
    emitFilterState(state.copyWith(selectedCategoryIndex: index));
    if (index == 0) {
      emitFilterState(state.copyWith(clearSelectedCategory: true));
      filtersQuery(category: '');
    } else if (index - 1 < state.categories.length) {
      final category = state.categories[index - 1];
      filtersQuery(category: category.slug);
    }
  }

  void updateSearchQuery(String query) {
    filtersQuery(searchBody: query);
  }

  void updateCategoryFilter(String categorySlug) {
    filtersQuery(category: categorySlug);
  }

  void updateSortFilter(String sort) {
    filtersQuery(filtration: sort);
  }

  void updateBrandFilter(String brandSlug) {
    filtersQuery(brand: brandSlug);
  }

  void updatePriceRange({String? minPrice, String? maxPrice}) {
    filtersQuery(minPrice: minPrice, maxPrice: maxPrice);
  }

  void updateDiscountFilter(String? isDiscounted) {
    filtersQuery(isDiscounted: isDiscounted);
  }

  void applyFilterSelection({
    required String sort,
    required String categorySlug,
    required String brandSlug,
  }) {
    filtersQuery(filtration: sort, category: categorySlug, brand: brandSlug);
  }

  void filtersQuery({
    String? searchBody,
    String? category,
    String? filtration,
    String? brand,
    String? minPrice,
    String? maxPrice,
    String? isDiscounted,
  }) async {
    if (isClosed) return;

    var updatedFilters = HomeFilterHelper.buildUpdatedFilters(
      state.filters,
      searchBody: searchBody,
      category: category,
      filtration: filtration,
      brand: brand,
      minPrice: minPrice,
      maxPrice: maxPrice,
      isDiscounted: isDiscounted,
    );

    if (HomeFilterHelper.requiresNearestLocation(updatedFilters)) {
      if (!isClosed) {
        emitFilterState(
          state.copyWith(
            isLoading: true,
            filters: updatedFilters,
            page: 1,
            hasMore: true,
            timestamp: DateTime.now(),
          ),
        );
      }

      try {
        final position = await locationService.getCurrentLocation();
        if (isClosed) return;

        if (position != null) {
          updatedFilters = HomeFilterHelper.withCoordinates(
            updatedFilters,
            latitude: position.latitude,
            longitude: position.longitude,
          );

          if (!isClosed) {
            emitFilterState(
              state.copyWith(
                filters: updatedFilters,
                timestamp: DateTime.now(),
              ),
            );
          }
        }

        await getProducts(isRefresh: true);
      } catch (e) {
        if (!isClosed) {
          emitFilterState(
            state.copyWith(isLoading: false, timestamp: DateTime.now()),
          );
        }
      }
    } else {
      updatedFilters = HomeFilterHelper.clearCoordinates(updatedFilters);

      if (!isClosed) {
        emitFilterState(
          state.copyWith(
            filters: updatedFilters,
            page: 1,
            hasMore: true,
            timestamp: DateTime.now(),
          ),
        );
      }

      await getProducts(isRefresh: true);
    }
  }

  void resetFilters() {
    emitFilterState(
      state.copyWith(
        filters: const Filters(),
        selectedCategoryIndex: 0,
        timestamp: DateTime.now(),
      ),
    );
    getProducts(isRefresh: true);
  }
}
