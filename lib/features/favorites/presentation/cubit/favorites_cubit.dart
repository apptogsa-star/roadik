import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/features/products/data/models/product_model.dart';
import '../../../../core/events/favorites_event_notifier.dart';
import '../../data/repositories/favorites_repository_impl.dart';
import 'favorites_state.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  final FavoritesRepository repository;

  FavoritesCubit({required this.repository}) : super(FavoritesInitial());

  /// Load favorites from real API
  Future<void> loadFavorites() async {
    emit(FavoritesLoading());
    
    final result = await repository.getFavorites();
    
    result.fold(
      (failure) => emit(FavoritesError(failure.message)),
      (favorites) => emit(FavoritesLoaded(favorites: favorites)),
    );
  }

  /// Refresh favorites while keeping current state
  Future<void> refreshFavorites() async {
    if (state is FavoritesLoaded) {
      final currentState = state as FavoritesLoaded;
      emit(currentState.copyWith(isRefreshing: true));
      
      final result = await repository.getFavorites();
      
      result.fold(
        (failure) => emit(FavoritesError(failure.message)),
        (favorites) => emit(FavoritesLoaded(favorites: favorites, isRefreshing: false)),
      );
    } else {
      loadFavorites();
    }
  }

  /// Toggle favorite on API and update local state
  Future<void> toggleFavorite(int productId, bool currentIsFavorite) async {
    // Optimistically update the UI if in loaded state
    if (state is FavoritesLoaded) {
      final currentState = state as FavoritesLoaded;
      final updatedFavorites = List<HomeProduct>.from(currentState.favorites);
      
      if (currentIsFavorite) {
        updatedFavorites.removeWhere((p) => p.id == productId);
      }
      
      emit(FavoritesLoaded(favorites: updatedFavorites));
    }

    final result = await repository.toggleFavorite(productId);

    result.fold(
      (failure) {
        // If API fails, reload to recover state correctly
        loadFavorites();
      },
      (newIsFavorite) {
        // Sync with other parts of the app (Home, Products list, etc.)
        FavoritesEventNotifier.notify(productId, newIsFavorite);
        
        // If it was added (and we don't have it in current list), refresh
        if (newIsFavorite) {
          refreshFavorites();
        }
      },
    );
  }

  /// Alias for backward compatibility with UI
  Future<void> addToFavorites(HomeProduct product) async {
    await toggleFavorite(product.id, false);
  }

  /// Alias for backward compatibility with UI
  Future<void> removeFromFavorites(int productId) async {
    await toggleFavorite(productId, true);
  }

  /// Helper to check if a product is in favorites
  bool isFavorite(int productId) {
    if (state is FavoritesLoaded) {
      final currentState = state as FavoritesLoaded;
      return currentState.favorites.any((product) => product.id == productId);
    }
    return false;
  }
}
