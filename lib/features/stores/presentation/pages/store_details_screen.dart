import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:roadik/core/utils/app_sizes.dart';
import 'package:roadik/core/widgets/product_card.dart';
import 'package:roadik/features/stores/data/models/shop_details_model.dart';
import 'package:roadik/features/stores/presentation/cubit/store_details_cubit.dart';
import 'store_details/widgets/store_details_shimmer.dart';
import '../../../../injection_container.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';

class StoreDetailsScreen extends StatelessWidget {
  final String storeId; // This is now the slug
  const StoreDetailsScreen({super.key, required this.storeId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<StoreDetailsCubit>()..getStoreDetails(storeId),
      child: Scaffold(
        body: BlocBuilder<StoreDetailsCubit, StoreDetailsState>(
          builder: (context, state) {
            if (state is StoreDetailsLoading) {
              return const StoreDetailsShimmer();
            } else if (state is StoreDetailsError) {
              return Center(child: Text(state.message));
            } else if (state is StoreDetailsLoaded) {
              return _BrandDetailsBody(store: state.store, productsResponse: state.productsResponse);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _BrandDetailsBody extends StatelessWidget {
  final ShopDetails store;
  final dynamic productsResponse;

  const _BrandDetailsBody({required this.store, required this.productsResponse});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final products = productsResponse.products.data;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 220.h,
          pinned: true,
          backgroundColor: theme.scaffoldBackgroundColor,
          elevation: 0,
          iconTheme: IconThemeData(color: theme.colorScheme.onSurface),
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.primaryColor.withValues(alpha: 0.1),
                    theme.scaffoldBackgroundColor,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: 40.h),
                  Container(
                    width: 100.r,
                    height: 100.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.cardColor,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                      image: store.image.isNotEmpty
                          ? DecorationImage(
                              image: NetworkImage(store.image),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: store.image.isEmpty
                        ? Center(
                            child: Text(
                              store.name.isNotEmpty ? store.name.substring(0, 1).toUpperCase() : '',
                              style: context.text.headlineMedium?.copyWith(
                                color: theme.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        : null,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    store.name,
                    style: context.text.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        
        if (products.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(CupertinoIcons.cube_box, size: 80.r, color: Colors.grey.shade300),
                  AppSizes.h(16),
                  Text(
                    AppStringsCatalog04.noProductsFound.tr(context),
                    style: context.text.titleMedium?.copyWith(color: Colors.grey.shade500),
                  ),
                  AppSizes.h(8),
                  Text(
                    AppStringsCatalog06.noProductsStoreMessage.tr(context),
                    style: context.text.bodyMedium?.copyWith(color: Colors.grey.shade400),
                  ),
                ],
              ),
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: MediaQuery.of(context).size.width >= 600 ? 3 : 2,
                childAspectRatio: 0.75,
                mainAxisSpacing: 16.h,
                crossAxisSpacing: 16.w,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  return ProductCard(
                    product: products[index],
                    margin: EdgeInsets.zero,
                  );
                },
                childCount: products.length,
              ),
            ),
          ),
      ],
    );
  }
}
