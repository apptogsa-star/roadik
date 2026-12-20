import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/widgets/custom_dropdown.dart';
import 'package:roadik/core/widgets/custom_dropdown_sheet.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit_filters.dart';
import 'package:roadik/features/home/presentation/cubit/home_state.dart';
import 'package:roadik/features/products/domain/entities/product_filters.dart';

class SearchSortSelector extends StatelessWidget {
  const SearchSortSelector({super.key});

  Future<void> _openSortPicker(
    BuildContext context, {
    required String currentSort,
    required List<SortOption> sortOptions,
  }) async {
    final items = <RoadikDropdownItem<String>>[
      RoadikDropdownItem<String>(
        value: 'default',
        label: AppStringsCatalog05.sortBy.tr(context),
      ),
      for (final option in sortOptions.where((opt) => opt.key != 'default'))
        RoadikDropdownItem<String>(
          value: option.key,
          label: option.label,
        ),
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
  Widget build(BuildContext context) => Expanded(
    flex: 2,
    child: BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (prev, curr) =>
          prev.filters.sort != curr.filters.sort ||
          prev.productFiltersOptions?.sortOptions !=
              curr.productFiltersOptions?.sortOptions,
      builder: (context, state) {
        final sortOptions = state.productFiltersOptions?.sortOptions ?? [];
        final currentSort = state.filters.sort.isEmpty
            ? 'default'
            : state.filters.sort;
        final currentSortLabel = currentSort == 'default'
            ? AppStringsCatalog05.sortBy.tr(context)
            : sortOptions
                  .firstWhere(
                    (option) => option.key == currentSort,
                    orElse: () => const SortOption(key: '', label: ''),
                  )
                  .label;

        return InkWell(
          borderRadius: BorderRadius.circular(8.r),
          onTap: () => _openSortPicker(
            context,
            currentSort: currentSort,
            sortOptions: sortOptions,
          ),
          child: Container(
            height: 34.h,
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8.r),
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
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 10.sp,
                    ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Colors.white,
                  size: 14.r,
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
