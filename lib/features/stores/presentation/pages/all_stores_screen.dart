import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/features/categories/presentation/widgets/category_header.dart';
import 'package:roadik/core/widgets/store_grid_shimmer.dart';
import 'package:roadik/core/widgets/store_card_shimmer.dart';
import 'package:roadik/features/home/presentation/cubit/home_cubit.dart';
import 'package:roadik/features/home/presentation/cubit/home_state.dart';
import 'package:roadik/features/stores/presentation/widgets/category_stores_grid.dart';

class AllStoresScreen extends StatefulWidget {
  const AllStoresScreen({super.key});

  @override
  State<AllStoresScreen> createState() => _AllStoresScreenState();
}

class _AllStoresScreenState extends State<AllStoresScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeCubit>().getStores(isRefresh: true);
    });
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      context.read<HomeCubit>().getStores();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () => context.read<HomeCubit>().getStores(isRefresh: true),
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                // ─── Header Section ──────────────────────
                SliverToBoxAdapter(
                  child: CategoryHeader(
                    title: AppStringsCatalog01.stores.tr(context),
                    imageUrl: '', // Will use default placeholder in CategoryHeader
                  ),
                ),

                SliverToBoxAdapter(child: AppSizes.h(12)),

                // ─── Content Section ─────────────────────
                if (state.categoryStores.isEmpty)
                  const SliverFillRemaining(
                    child: StoreGridShimmer(itemCount: 6),
                  )
                else
                  SliverToBoxAdapter(
                    child: CategoryStoresGrid(stores: state.categoryStores),
                  ),

                if (state.isLoading && state.page > 1)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                      child: const StoreCardShimmer(),
                    ),
                  ),
                
                SliverToBoxAdapter(child: AppSizes.h(50)),
              ],
            ),
          );
        },
      ),
    );
  }
}

