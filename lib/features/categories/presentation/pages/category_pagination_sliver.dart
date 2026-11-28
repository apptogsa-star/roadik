import 'category_sliver_dependencies.dart';

class CategoryPaginationSliver extends StatelessWidget {
  const CategoryPaginationSliver({super.key});
  @override
  Widget build(BuildContext context) {
    return
    // â”€â”€â”€ Pagination Loader â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (prev, curr) =>
          prev.isLoading != curr.isLoading || prev.page != curr.page,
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
    );
  }
}
