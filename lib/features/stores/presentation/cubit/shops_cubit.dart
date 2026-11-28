import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:roadik/features/stores/domain/entities/store_collection.dart';
import 'package:roadik/features/stores/domain/entities/store.dart';
import '../../domain/repositories/stores_repository.dart';

abstract class ShopsState extends Equatable {
  const ShopsState();
  @override
  List<Object?> get props => [];
}

class ShopsInitial extends ShopsState {}

class ShopsLoading extends ShopsState {
  final bool isFirstFetch;
  const ShopsLoading({this.isFirstFetch = true});
  @override
  List<Object?> get props => [isFirstFetch];
}

class ShopsLoaded extends ShopsState {
  final StoreCollection stores;
  const ShopsLoaded(this.stores);
  @override
  List<Object?> get props => [stores];
}

class ShopsError extends ShopsState {
  final String message;
  const ShopsError(this.message);
  @override
  List<Object?> get props => [message];
}

class ShopsCubit extends Cubit<ShopsState> {
  final StoresRepository repository;

  ShopsCubit({required this.repository}) : super(ShopsInitial());

  int _currentPage = 1;
  bool _isFetching = false;
  final List<Store> _allShops = [];

  Future<void> getShops({String? sort, bool refresh = false}) async {
    if (_isFetching) return;
    if (refresh) {
      _currentPage = 1;
      _allShops.clear();
    }

    _isFetching = true;
    emit(ShopsLoading(isFirstFetch: _currentPage == 1));

    final result = await repository.getStores(page: _currentPage, sort: sort);

    result.fold(
      (failure) {
        _isFetching = false;
        emit(ShopsError(failure.message));
      },
      (stores) {
        _isFetching = false;
        _allShops.addAll(stores.data);
        _currentPage++;
        emit(
          ShopsLoaded(
            StoreCollection(
              currentPage: stores.currentPage,
              data: List.from(_allShops),
              lastPage: stores.lastPage,
              perPage: stores.perPage,
              total: stores.total,
              nextPageUrl: stores.nextPageUrl,
              prevPageUrl: stores.prevPageUrl,
            ),
          ),
        );
      },
    );
  }
}
