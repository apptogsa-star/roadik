import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/core/theme/app_theme.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit_filters.dart';
import 'filter_bottom_sheet_content.dart';

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({super.key});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  void _updateFilterState(VoidCallback update) => setState(update);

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
  Widget build(BuildContext context) => FilterBottomSheetContent(
    selectedSort: _selectedSort,
    selectedCategorySlug: _selectedCategorySlug,
    selectedBrandSlug: _selectedBrandSlug,
    onSortChanged: (value) => _updateFilterState(() => _selectedSort = value),
    onCategoryChanged: (value) =>
        _updateFilterState(() => _selectedCategorySlug = value),
    onBrandChanged: (value) =>
        _updateFilterState(() => _selectedBrandSlug = value),
    onReset: _resetFilters,
    onApply: _applyFilters,
  );
}
