import 'category_sliver_dependencies.dart';

class CategoryFiltersSliver extends StatelessWidget {
  const CategoryFiltersSliver({
    super.key,
    required this.searchController,
    required this.debouncer,
  });
  final TextEditingController searchController;
  final Debouncer debouncer;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return
    // أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬ Search & Sort Bar أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬أ¢â€‌â‚¬
    SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.horizontalPadding,
          vertical: 12,
        ),
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: SizedBox(
                height: 40.h,
                child: CustomTextField(
                  controller: searchController,
                  fontSize: 12.sp,
                  hintFontSize: 11.sp,
                  hintText: AppStringsCatalog05.searchProductHint.tr(context),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: SvgPicture.asset(
                      AppAssets.searchLogo,
                      colorFilter: ColorFilter.mode(
                        Theme.of(context).hintColor,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  onChange: (val) {
                    debouncer.run(() {
                      context.read<HomeCubit>().updateSearchQuery(val);
                    });
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 4,
              child: BlocBuilder<HomeCubit, HomeState>(
                buildWhen: (prev, curr) =>
                    prev.filters.sort != curr.filters.sort ||
                    prev.productFiltersOptions?.sortOptions !=
                        curr.productFiltersOptions?.sortOptions,
                builder: (context, state) {
                  final sortOptions =
                      state.productFiltersOptions?.sortOptions ?? [];
                  final currentSort = state.filters.sort.isEmpty
                      ? 'default'
                      : state.filters.sort;

                  final currentSortLabel = currentSort == 'default'
                      ? AppStringsCatalog05.sortBy.tr(context)
                      : (sortOptions
                                .firstWhere(
                                  (e) => e.key == currentSort,
                                  orElse: () => SortOption(key: '', label: ''),
                                )
                                .label
                                .isNotEmpty
                            ? sortOptions
                                  .firstWhere((e) => e.key == currentSort)
                                  .label
                            : (currentSort == 'price_asc'
                                  ? AppStringsCatalog05.priceLowToHigh.tr(
                                      context,
                                    )
                                  : currentSort == 'price_desc'
                                  ? AppStringsCatalog05.priceHighToLow.tr(
                                      context,
                                    )
                                  : currentSort == 'newest'
                                  ? AppStringsCatalog05.newest.tr(context)
                                  : AppStringsCatalog05.sortBy.tr(context)));

                  return Theme(
                    data: Theme.of(context).copyWith(
                      hoverColor: Colors.transparent,
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                    ),
                    child: PopupMenuButton<String>(
                      position: PopupMenuPosition.under,
                      offset: const Offset(0, 4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onSelected: (newValue) {
                        context.read<HomeCubit>().updateSortFilter(
                          newValue == 'default' ? '' : newValue,
                        );
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'default',
                          child: Text(
                            AppStringsCatalog05.sortBy.tr(context),
                            style: context.text.bodySmall?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                        if (sortOptions.isNotEmpty)
                          ...sortOptions
                              .where((opt) => opt.key != 'default')
                              .map(
                                (opt) => PopupMenuItem(
                                  value: opt.key,
                                  child: Text(
                                    opt.label,
                                    style: context.text.bodySmall?.copyWith(
                                      color: currentSort == opt.key
                                          ? AppColors.primary
                                          : null,
                                      fontWeight: currentSort == opt.key
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              )
                        else ...[
                          PopupMenuItem(
                            value: 'price_asc',
                            child: Text(
                              AppStringsCatalog06.lowestPrice.tr(context),
                              style: context.text.bodySmall,
                            ),
                          ),
                          PopupMenuItem(
                            value: 'price_desc',
                            child: Text(
                              AppStringsCatalog06.highestPrice.tr(context),
                              style: context.text.bodySmall,
                            ),
                          ),
                          PopupMenuItem(
                            value: 'newest',
                            child: Text(
                              AppStringsCatalog05.newest.tr(context),
                              style: context.text.bodySmall,
                            ),
                          ),
                        ],
                      ],
                      child: Container(
                        height: 40.h,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: theme.dividerColor),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                currentSortLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.text.bodySmall?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11.sp,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.keyboard_arrow_down,
                              color: AppColors.primary,
                              size: 18,
                            ),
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
    );
  }
}
