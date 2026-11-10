import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/stores_repository.dart';
import '../../data/models/shop_details_model.dart';
import '../../data/models/shop_products_model.dart';

abstract class StoreDetailsState extends Equatable {
  const StoreDetailsState();
  @override
  List<Object?> get props => [];
}

class StoreDetailsInitial extends StoreDetailsState {}

class StoreDetailsLoading extends StoreDetailsState {}

class StoreDetailsLoaded extends StoreDetailsState {
  final ShopDetails details;
  final ShopProductsResponse productsResponse;
  
  const StoreDetailsLoaded({required this.details, required this.productsResponse});

  // Compatibility getter for old UI
  ShopDetails get store => details;

  @override
  List<Object?> get props => [details, productsResponse];
}

class StoreDetailsError extends StoreDetailsState {
  final String message;
  const StoreDetailsError(this.message);
  @override
  List<Object?> get props => [message];
}

class StoreDetailsCubit extends Cubit<StoreDetailsState> {
  final StoresRepository repository;

  StoreDetailsCubit({required this.repository}) : super(StoreDetailsInitial());

  // Compatibility method for old UI
  Future<void> getStoreDetails(String slug) => getShopFullDetails(slug);

  Future<void> getShopFullDetails(String slug) async {
    emit(StoreDetailsLoading());
    
    // Fetch details and products in parallel for performance
    final results = await Future.wait([
      repository.getShopDetails(slug),
      repository.getShopProducts(slug),
    ]);

    final detailsResult = results[0] as Either<Failure, ShopDetails>;
    final productsResult = results[1] as Either<Failure, ShopProductsResponse>;

    detailsResult.fold(
      (failure) => emit(StoreDetailsError(failure.message)),
      (details) {
        productsResult.fold(
          (failure) => emit(StoreDetailsError(failure.message)),
          (products) {
            emit(StoreDetailsLoaded(details: details, productsResponse: products));
          },
        );
      },
    );
  }

  Future<void> toggleFavorite(int storeId) async {
    final result = await repository.toggleStoreFavorite(storeId);
    result.fold(
      (failure) => null, // Handle error if needed
      (isFavorite) {
        if (state is StoreDetailsLoaded) {
          // final currentState = state as StoreDetailsLoaded;
        }
      },
    );
  }
}
