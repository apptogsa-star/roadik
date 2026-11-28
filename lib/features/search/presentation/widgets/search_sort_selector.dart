import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_colors.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit_filters.dart';
import 'package:roadik/features/home/presentation/cubit/home_state.dart';
import 'package:roadik/features/products/domain/entities/product_filters.dart';

class SearchSortSelector extends StatelessWidget {
  const SearchSortSelector({super.key});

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

        return Theme(
          data: Theme.of(context).copyWith(
            hoverColor: Colors.transparent,
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
          ),
          child: PopupMenuButton<String>(
            position: PopupMenuPosition.under,
            offset: Offset(0, 4.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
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
              ...sortOptions
                  .where((option) => option.key != 'default')
                  .map(
                    (option) => PopupMenuItem(
                      value: option.key,
                      child: Text(
                        option.label,
                        style: context.text.bodySmall?.copyWith(
                          color: currentSort == option.key
                              ? AppColors.primary
                              : null,
                          fontWeight: currentSort == option.key
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
            ],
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
                    Icons.keyboard_arrow_down,
                    color: Colors.white,
                    size: 14.r,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}
