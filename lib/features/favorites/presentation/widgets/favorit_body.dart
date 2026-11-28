import 'package:roadik/core/theme/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/core/utils/app_strings.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/core/widgets/product_card.dart';
import 'package:roadik/core/widgets/product_grid_shimmer.dart';
import '../cubit/favorites_cubit.dart';
import '../cubit/favorites_state.dart';

class FavoritesBody extends StatelessWidget {
  const FavoritesBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavoritesCubit, FavoritesState>(
      builder: (context, state) {
        if (state is FavoritesLoading) {
          return const ProductGridShimmer();
        }

        if (state is FavoritesError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 16),
                Text(state.message),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.read<FavoritesCubit>().loadFavorites(),
                  child: Text(AppStringsCatalog03.reLoading.tr(context)),
                ),
              ],
            ),
          );
        }

        if (state is FavoritesLoaded) {
          if (state.favorites.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 64, color: Theme.of(context).hintColor),
                  const SizedBox(height: 16),
                  Text(
                    AppStringsCatalog04.noFavoritesYet.tr(context),
                    style: context.text.titleMedium,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => context.read<FavoritesCubit>().refreshFavorites(),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: context.horizontalPadding, vertical: 16.0),
                    child: Text(
                      AppStringsCatalog02.theMostFav.tr(context),
                      style: context.text.titleLarge,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: context.horizontalPadding, vertical: 0),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.75,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final product = state.favorites[index];
                          return ProductCard(
                            product: product,
                            isFavorite: true, // In favorites screen, it's always favorite
                            onFavoriteToggle: () {
                              context.read<FavoritesCubit>().removeFromFavorites(product.id);
                            },
                          );
                      },
                      childCount: state.favorites.length,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}
