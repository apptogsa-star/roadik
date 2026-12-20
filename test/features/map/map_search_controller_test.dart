import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/features/map/domain/entities/map_branch.dart';
import 'package:roadik/features/map/domain/entities/map_branch_filters.dart';
import 'package:roadik/features/map/presentation/controllers/map_search_controller.dart';
import 'map_search_test_repository.dart';

void main() {
  testWidgets('debounces typing, keeps filters and clears short queries', (
    tester,
  ) async {
    final repository = SearchTestRepository();
    final controller = MapSearchController(repository);
    addTearDown(controller.dispose);
    controller.search(
      locale: 'ar',
      filters: const MapBranchFilters(search: 'ca'),
    );
    await tester.pump(const Duration(milliseconds: 200));
    controller.search(
      locale: 'ar',
      filters: const MapBranchFilters(search: 'care', category: 'mechanics'),
    );
    await tester.pump(const Duration(milliseconds: 349));
    expect(repository.queries, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    expect(repository.queries.single.search, 'care');
    expect(repository.queries.single.category, 'mechanics');
    expect(controller.status, MapSearchStatus.ready);
    controller.search(
      locale: 'ar',
      filters: const MapBranchFilters(search: 'c'),
    );
    expect(controller.status, MapSearchStatus.idle);
    expect(controller.results, isEmpty);
  });

  testWidgets('late success/error cannot replace newer results', (
    tester,
  ) async {
    final repository = SearchTestRepository();
    final controller = MapSearchController(repository);
    addTearDown(controller.dispose);
    final old = Completer<List<MapBranch>>();
    repository.response = (filter) =>
        filter.search == 'old' ? old.future : Future.value([searchBranch]);
    controller.search(
      locale: 'en',
      filters: const MapBranchFilters(search: 'old'),
      immediate: true,
    );
    controller.search(
      locale: 'en',
      filters: const MapBranchFilters(search: 'new'),
      immediate: true,
    );
    await tester.pump();
    old.completeError(StateError('old error'));
    await tester.pump();
    expect(controller.status, MapSearchStatus.ready);
    expect(controller.results.single.id, 'care-1');
  });

  testWidgets('empty, failure and closing during a request are safe', (
    tester,
  ) async {
    final repository = SearchTestRepository();
    final controller = MapSearchController(repository);
    repository.response = (_) async => [];
    controller.search(
      locale: 'en',
      filters: const MapBranchFilters(search: 'empty'),
      immediate: true,
    );
    await tester.pump();
    expect(controller.status, MapSearchStatus.empty);
    repository.response = (_) async => throw StateError('offline');
    controller.search(
      locale: 'en',
      filters: const MapBranchFilters(search: 'error'),
      immediate: true,
    );
    await tester.pump();
    expect(controller.status, MapSearchStatus.failed);
    final pending = Completer<List<MapBranch>>();
    repository.response = (_) => pending.future;
    controller.search(
      locale: 'en',
      filters: const MapBranchFilters(search: 'close'),
      immediate: true,
    );
    controller.dispose();
    pending.complete([searchBranch]);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
