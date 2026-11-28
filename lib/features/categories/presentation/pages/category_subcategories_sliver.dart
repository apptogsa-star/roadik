import 'category_sliver_dependencies.dart';

class CategorySubcategoriesSliver extends StatelessWidget {
  const CategorySubcategoriesSliver({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return
    // â”€â”€â”€ Sub Categories (Children) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (prev, curr) =>
          prev.selectedCategory != curr.selectedCategory ||
          prev.isLoadingCategories != curr.isLoadingCategories ||
          prev.filters.category != curr.filters.category,
      builder: (context, state) {
        if (state.selectedCategory == null ||
            state.selectedCategory!.subCategories.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }
        return SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(top: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.horizontalPadding,
                  ),
                  child: Text(
                    AppStringsCatalog05.subCategories.tr(context),
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 12.sp,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 34,
                  child: ListView.separated(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.horizontalPadding,
                    ),
                    scrollDirection: Axis.horizontal,
                    itemCount: state.selectedCategory!.subCategories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final sub = state.selectedCategory!.subCategories[index];
                      final isSelected = state.filters.category == sub.slug;

                      return GestureDetector(
                        onTap: () {
                          context.read<HomeCubit>().updateCategoryFilter(
                            isSelected
                                ? state.selectedCategory?.slug ?? ''
                                : sub.slug,
                          );
                        },
                        child: CategoryFilterChip(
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
    );
  }
}
