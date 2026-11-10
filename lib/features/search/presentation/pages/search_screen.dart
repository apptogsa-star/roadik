import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit.dart';
import 'package:roadik/features/home/presentation/cubit/home_state.dart';
import 'package:roadik/core/widgets/product_card.dart';
import 'package:roadik/core/widgets/product_card_shimmer.dart';
import 'package:roadik/core/utils/debouncer.dart';
import 'package:roadik/features/products/data/models/product_filters_model.dart';
import '../../../../core/utils/app_sizes.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final Debouncer _debouncer = Debouncer(milliseconds: 600);
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    
    final cubit = context.read<HomeCubit>();
    if (cubit.state.productFiltersOptions == null) {
      cubit.loadProductFilters();
    }

    final currentSearch = cubit.state.filters.search;
    if (currentSearch.isNotEmpty) {
      _searchController.text = currentSearch;
      _isSearching = true;
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      context.read<HomeCubit>().getProducts(isLoadMore: true);
    }
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();
    setState(() {
      _isSearching = query.isNotEmpty || context.read<HomeCubit>().state.filters.hasAnyFilterExcludingSearch;
    });

    _debouncer.run(() {
      context.read<HomeCubit>().updateSearchQuery(query);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debouncer.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          context.read<HomeCubit>().updateSearchQuery('');
        }
      },
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          titleSpacing: 0,
          title: Padding(
            padding: EdgeInsets.only(right: 8.w, left: 16.w),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Hero(
                    tag: 'search_bar',
                    child: Material(
                      color: Colors.transparent,
                      child: Container(
                        height: 36.h,
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: TextField(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          onChanged: (val) => _onSearchChanged(),
                          style: context.text.bodyMedium?.copyWith(fontSize: 12.sp),
                          decoration: InputDecoration(
                            hintText: AppStrings.searchProducts.tr(context),
                            hintStyle: context.text.bodyMedium?.copyWith(
                              color: Colors.grey.shade400,
                              fontSize: 11.sp,
                            ),
                            prefixIcon: Icon(CupertinoIcons.search, color: Colors.grey.shade400, size: 18.r),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: Icon(Icons.clear, color: Colors.grey.shade400, size: 16.r),
                                    onPressed: () {
                                      _searchController.clear();
                                      _onSearchChanged();
                                    },
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                AppSizes.w(8),
                Expanded(
                  flex: 2,
                  child: BlocBuilder<HomeCubit, HomeState>(
                    buildWhen: (prev, curr) => prev.filters.sort != curr.filters.sort || prev.productFiltersOptions?.sortOptions != curr.productFiltersOptions?.sortOptions,
                    builder: (context, state) {
                      final sortOptions = state.productFiltersOptions?.sortOptions ?? [];
                      final currentSort = state.filters.sort.isEmpty ? 'default' : state.filters.sort;
                      
                      final currentSortLabel = currentSort == 'default' 
                          ? AppStrings.sortBy.tr(context) 
                          : (sortOptions.firstWhere((e) => e.key == currentSort, orElse: () => SortOption(key: '', label: '')).label);

                      return Theme(
                        data: Theme.of(context).copyWith(
                          hoverColor: Colors.transparent,
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                        ),
                        child: PopupMenuButton<String>(
                          position: PopupMenuPosition.under,
                          offset: Offset(0, 4.h),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                          onSelected: (newValue) {
                            context.read<HomeCubit>().updateSortFilter(newValue == 'default' ? '' : newValue);
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'default',
                              child: Text(AppStrings.sortBy.tr(context), style: context.text.bodySmall?.copyWith(color: Colors.grey.shade600)),
                            ),
                            ...sortOptions.where((opt) => opt.key != 'default').map((opt) => PopupMenuItem(
                                  value: opt.key,
                                  child: Text(opt.label, 
                                    style: context.text.bodySmall?.copyWith(
                                      color: currentSort == opt.key ? AppColors.primary : null,
                                      fontWeight: currentSort == opt.key ? FontWeight.bold : FontWeight.normal,
                                    )),
                                )),
                          ],
                          child: Container(
                            height: 34.h,
                            padding: EdgeInsets.symmetric(horizontal: 10.w),
                            decoration: BoxDecoration(
                              color: theme.cardColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    currentSortLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.text.bodySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10.sp),
                                  ),
                                ),
                                Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 14.r),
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
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filter Rows
            BlocBuilder<HomeCubit, HomeState>(
              builder: (context, state) {
                final options = state.productFiltersOptions;
                if (options == null) return const SizedBox.shrink();

                return Container(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Categories row
                      SizedBox(
                        height: 30.h,
                        child: ListView.separated(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          scrollDirection: Axis.horizontal,
                          itemCount: state.categories.length + 1,
                          separatorBuilder: (_, __) => AppSizes.w(6),
                          itemBuilder: (context, index) {
                            final isAll = index == 0;
                            final category = isAll ? null : state.categories[index - 1];
                            final isSelected = isAll 
                                ? state.filters.category.isEmpty 
                                : state.filters.category == category!.slug;

                            return GestureDetector(
                              onTap: () {
                                context.read<HomeCubit>().updateCategoryFilter(isAll ? '' : category!.slug);
                              },
                              child: _buildFilterChip(
                                label: isAll ? AppStrings.all.tr(context) : category!.name,
                                isSelected: isSelected,
                                theme: theme,
                              ),
                            );
                          },
                        ),
                      ),
                      AppSizes.h(6),
                      // Brands row
                      if (options.brands.isNotEmpty)
                        SizedBox(
                          height: 30.h,
                          child: ListView.separated(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            scrollDirection: Axis.horizontal,
                            itemCount: options.brands.length + 1,
                            separatorBuilder: (_, __) => AppSizes.w(6),
                            itemBuilder: (context, index) {
                              final isAll = index == 0;
                              final brand = isAll ? null : options.brands[index - 1];
                              final isSelected = isAll 
                                  ? state.filters.brand.isEmpty 
                                  : state.filters.brand == brand!.slug;

                              return GestureDetector(
                                onTap: () {
                                  context.read<HomeCubit>().updateBrandFilter(isAll ? '' : brand!.slug);
                                },
                                child: _buildFilterChip(
                                  label: isAll ? AppStrings.allBrands.tr(context) : brand!.name,
                                  isSelected: isSelected,
                                  theme: theme,
                                  isBrand: true,
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),

            Expanded(
              child: BlocBuilder<HomeCubit, HomeState>(
                builder: (context, state) {
                  final isFiltered = _isSearching || state.filters.hasAnyFilterExcludingSearch;

                  if (!isFiltered && state.categoryProducts.isEmpty && !state.isLoading) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(CupertinoIcons.search, size: 80.r, color: Colors.grey.shade200),
                          AppSizes.h(16),
                          Text(
                            AppStrings.searchPlaceholder.tr(context),
                            style: context.text.titleMedium?.copyWith(color: Colors.grey.shade500, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    );
                  }

                  if (state.isLoading && state.categoryProducts.isEmpty) {
                    return GridView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12.h,
                        crossAxisSpacing: 12.w,
                        childAspectRatio: 0.75,
                      ),
                      itemCount: 6,
                      itemBuilder: (context, index) => ProductCardShimmer(width: 165.w),
                    );
                  }
                  
                  if (state.categoryProducts.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(CupertinoIcons.archivebox, size: 80.r, color: Colors.grey.shade200),
                          AppSizes.h(16),
                          Text(
                            AppStrings.noSearchResults.tr(context),
                            style: context.text.titleMedium?.copyWith(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    );
                  }
                  
                  return GridView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12.h,
                      crossAxisSpacing: 12.w,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: state.categoryProducts.length,
                    itemBuilder: (context, index) {
                      final product = state.categoryProducts[index];
                      return ProductCard(
                        product: product,
                        margin: EdgeInsets.zero,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip({required String label, required bool isSelected, required ThemeData theme, bool isBrand = false}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 0),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : theme.cardColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: isSelected ? AppColors.primary : theme.dividerColor.withValues(alpha: 0.1)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : theme.textTheme.bodySmall?.color,
          fontSize: 10.sp,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}
