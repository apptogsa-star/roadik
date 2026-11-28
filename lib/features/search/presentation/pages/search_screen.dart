import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit_filters.dart';
import 'package:roadik/core/utils/debouncer.dart';
import 'search_page_content.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final Debouncer _debouncer = Debouncer(milliseconds: 600);
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    final cubit = context.read<HomeCubit>();
    if (cubit.state.productFiltersOptions == null) {
      cubit.loadProductFilters();
    }

    final currentSearch = cubit.state.filters.search;
    if (currentSearch.isNotEmpty) {
      _searchController.text = currentSearch;
      _isSearching = true;
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<HomeCubit>().getProducts(isLoadMore: true);
    }
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();
    setState(() {
      _isSearching =
          query.isNotEmpty ||
          context.read<HomeCubit>().state.filters.hasAnyFilterExcludingSearch;
    });

    _debouncer.run(() {
      context.read<HomeCubit>().updateSearchQuery(query);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debouncer.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SearchPageContent(
    searchController: _searchController,
    scrollController: _scrollController,
    isSearching: _isSearching,
    onSearchChanged: _onSearchChanged,
    onPop: () => context.read<HomeCubit>().updateSearchQuery(''),
  );
}
