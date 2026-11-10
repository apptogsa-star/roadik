import 'package:equatable/equatable.dart';
import 'package:roadik/features/products/data/models/product_model.dart';

abstract class FavoritesState extends Equatable {
  const FavoritesState();

  @override
  List<Object?> get props => [];
}

class FavoritesError extends FavoritesState {
  final String message;

  const FavoritesError(this.message);

  @override
  List<Object?> get props => [message];
}

class FavoritesInitial extends FavoritesState {}

class FavoritesLoading extends FavoritesState {}

class FavoritesLoaded extends FavoritesState {
  final List<HomeProduct> favorites;
  final bool isRefreshing;
  final DateTime? timestamp;

  const FavoritesLoaded({
    required this.favorites,
    this.isRefreshing = false,
    this.timestamp,
  });

  @override
  List<Object?> get props => [favorites, isRefreshing, timestamp];

  FavoritesLoaded copyWith({
    List<HomeProduct>? favorites,
    bool? isRefreshing,
  }) {
    return FavoritesLoaded(
      favorites: favorites ?? this.favorites,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      timestamp: DateTime.now(),
    );
  }
}

class FavoritesListUpdated extends FavoritesLoaded {
  const FavoritesListUpdated({required super.favorites, super.timestamp});

  @override
  List<Object?> get props => [favorites, timestamp, 'updated'];
}
