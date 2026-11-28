import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit_filters.dart';
import 'package:roadik/features/home/presentation/cubit/home_state.dart';
import 'package:roadik/features/search/presentation/widgets/search_filter_chip.dart';

class SearchFilterRows extends StatelessWidget {
  const SearchFilterRows({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Filter Rows
    return BlocBuilder<HomeCubit, HomeState>(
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
                        context.read<HomeCubit>().updateCategoryFilter(
                          isAll ? '' : category!.slug,
                        );
                      },
                      child: SearchFilterChip(
                        label: isAll
                            ? AppStringsCatalog01.all.tr(context)
                            : category!.name,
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
                          context.read<HomeCubit>().updateBrandFilter(
                            isAll ? '' : brand!.slug,
                          );
                        },
                        child: SearchFilterChip(
                          label: isAll
                              ? AppStringsCatalog06.allBrands.tr(context)
                              : brand!.name,
                          isSelected: isSelected,
                          theme: theme,
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
