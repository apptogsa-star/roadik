import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit.dart';
import 'package:roadik/features/home/presentation/cubit/home_state.dart';
import 'filter_choice_chip.dart';
import 'filter_bottom_sheet_actions.dart';

class FilterBottomSheetContent extends StatelessWidget {
  const FilterBottomSheetContent({
    super.key,
    required this.selectedSort,
    required this.selectedCategorySlug,
    required this.selectedBrandSlug,
    required this.onSortChanged,
    required this.onCategoryChanged,
    required this.onBrandChanged,
    required this.onReset,
    required this.onApply,
  });
  final String selectedSort;
  final String? selectedCategorySlug;
  final String? selectedBrandSlug;
  final ValueChanged<String> onSortChanged;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<String?> onBrandChanged;
  final VoidCallback onReset;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // Make it compact
          children: [
            // Drag Handle
            Center(
              child: Container(
                margin: EdgeInsets.only(top: 12.h, bottom: 8.h),
                width: 48.w,
                height: 5.h,
                decoration: BoxDecoration(
                  color: theme.dividerColor.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
            ),
            // Header
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStringsCatalog05.filterLabel.tr(context),
                    style: context.text.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18.sp,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: EdgeInsets.all(6.r),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        size: 20.r,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(
              height: 1,
              color: theme.dividerColor.withValues(alpha: 0.3),
            ),
            // Body
            Flexible(
              child: BlocBuilder<HomeCubit, HomeState>(
                builder: (context, state) {
                  final options = state.productFiltersOptions;

                  if (options == null) {
                    return Padding(
                      padding: EdgeInsets.all(40.r),
                      child: const Center(child: CircularProgressIndicator()),
                    );
                  }

                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 20.h,
                    ),
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Sort By
                        Text(
                          AppStringsCatalog05.sortBy.tr(context),
                          style: context.text.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade800,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Wrap(
                          spacing: 10.w,
                          runSpacing: 10.h,
                          children: options.sortOptions.isNotEmpty
                              ? options.sortOptions
                                    .map(
                                      (opt) => FilterChoiceChip(
                                        value: opt.key,
                                        label: opt.label,
                                        selectedValue: selectedSort,
                                        onSelected: (val) {
                                          onSortChanged(val);
                                        },
                                      ),
                                    )
                                    .toList()
                              : [
                                  FilterChoiceChip(
                                    value: 'default',
                                    label: AppStringsCatalog05.defaultSort.tr(
                                      context,
                                    ),
                                    selectedValue: selectedSort,
                                    onSelected: (val) => onSortChanged(val),
                                  ),
                                  FilterChoiceChip(
                                    value: 'price_asc',
                                    label: AppStringsCatalog05.priceLowToHigh
                                        .tr(context),
                                    selectedValue: selectedSort,
                                    onSelected: (val) => onSortChanged(val),
                                  ),
                                  FilterChoiceChip(
                                    value: 'price_desc',
                                    label: AppStringsCatalog05.priceHighToLow
                                        .tr(context),
                                    selectedValue: selectedSort,
                                    onSelected: (val) => onSortChanged(val),
                                  ),
                                  FilterChoiceChip(
                                    value: 'newest',
                                    label: AppStringsCatalog05.newest.tr(
                                      context,
                                    ),
                                    selectedValue: selectedSort,
                                    onSelected: (val) => onSortChanged(val),
                                  ),
                                ],
                        ),
                        SizedBox(height: 28.h),

                        // Categories
                        if (options.categories.isNotEmpty) ...[
                          Text(
                            AppStringsCatalog05.categories.tr(context),
                            style: context.text.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade800,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Wrap(
                            spacing: 10.w,
                            runSpacing: 10.h,
                            children: options.categories
                                .map(
                                  (cat) => FilterChoiceChip(
                                    value: cat.slug,
                                    label: cat.name,
                                    selectedValue: selectedCategorySlug,
                                    onSelected: (val) {
                                      onCategoryChanged(
                                        selectedCategorySlug == val
                                            ? null
                                            : val,
                                      );
                                    },
                                  ),
                                )
                                .toList(),
                          ),
                          SizedBox(height: 28.h),
                        ],

                        // Brands
                        if (options.brands.isNotEmpty) ...[
                          Text(
                            AppStringsCatalog06.brands.tr(context),
                            style: context.text.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade800,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Wrap(
                            spacing: 10.w,
                            runSpacing: 10.h,
                            children: options.brands
                                .map(
                                  (brand) => FilterChoiceChip(
                                    value: brand.slug,
                                    label: brand.name,
                                    selectedValue: selectedBrandSlug,
                                    onSelected: (val) {
                                      onBrandChanged(
                                        selectedBrandSlug == val ? null : val,
                                      );
                                    },
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),

            FilterBottomSheetActions(onReset: onReset, onApply: onApply),
          ],
        ),
      ),
    );
  }
}
