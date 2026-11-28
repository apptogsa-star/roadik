import 'category_sliver_dependencies.dart';

class CategoryResultsSliver extends StatelessWidget {
  const CategoryResultsSliver({super.key});
  @override
  Widget build(BuildContext context) {
    return
    // أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬ Results Info أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬
    BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (prev, curr) => prev.filters.search != curr.filters.search,
      builder: (context, state) {
        if (state.filters.search.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }
        return SliverPadding(
          padding: EdgeInsets.symmetric(
            horizontal: context.horizontalPadding,
            vertical: 8,
          ),
          sliver: SliverToBoxAdapter(
            child: Text(
              '${AppStringsCatalog05.resultsFor.tr(context)} ${state.filters.search}',
              style: context.text.titleMedium?.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
        );
      },
    );
  }
}
