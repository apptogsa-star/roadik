import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:roadik/core/events/favorites_event_notifier.dart';
import 'package:roadik/core/constants/app_features.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';

import 'package:roadik/features/home/data/repositories/home_repository.dart';
import 'package:roadik/features/products/domain/repositories/product_repository.dart';
import 'package:roadik/features/categories/domain/repositories/category_repository.dart';
import 'package:roadik/core/errors/failures.dart';
import 'package:roadik/features/home/data/models/home_response_model.dart';
import 'package:roadik/features/home/data/models/banners_model.dart';
import 'home_filter_helper.dart';
import 'home_location_service.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final HomeRepository repository;
  final ProductRepository productRepository;
  final CategoryRepository categoryRepository;
  final HomeLocationService _locationService;

  HomeCubit({
    required this.repository,
    required this.productRepository,
    required this.categoryRepository,
    HomeLocationService? locationService,
  }) : _locationService = locationService ?? const HomeLocationService(),
       super(HomeState.initial());

  Future<void> initializeHome() async {
    final cachedPayload = AppBootstrapService.instance.homePayload;
    emit(state.copyWith(isLoadingCategories: true, homePayload: cachedPayload));

    final position = await _locationService.getLastKnownLocationIfAllowed();
    final results = await Future.wait([
      repository.getHomeData(
        lat: position?.latitude.toString(),
        lng: position?.longitude.toString(),
      ),
      productRepository.getProducts(page: 1, isLatest: 1),
    ]);

    final homeResult = results[0] as Either<Failure, HomeResponse>;
    final featuredResult = results[1] as Either<Failure, dynamic>;

    homeResult.fold(
      (failure) => emit(state.copyWith(isLoadingCategories: false)),
      (homeData) {
        emit(
          state.copyWith(
            categories: homeData.categories,
            banners: BannerResponseModel(data: homeData.banners),
            promotionBanners: homeData.promotionBanners,
            homePayload: homeData.payload,
            isLoadingCategories: false,
          ),
        );
      },
    );

    featuredResult.fold(
      (failure) => null,
      (productsResponse) => emit(
        state.copyWith(featuredProducts: productsResponse.pagination.data),
      ),
    );
  }

  Future<void> getProducts({
    bool isRefresh = false,
    bool isLoadMore = false,
  }) async {
    if ((state.isLoading && !isRefresh) || (isLoadMore && !state.hasMore)) {
      return;
    }
    final page = isLoadMore ? state.page + 1 : 1;

    emit(state.copyWith(isLoading: true));

    final result = await productRepository.getProducts(
      page: page,
      category: state.filters.category,
      search: state.filters.search,
      brand: state.filters.brand,
      minPrice: state.filters.minPrice,
      maxPrice: state.filters.maxPrice,
      isDiscounted: state.filters.isDiscounted,
      sort: state.filters.sort,
    );

    result.fold((failure) => emit(state.copyWith(isLoading: false)), (
      productsResponse,
    ) {
      final products = productsResponse.pagination.data;
      final updatedProducts = isLoadMore
          ? [...state.categoryProducts, ...products]
          : products;

      emit(
        state.copyWith(
          isLoading: false,
          categoryProducts: updatedProducts,
          filterMeta: productsResponse.filters,
          page: page,
          hasMore: products.isNotEmpty,
        ),
      );
    });
  }

  Future<void> loadCategories({bool flat = false}) async {
    emit(state.copyWith(isLoadingCategories: true));
    final result = await categoryRepository.getCategories(flat: flat);
    result.fold((failure) => emit(state.copyWith(isLoadingCategories: false)), (
      categories,
    ) {
      if (flat) {
        emit(
          state.copyWith(
            flatCategories: categories,
            isLoadingCategories: false,
          ),
        );
      } else {
        emit(
          state.copyWith(categories: categories, isLoadingCategories: false),
        );
      }
    });
  }

  Future<void> loadProductFilters({String? category}) async {
    final result = await productRepository.getProductFilters(
      category: category,
    );
    result.fold(
      (failure) => null, // Silently fail or log if needed
      (filters) {
        emit(state.copyWith(productFiltersOptions: filters));
      },
    );
  }

  Future<void> getCategoryDetails(String slug) async {
    if (slug.isEmpty) return;
    emit(
      state.copyWith(isLoadingCategories: true, clearSelectedCategory: true),
    );
    final result = await categoryRepository.getCategoryDetails(slug);
    result.fold(
      (failure) => emit(state.copyWith(isLoadingCategories: false)),
      (category) => emit(
        state.copyWith(selectedCategory: category, isLoadingCategories: false),
      ),
    );
  }

  Future<void> loadBanners() async {
    emit(state.copyWith(isLoadingCategories: true));
    final result = await repository.getBanners();
    result.fold(
      (failure) => emit(state.copyWith(isLoadingCategories: false)),
      (bannerResponse) => emit(
        state.copyWith(banners: bannerResponse, isLoadingCategories: false),
      ),
    );
  }

  void selectCategory(int index) {
    if (index == state.selectedCategoryIndex) return;
    emit(state.copyWith(selectedCategoryIndex: index));
    if (index == 0) {
      emit(state.copyWith(clearSelectedCategory: true));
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
        emit(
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
        final position = await _locationService.getCurrentLocation();
        if (isClosed) return;

        if (position != null) {
          updatedFilters = HomeFilterHelper.withCoordinates(
            updatedFilters,
            latitude: position.latitude,
            longitude: position.longitude,
          );

          if (!isClosed) {
            emit(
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
          emit(state.copyWith(isLoading: false, timestamp: DateTime.now()));
        }
      }
    } else {
      updatedFilters = HomeFilterHelper.clearCoordinates(updatedFilters);

      if (!isClosed) {
        emit(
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
    emit(
      state.copyWith(
        filters: const Filters(),
        selectedCategoryIndex: 0,
        timestamp: DateTime.now(),
      ),
    );
    getProducts(isRefresh: true);
  }

  Future<void> loadMore() async {
    await getProducts(isLoadMore: true);
  }

  Future<void> getStores({
    bool isRefresh = false,
    bool isLoadMore = false,
  }) async {
    if ((state.isLoading && !isRefresh) || (isLoadMore && !state.hasMore)) {
      return;
    }
    final page = isLoadMore ? state.page + 1 : 1;

    emit(state.copyWith(isLoading: true));

    final result = await repository.getHomeData(
      page: page,
      category: state.filters.category,
      search: state.filters.search,
      lat: state.filters.lat,
      lng: state.filters.lng,
      sort: state.filters.sort,
    );

    result.fold((failure) => emit(state.copyWith(isLoading: false)), (
      homeResponse,
    ) {
      final stores = homeResponse.featuredStores;
      final updatedStores = isLoadMore
          ? [...state.categoryStores, ...stores]
          : stores;

      emit(
        state.copyWith(
          isLoading: false,
          categoryStores: updatedStores,
          page: page,
          hasMore: stores.isNotEmpty,
        ),
      );
    });
  }

  Future<void> toggleProductFavorite(
    int productId,
    bool currentIsFavorite,
  ) async {
    final newExpectedStatus = !currentIsFavorite;
    updateProductFavoriteStatus(productId, newExpectedStatus);
    if (AppFeatures.favorites) {
      FavoritesEventNotifier.notify(productId, newExpectedStatus);
    }
  }

  void updateProductFavoriteStatus(int productId, bool isFavorite) {
    final updatedFeaturedProducts = state.featuredProducts.map((product) {
      if (product.id == productId) {
        return product.copyWith(isFavorite: isFavorite);
      }
      return product;
    }).toList();
    emit(state.copyWith(featuredProducts: updatedFeaturedProducts));
  }
}
