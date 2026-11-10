import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit.dart';
import 'package:roadik/features/home/presentation/cubit/home_state.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_sizes.dart';

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({super.key});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  String _selectedSort = 'default';
  String? _selectedCategorySlug;
  String? _selectedBrandSlug;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<HomeCubit>();
    final filters = cubit.state.filters;
    _selectedSort = filters.sort.isEmpty ? 'default' : filters.sort;
    _selectedCategorySlug = filters.category.isEmpty ? null : filters.category;
    _selectedBrandSlug = filters.brand.isEmpty ? null : filters.brand;

    cubit.loadProductFilters(category: filters.category);
  }

  void _applyFilters() {
    context.read<HomeCubit>().applyFilterSelection(
      sort: _selectedSort,
      categorySlug: _selectedCategorySlug ?? '',
      brandSlug: _selectedBrandSlug ?? '',
    );
    Navigator.pop(context);
  }

  void _resetFilters() {
    setState(() {
      _selectedSort = 'default';
      _selectedCategorySlug = null;
      _selectedBrandSlug = null;
    });
    context.read<HomeCubit>().applyFilterSelection(
      sort: 'default',
      categorySlug: '',
      brandSlug: '',
    );
    Navigator.pop(context);
  }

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
                    AppStrings.filterLabel.tr(context),
                    style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 18.sp),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: EdgeInsets.all(6.r),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.close, size: 20.r, color: Colors.grey.shade600),
                    ),
                  )
                ],
              ),
            ),
            Divider(height: 1, color: theme.dividerColor.withValues(alpha: 0.3)),
            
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
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Sort By
                        Text(
                          AppStrings.sortBy.tr(context),
                          style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.grey.shade800),
                        ),
                        SizedBox(height: 12.h),
                        Wrap(
                          spacing: 10.w,
                          runSpacing: 10.h,
                          children: options.sortOptions.isNotEmpty
                              ? options.sortOptions.map((opt) => _buildChoiceChip(
                                    value: opt.key,
                                    label: opt.label,
                                    selectedValue: _selectedSort,
                                    onSelected: (val) {
                                      setState(() => _selectedSort = val);
                                    },
                                  )).toList()
                              : [
                                  _buildChoiceChip(value: 'default', label: AppStrings.defaultSort.tr(context), selectedValue: _selectedSort, onSelected: (val) => setState(() => _selectedSort = val)),
                                  _buildChoiceChip(value: 'price_asc', label: AppStrings.priceLowToHigh.tr(context), selectedValue: _selectedSort, onSelected: (val) => setState(() => _selectedSort = val)),
                                  _buildChoiceChip(value: 'price_desc', label: AppStrings.priceHighToLow.tr(context), selectedValue: _selectedSort, onSelected: (val) => setState(() => _selectedSort = val)),
                                  _buildChoiceChip(value: 'newest', label: AppStrings.newest.tr(context), selectedValue: _selectedSort, onSelected: (val) => setState(() => _selectedSort = val)),
                                ],
                        ),
                        
                        SizedBox(height: 28.h),

                        // Categories
                        if (options.categories.isNotEmpty) ...[
                          Text(
                            AppStrings.categories.tr(context),
                            style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.grey.shade800),
                          ),
                          SizedBox(height: 12.h),
                          Wrap(
                            spacing: 10.w,
                            runSpacing: 10.h,
                            children: options.categories.map((cat) => _buildChoiceChip(
                              value: cat.slug,
                              label: cat.name,
                              selectedValue: _selectedCategorySlug,
                              onSelected: (val) {
                                setState(() {
                                  _selectedCategorySlug = _selectedCategorySlug == val ? null : val;
                                });
                              },
                            )).toList(),
                          ),
                          SizedBox(height: 28.h),
                        ],

                        // Brands
                        if (options.brands.isNotEmpty) ...[
                          Text(
                            AppStrings.brands.tr(context),
                            style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.grey.shade800),
                          ),
                          SizedBox(height: 12.h),
                          Wrap(
                            spacing: 10.w,
                            runSpacing: 10.h,
                            children: options.brands.map((brand) => _buildChoiceChip(
                              value: brand.slug,
                              label: brand.name,
                              selectedValue: _selectedBrandSlug,
                              onSelected: (val) {
                                setState(() {
                                  _selectedBrandSlug = _selectedBrandSlug == val ? null : val;
                                });
                              },
                            )).toList(),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            
            // Bottom Action Bar
            Container(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  )
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: OutlinedButton(
                      onPressed: _resetFilters,
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      child: Text(
                        AppStrings.reset.tr(context),
                        style: context.text.titleSmall?.copyWith(color: Colors.grey.shade700, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  AppSizes.w(16),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _applyFilters,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.primaryColor,
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                        elevation: 0,
                      ),
                      child: Text(
                        AppStrings.applyFilters.tr(context),
                        style: context.text.titleSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChoiceChip({
    required String value,
    required String label,
    required String? selectedValue,
    required Function(String) onSelected,
  }) {
    final isSelected = selectedValue == value;
    final theme = Theme.of(context);
    
    return GestureDetector(
      onTap: () => onSelected(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isSelected ? theme.primaryColor.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? theme.primaryColor : Colors.grey.shade300,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected) ...[
              Icon(Icons.check, size: 16.r, color: theme.primaryColor),
              AppSizes.w(6),
            ],
            Text(
              label,
              style: context.text.bodySmall?.copyWith(
                color: isSelected ? theme.primaryColor : Colors.grey.shade700,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 13.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
