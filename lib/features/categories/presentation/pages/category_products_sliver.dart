import 'category_sliver_dependencies.dart';

class CategoryProductsSliver extends StatelessWidget {
  const CategoryProductsSliver({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return
    // â”€â”€â”€ Products Grid â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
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
                    Icon(
                      Icons.shopping_basket_outlined,
                      size: 70.r,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppStringsCatalog05.noSearchResults.tr(context),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppStringsCatalog06.tryOtherFilters.tr(context),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
        }
        return CategoryProductsGrid(products: state.categoryProducts);
      },
    );
  }
}
