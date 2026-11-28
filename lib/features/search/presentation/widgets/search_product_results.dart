import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/product_card.dart';
import 'package:roadik/core/widgets/product_card_shimmer.dart';
import 'package:roadik/features/home/presentation/cubit/home_state.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit.dart';

class SearchProductResults extends StatelessWidget {
  const SearchProductResults({
    required this.scrollController,
    required this.isSearching,
    super.key,
  });

  final ScrollController scrollController;
  final bool isSearching;

  @override
  Widget build(BuildContext context) => BlocBuilder<HomeCubit, HomeState>(
    builder: (context, state) {
      final isFiltered =
          isSearching || state.filters.hasAnyFilterExcludingSearch;
      if (!isFiltered && state.categoryProducts.isEmpty && !state.isLoading) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                CupertinoIcons.search,
                size: 80.r,
                color: Colors.grey.shade200,
              ),
              AppSizes.h(16),
              Text(
                AppStringsCatalog06.searchPlaceholder.tr(context),
                style: context.text.titleMedium?.copyWith(
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      }

      if (state.isLoading && state.categoryProducts.isEmpty) {
        return GridView.builder(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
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
              Icon(
                CupertinoIcons.archivebox,
                size: 80.r,
                color: Colors.grey.shade200,
              ),
              AppSizes.h(16),
              Text(
                AppStringsCatalog05.noSearchResults.tr(context),
                style: context.text.titleMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        );
      }

      return GridView.builder(
        controller: scrollController,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.75,
        ),
        itemCount: state.categoryProducts.length,
        itemBuilder: (context, index) => ProductCard(
          product: state.categoryProducts[index],
          margin: EdgeInsets.zero,
        ),
      );
    },
  );
}
