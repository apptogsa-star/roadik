import 'package:roadik/core/widgets/custom_dropdown.dart';
import 'package:roadik/core/widgets/custom_dropdown_sheet.dart';
import 'category_sliver_dependencies.dart';

class CategoryFiltersSliver extends StatelessWidget {
  const CategoryFiltersSliver({
    super.key,
    required this.searchController,
    required this.debouncer,
  });
  final TextEditingController searchController;
  final Debouncer debouncer;

  Future<void> _openSortPicker(
    BuildContext context, {
    required String currentSort,
    required List<SortOption> sortOptions,
  }) async {
    final defaultSortOptions = [
      RoadikDropdownItem<String>(
        value: 'price_asc',
        label: AppStringsCatalog06.lowestPrice.tr(context),
      ),
      RoadikDropdownItem<String>(
        value: 'price_desc',
        label: AppStringsCatalog06.highestPrice.tr(context),
      ),
      RoadikDropdownItem<String>(
        value: 'newest',
        label: AppStringsCatalog05.newest.tr(context),
      ),
    ];

    final items = <RoadikDropdownItem<String>>[
      RoadikDropdownItem<String>(
        value: 'default',
        label: AppStringsCatalog05.sortBy.tr(context),
      ),
      if (sortOptions.isNotEmpty)
        for (final opt in sortOptions.where((opt) => opt.key != 'default'))
          RoadikDropdownItem<String>(value: opt.key, label: opt.label)
      else
        ...defaultSortOptions,
    ];

    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (sheetContext) => RoadikDropdownSheet<String>(
        title: AppStringsCatalog05.sortBy.tr(context),
        items: items,
        selectedValue: currentSort,
        isSearchable: false,
        maxHeightRatio: 0.68,
      ),
    );

    if (selected != null && context.mounted) {
      context.read<HomeCubit>().updateSortFilter(
        selected == 'default' ? '' : selected,
      );
    }
  }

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

                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _openSortPicker(
                      context,
                      currentSort: currentSort,
                      sortOptions: sortOptions,
                    ),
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
                            Icons.keyboard_arrow_down_rounded,
                            color: AppColors.primary,
                            size: 18,
                          ),
                        ],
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
