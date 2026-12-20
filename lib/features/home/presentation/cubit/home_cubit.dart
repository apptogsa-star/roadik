import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/core/events/favorites_event_notifier.dart';
import 'package:roadik/core/constants/app_features.dart';
import 'package:roadik/core/app_config/app_bootstrap_service.dart';

import 'package:roadik/features/home/data/repositories/home_repository.dart';
import 'package:roadik/features/products/domain/repositories/product_repository.dart';
import 'package:roadik/features/categories/domain/repositories/category_repository.dart';
import 'package:roadik/features/home/data/models/banners_model.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/features/reels/services/reel_thumbnail_service.dart';
import 'home_location_service.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final HomeRepository repository;
  final ProductRepository productRepository;
  final CategoryRepository categoryRepository;
  final HomeLocationService _locationService;

  String? _loadedLocaleCode;

  HomeLocationService get locationService => _locationService;
  String? get loadedLocaleCode => _loadedLocaleCode;

  void invalidateForLocaleChange() {
    _loadedLocaleCode = null;
    emit(
      state.copyWith(
        clearHomePayload: true,
        isLoadingCategories: true,
        clearHomeError: true,
      ),
    );
  }

  void emitFilterState(HomeState next) => emit(next);

  HomeCubit({
    required this.repository,
    required this.productRepository,
    required this.categoryRepository,
    HomeLocationService? locationService,
  }) : _locationService = locationService ?? const HomeLocationService(),
       super(HomeState.initial());

  void _prefetchHomeReels(HomePayload? payload) {
    if (payload == null || payload.sections.isEmpty) return;
    var locale = 'ar';
    try {
      locale = AppBootstrapService.instance.preferredLocaleCode;
    } catch (_) {}
    unawaited(
      ReelThumbnailService.instance.prefetchHomeReels(
        payload.sections,
        locale: locale,
      ),
    );
  }

  Future<void> initializeHome({bool requestLocationPermission = false}) async {
    final targetLocale = AppBootstrapService.instance.preferredLocaleCode;
    final localeChanged =
        _loadedLocaleCode != null && _loadedLocaleCode != targetLocale;
    final cachedPayload = localeChanged
        ? null
        : AppBootstrapService.instance.homePayload;
    emit(
      state.copyWith(
        isLoadingCategories: true,
        homePayload: cachedPayload,
        clearHomePayload: localeChanged || cachedPayload == null,
        clearHomeError: true,
      ),
    );
    _prefetchHomeReels(cachedPayload);

    final position = await _locationService.getHomeLocation(
      requestPermission: requestLocationPermission,
    );
    if (isClosed) return;
    final homeResult = await repository.getHomeData(
      lat: position?.latitude.toString(),
      lng: position?.longitude.toString(),
    );
    if (isClosed) return;

    homeResult.fold(
      (failure) => emit(
        state.copyWith(isLoadingCategories: false, homeError: failure.message),
      ),
      (homeData) {
        _loadedLocaleCode = targetLocale;
        emit(
          state.copyWith(
            categories: homeData.categories,
            banners: BannerResponseModel(data: homeData.banners),
            promotionBanners: homeData.promotionBanners,
            homePayload: homeData.payload,
            clearHomeError: true,
            isLoadingCategories: false,
          ),
        );
        _prefetchHomeReels(homeData.payload);
      },
    );

    // Only fetch fallback products if homePayload is empty or missing
    if (state.homePayload == null) {
      final featuredResult = await productRepository.getProducts(
        page: 1,
        isLatest: 1,
      );
      featuredResult.fold(
        (failure) => null,
        (productsResponse) => emit(
          state.copyWith(featuredProducts: productsResponse.pagination.data),
        ),
      );
    }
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
