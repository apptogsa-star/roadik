import 'package:roadik/core/theme/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:roadik/core/utils/app_assets.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/widgets/custom_text_field.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/widgets/product_grid_shimmer.dart';
import 'package:roadik/core/widgets/product_card_shimmer.dart';
import 'package:roadik/features/products/presentation/widgets/category_products_grid.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/debouncer.dart';
import 'package:roadik/features/products/data/models/product_filters_model.dart';

import 'package:roadik/features/home/presentation/cubit/home_cubit.dart';
import 'package:roadik/features/home/presentation/cubit/home_state.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> with AutomaticKeepAliveClientMixin {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _debouncer = Debouncer(milliseconds: 600);

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cubit = context.read<HomeCubit>();
      if (cubit.state.categories.isEmpty) {
        cubit.loadCategories();
      }
      
      final selectedIndex = cubit.state.selectedCategoryIndex;
      if (selectedIndex > 0 && selectedIndex - 1 < cubit.state.categories.length) {
        final category = cubit.state.categories[selectedIndex - 1];
        cubit.getCategoryDetails(category.slug);
      }

      if (cubit.state.productFiltersOptions == null) {
        cubit.loadProductFilters(category: cubit.state.filters.category);
      }

      cubit.getProducts(isRefresh: true);
    });

    _scrollController.addListener(_onLoading);
  }

  void _onLoading() {
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (maxScroll - currentScroll <= 200) {
      context.read<HomeCubit>().getProducts(isLoadMore: true);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: MainAppbar(
        appBarHeight: 65.h,
        title: AppStrings.productsTitle.tr(context),
        showBottomBorder: true,
      ),
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // ─── Main Categories ──────────────────────
          SliverToBoxAdapter(
            child: BlocBuilder<HomeCubit, HomeState>(
              buildWhen: (prev, curr) =>
                  prev.categories != curr.categories ||
                  prev.selectedCategoryIndex != curr.selectedCategoryIndex,
              builder: (context, state) {
                return Column(
                  children: [
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        padding: EdgeInsets.symmetric(horizontal: context.horizontalPadding),
                        scrollDirection: Axis.horizontal,
                        itemCount: state.categories.length + 1,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final isAll = index == 0;
                          final category = isAll ? null : state.categories[index - 1];
                          final isSelected = state.selectedCategoryIndex == index;

                          return GestureDetector(
                            onTap: () {
                              context.read<HomeCubit>().selectCategory(index);
                              if (!isAll) {
                                context.read<HomeCubit>().getCategoryDetails(category!.slug);
                              }
                            },
                            child: _buildChip(
                              label: isAll ? AppStrings.all.tr(context) : category!.name,
                              isSelected: isSelected,
                              theme: theme,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          // ─── Sub Categories (Children) ──────────────────────
          BlocBuilder<HomeCubit, HomeState>(
            buildWhen: (prev, curr) => 
                prev.selectedCategory != curr.selectedCategory || 
                prev.isLoadingCategories != curr.isLoadingCategories ||
                prev.filters.category != curr.filters.category,
            builder: (context, state) {
              if (state.selectedCategory == null || state.selectedCategory!.subCategories.isEmpty) {
                return const SliverToBoxAdapter(child: SizedBox.shrink());
              }
              return SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(top: 12.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: context.horizontalPadding),
                        child: Text(
                          AppStrings.subCategories.tr(context),
                          style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 12.sp),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 34,
                        child: ListView.separated(
                          padding: EdgeInsets.symmetric(horizontal: context.horizontalPadding),
                          scrollDirection: Axis.horizontal,
                          itemCount: state.selectedCategory!.subCategories.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final sub = state.selectedCategory!.subCategories[index];
                            final isSelected = state.filters.category == sub.slug;
                            
                            return GestureDetector(
                              onTap: () {
                                context.read<HomeCubit>().updateCategoryFilter(isSelected ? state.selectedCategory?.slug ?? '' : sub.slug);
                              },
                              child: _buildChip(
                                label: sub.name,
                                isSelected: isSelected,
                                theme: theme,
                                isSmall: true,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // ─── Brands ──────────────────────
          SliverToBoxAdapter(
            child: BlocBuilder<HomeCubit, HomeState>(
              buildWhen: (prev, curr) =>
                  prev.productFiltersOptions?.brands != curr.productFiltersOptions?.brands ||
                  prev.filters.brand != curr.filters.brand,
              builder: (context, state) {
                final brands = state.productFiltersOptions?.brands ?? [];
                if (brands.isEmpty) return const SizedBox.shrink();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: context.horizontalPadding),
                      child: Text(
                        AppStrings.brands.tr(context),
                        style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 12.sp),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        padding: EdgeInsets.symmetric(horizontal: context.horizontalPadding),
                        scrollDirection: Axis.horizontal,
                        itemCount: brands.length + 1,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final isAll = index == 0;
                          final brand = isAll ? null : brands[index - 1];
                          final isSelected = isAll 
                              ? state.filters.brand.isEmpty 
                              : state.filters.brand == brand!.slug;

                          return GestureDetector(
                            onTap: () {
                              context.read<HomeCubit>().updateBrandFilter(isAll ? '' : brand!.slug);
                            },
                            child: _buildChip(
                              label: isAll ? AppStrings.all.tr(context) : brand!.name,
                              isSelected: isSelected,
                              theme: theme,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          // ─── Search & Sort Bar ────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: context.horizontalPadding, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: SizedBox(
                      height: 40.h,
                      child: CustomTextField(
                        controller: _searchController,
                        fontSize: 12.sp,
                        hintFontSize: 11.sp,
                        hintText: AppStrings.searchProductHint.tr(context),
                        prefixIcon: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: SvgPicture.asset(AppAssets.searchLogo, color: Theme.of(context).hintColor),
                        ),
                        onChange: (val) {
                          _debouncer.run(() {
                            context.read<HomeCubit>().updateSearchQuery(val);
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 4,
                    child: BlocBuilder<HomeCubit, HomeState>(
                      buildWhen: (prev, curr) => prev.filters.sort != curr.filters.sort || prev.productFiltersOptions?.sortOptions != curr.productFiltersOptions?.sortOptions,
                      builder: (context, state) {
                        final sortOptions = state.productFiltersOptions?.sortOptions ?? [];
                        final currentSort = state.filters.sort.isEmpty ? 'default' : state.filters.sort;

                        final currentSortLabel = currentSort == 'default' 
                            ? AppStrings.sortBy.tr(context) 
                            : (sortOptions.firstWhere((e) => e.key == currentSort, orElse: () => SortOption(key: '', label: '')).label.isNotEmpty 
                                ? sortOptions.firstWhere((e) => e.key == currentSort).label 
                                : (currentSort == 'price_asc' ? AppStrings.priceLowToHigh.tr(context) : currentSort == 'price_desc' ? AppStrings.priceHighToLow.tr(context) : currentSort == 'newest' ? AppStrings.newest.tr(context) : AppStrings.sortBy.tr(context)));
                        
                        return Theme(
                          data: Theme.of(context).copyWith(
                            hoverColor: Colors.transparent,
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                          ),
                          child: PopupMenuButton<String>(
                            position: PopupMenuPosition.under,
                            offset: const Offset(0, 4),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            onSelected: (newValue) {
                              context.read<HomeCubit>().updateSortFilter(newValue == 'default' ? '' : newValue);
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'default',
                                child: Text(AppStrings.sortBy.tr(context), style: context.text.bodySmall?.copyWith(color: Colors.grey.shade600)),
                              ),
                              if (sortOptions.isNotEmpty)
                                ...sortOptions.where((opt) => opt.key != 'default').map((opt) => PopupMenuItem(
                                      value: opt.key,
                                      child: Text(opt.label, 
                                        style: context.text.bodySmall?.copyWith(
                                          color: currentSort == opt.key ? AppColors.primary : null,
                                          fontWeight: currentSort == opt.key ? FontWeight.bold : FontWeight.normal,
                                        )),
                                    ))
                              else ...[
                                PopupMenuItem(value: 'price_asc', child: Text(AppStrings.lowestPrice.tr(context), style: context.text.bodySmall)),
                                PopupMenuItem(value: 'price_desc', child: Text(AppStrings.highestPrice.tr(context), style: context.text.bodySmall)),
                                PopupMenuItem(value: 'newest', child: Text(AppStrings.newest.tr(context), style: context.text.bodySmall)),
                              ]
                            ],
                            child: Container(
                              height: 40.h,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: theme.cardColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: theme.dividerColor),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      currentSortLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.text.bodySmall?.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 11.sp),
                                    ),
                                  ),
                                  Icon(Icons.keyboard_arrow_down, color: AppColors.primary, size: 18),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ─── Results Info ──────────────────────────
          BlocBuilder<HomeCubit, HomeState>(
            buildWhen: (prev, curr) => prev.filters.search != curr.filters.search,
            builder: (context, state) {
              if (state.filters.search.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());
              return SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: context.horizontalPadding, vertical: 8),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    '${AppStrings.resultsFor.tr(context)} ${state.filters.search}',
                    style: context.text.titleMedium?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              );
            },
          ),

          // ─── Products Grid ──────────────────────────
          BlocBuilder<HomeCubit, HomeState>(
            buildWhen: (prev, curr) =>
                prev.categoryProducts != curr.categoryProducts ||
                prev.isLoading != curr.isLoading,
            builder: (context, state) {
              if (state.categoryProducts.isEmpty) {
                if (state.isLoading) {
                  return const SliverFillRemaining(
                    child: ProductGridShimmer(itemCount: 6),
                  );
                } else {
                  return SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shopping_basket_outlined, size: 70.r, color: Colors.grey.shade300),
                          const SizedBox(height: 16),
                          Text(
                            AppStrings.noSearchResults.tr(context),
                            style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey.shade500, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppStrings.tryOtherFilters.tr(context),
                            style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey.shade400),
                          ),
                        ],
                      ),
                    ),
                  );
                }
              }
              return CategoryProductsGrid(
                products: state.categoryProducts,
              );
            },
          ),

          // ─── Pagination Loader ────────────────────────
          BlocBuilder<HomeCubit, HomeState>(
            buildWhen: (prev, curr) => prev.isLoading != curr.isLoading || prev.page != curr.page,
            builder: (context, state) {
              if (state.isLoading && state.page > 1) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: SizedBox(
                      height: 200.h,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: 2,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, __) => ProductCardShimmer(width: 165.w),
                      ),
                    ),
                  ),
                );
              }
              return const SliverToBoxAdapter(child: SizedBox(height: 50));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildChip({required String label, required bool isSelected, required ThemeData theme, bool isSmall = false}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isSmall ? 10 : 14, vertical: 5),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : theme.cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isSelected ? AppColors.primary : theme.dividerColor,
        ),
      ),
      child: Center(
        child: Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            color: isSelected ? Colors.white : Colors.grey.shade700,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: isSmall ? 10.sp : 12.sp,
          ),
        ),
      ),
    );
  }
}
