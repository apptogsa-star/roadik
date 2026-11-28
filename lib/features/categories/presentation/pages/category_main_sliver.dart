import 'category_sliver_dependencies.dart';

class CategoryMainSliver extends StatelessWidget {
  const CategoryMainSliver({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return
    // â”€â”€â”€ Main Categories â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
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
                  padding: EdgeInsets.symmetric(
                    horizontal: context.horizontalPadding,
                  ),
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
                          context.read<HomeCubit>().getCategoryDetails(
                            category!.slug,
                          );
                        }
                      },
                      child: CategoryFilterChip(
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
            ],
          );
        },
      ),
    );
  }
}
