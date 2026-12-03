import 'package:equatable/equatable.dart';
import 'package:roadik/features/home/data/models/banners_model.dart';
import 'package:roadik/features/categories/domain/entities/category.dart';
import 'package:roadik/features/products/data/models/product_model.dart';
import 'package:roadik/features/products/data/models/products_response_model.dart';
import 'package:roadik/features/products/domain/entities/product_filters.dart';
import 'package:roadik/features/stores/data/models/store_model.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';

class HomeState extends Equatable {
  final List<Category> categories;
  final List<Category> flatCategories;
  final int selectedCategoryIndex;
  final BannerResponseModel banners;
  final List<PromotionBannerModel> promotionBanners;
  final bool isLoadingCategories;
  final Filters filters;

  final List<HomeProduct> featuredProducts;
  final List<HomeProduct> categoryProducts;
  final List<Store> categoryStores;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final DateTime? timestamp;
  final ProductFilterMeta? filterMeta;
  final HomePayload? homePayload;
  final String? homeError;
  final Category? selectedCategory;
  final ProductFilters? productFiltersOptions;

  const HomeState({
    required this.categories,
    this.flatCategories = const [],
    required this.selectedCategoryIndex,
    required this.isLoadingCategories,
    required this.filters,
    required this.banners,
    required this.promotionBanners,

    required this.featuredProducts,
    required this.categoryProducts,
    required this.categoryStores,
    required this.page,
    required this.hasMore,
    required this.isLoading,
    this.timestamp,
    this.filterMeta,
    this.homePayload,
    this.homeError,
    this.selectedCategory,
    this.productFiltersOptions,
  });

  factory HomeState.initial() {
    return const HomeState(
      categories: [],
      flatCategories: [],
      selectedCategoryIndex: 0,
      banners: BannerResponseModel(data: []),
      promotionBanners: [],
      isLoadingCategories: false,
      filters: Filters(),

      featuredProducts: [],
      categoryProducts: [],
      categoryStores: [],
      page: 1,
      hasMore: true,
      isLoading: false,
      timestamp: null,
      filterMeta: null,
      homePayload: null,
      homeError: null,
      selectedCategory: null,
      productFiltersOptions: null,
    );
  }

  HomeState copyWith({
    List<Category>? categories,
    List<Category>? flatCategories,
    int? selectedCategoryIndex,
    bool? isLoadingCategories,
    Filters? filters,
    BannerResponseModel? banners,
    List<PromotionBannerModel>? promotionBanners,

    List<HomeProduct>? featuredProducts,
    List<HomeProduct>? categoryProducts,
    List<Store>? categoryStores,
    int? page,
    bool? hasMore,
    bool? isLoading,
    DateTime? timestamp,
    ProductFilterMeta? filterMeta,
    HomePayload? homePayload,
    bool clearHomePayload = false,
    String? homeError,
    bool clearHomeError = false,
    Category? selectedCategory,
    ProductFilters? productFiltersOptions,
    bool clearSelectedCategory = false,
  }) {
    return HomeState(
      categories: categories ?? this.categories,
      flatCategories: flatCategories ?? this.flatCategories,
      selectedCategoryIndex:
          selectedCategoryIndex ?? this.selectedCategoryIndex,
      isLoadingCategories: isLoadingCategories ?? this.isLoadingCategories,
      filters: filters ?? this.filters,
      banners: banners ?? this.banners,
      promotionBanners: promotionBanners ?? this.promotionBanners,

      page: page ?? this.page,
      featuredProducts: featuredProducts ?? this.featuredProducts,
      categoryProducts: categoryProducts ?? this.categoryProducts,
      categoryStores: categoryStores ?? this.categoryStores,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      timestamp: timestamp ?? this.timestamp,
      filterMeta: filterMeta ?? this.filterMeta,
      homePayload: clearHomePayload ? null : (homePayload ?? this.homePayload),
      homeError: clearHomeError ? null : (homeError ?? this.homeError),
      selectedCategory: clearSelectedCategory
          ? null
          : (selectedCategory ?? this.selectedCategory),
      productFiltersOptions:
          productFiltersOptions ?? this.productFiltersOptions,
    );
  }

  @override
  List<Object> get props => [
    categories,
    flatCategories,
    selectedCategoryIndex,
    isLoadingCategories,
    filters,

    banners,
    promotionBanners,

    featuredProducts,
    categoryProducts,
    categoryStores,
    page,
    hasMore,
    isLoading,
    timestamp ?? '',
    filterMeta ?? '',
    homePayload ?? '',
    homeError ?? '',
    selectedCategory ?? '',
    productFiltersOptions ?? '',
  ];
}

class Filters {
  final String search;
  final String category;
  final String sort;
  final String brand;
  final String? lat;
  final String? lng;
  final String? minPrice;
  final String? maxPrice;
  final String? isDiscounted;

  const Filters({
    this.search = '',
    this.category = '',
    this.sort = '',
    this.brand = '',
    this.lat,
    this.lng,
    this.minPrice,
    this.maxPrice,
    this.isDiscounted,
  });

  bool get hasAnyFilterExcludingSearch =>
      category.isNotEmpty ||
      sort.isNotEmpty ||
      brand.isNotEmpty ||
      (minPrice != null && minPrice!.isNotEmpty) ||
      (maxPrice != null && maxPrice!.isNotEmpty) ||
      (isDiscounted != null && isDiscounted!.isNotEmpty);

  Filters copyWith({
    String? search,
    String? category,
    String? sort,
    String? brand,
    String? lat,
    String? lng,
    String? minPrice,
    String? maxPrice,
    String? isDiscounted,
  }) {
    return Filters(
      search: search ?? this.search,
      category: category ?? this.category,
      sort: sort ?? this.sort,
      brand: brand ?? this.brand,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      isDiscounted: isDiscounted ?? this.isDiscounted,
    );
  }
}
