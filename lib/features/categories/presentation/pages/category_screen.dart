import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/widgets/main_appbar.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/debouncer.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit.dart';

import 'category_main_sliver.dart';
import 'category_subcategories_sliver.dart';
import 'category_brands_sliver.dart';
import 'category_filters_sliver.dart';
import 'category_results_sliver.dart';
import 'category_products_sliver.dart';
import 'category_pagination_sliver.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen>
    with AutomaticKeepAliveClientMixin {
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
      if (selectedIndex > 0 &&
          selectedIndex - 1 < cubit.state.categories.length) {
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
        title: AppStringsCatalog05.productsTitle.tr(context),
        showBottomBorder: true,
      ),
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          const CategoryMainSliver(),
          const CategorySubcategoriesSliver(),
          const CategoryBrandsSliver(),
          CategoryFiltersSliver(
            searchController: _searchController,
            debouncer: _debouncer,
          ),
          const CategoryResultsSliver(),
          const CategoryProductsSliver(),
          const CategoryPaginationSliver(),
        ],
      ),
    );
  }
}
