import 'category_sliver_dependencies.dart';

class CategoryBrandsSliver extends StatelessWidget {
  const CategoryBrandsSliver({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return
    // â”€â”€â”€ Brands â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    SliverToBoxAdapter(
      child: BlocBuilder<HomeCubit, HomeState>(
        buildWhen: (prev, curr) =>
            prev.productFiltersOptions?.brands !=
                curr.productFiltersOptions?.brands ||
            prev.filters.brand != curr.filters.brand,
        builder: (context, state) {
          final brands = state.productFiltersOptions?.brands ?? [];
          if (brands.isEmpty) return const SizedBox.shrink();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.horizontalPadding,
                ),
                child: Text(
                  AppStringsCatalog06.brands.tr(context),
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.sp,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.horizontalPadding,
                  ),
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
                        context.read<HomeCubit>().updateBrandFilter(
                          isAll ? '' : brand!.slug,
                        );
                      },
                      child: CategoryFilterChip(
                        label: isAll
                            ? AppStringsCatalog01.all.tr(context)
                            : brand!.name,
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
    );
  }
}
