import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../domain/entities/map_branch.dart';
import '../../domain/entities/map_branch_filters.dart';
import '../../domain/repositories/map_branches_repository.dart';

enum MapSearchStatus { idle, loading, ready, empty, failed }

class MapSearchController extends ChangeNotifier {
  MapSearchController(this.repository);
  final MapBranchesRepository repository;
  Timer? _debounce;
  int _revision = 0;
  bool _disposed = false;
  MapSearchStatus status = MapSearchStatus.idle;
  List<MapBranch> results = const [];

  void search({
    required String locale,
    required MapBranchFilters filters,
    bool immediate = false,
  }) {
    _debounce?.cancel();
    final revision = ++_revision;
    results = const [];
    if (filters.search.trim().length < 2) {
      status = MapSearchStatus.idle;
      notifyListeners();
      return;
    }
    status = MapSearchStatus.loading;
    notifyListeners();
    if (immediate) {
      _load(locale, filters, revision);
    } else {
      _debounce = Timer(
        const Duration(milliseconds: 350),
        () => _load(locale, filters, revision),
      );
    }
  }

  Future<void> _load(
    String locale,
    MapBranchFilters filters,
    int revision,
  ) async {
    try {
      final items = await repository.getBranches(
        locale: locale,
        filters: filters,
      );
      if (_disposed || revision != _revision) return;
      results = List.unmodifiable(items);
      status = results.isEmpty ? MapSearchStatus.empty : MapSearchStatus.ready;
    } catch (_) {
      if (_disposed || revision != _revision) return;
      results = const [];
      status = MapSearchStatus.failed;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _revision++;
    _debounce?.cancel();
    super.dispose();
  }
}
