import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/features/map/domain/entities/map_branch.dart';
import 'package:roadik/features/map/domain/entities/map_branch_filters.dart';
import 'package:roadik/features/map/domain/repositories/map_branches_repository.dart';
import 'package:roadik/features/map/presentation/pages/roadik_map_screen.dart';
import 'map_filter_test_app.dart';
import '../../core/location/location_test_fakes.dart';

class _Repository implements MapBranchesRepository {
  final queries = <MapBranchFilters>[];
  Future<List<MapBranch>> Function(MapBranchFilters)? response;
  @override
  Future<List<MapBranch>> getBranches({
    required String locale,
    MapBranchFilters filters = const MapBranchFilters(),
  }) async {
    queries.add(filters);
    return response?.call(filters) ?? [_branch('initial')];
  }
}

MapBranch _branch(String id) => MapBranch(
  id: id,
  name: id,
  businessName: id,
  businessSlug: id,
  category: 'Server category',
  city: 'Cairo',
  latitude: 30,
  longitude: 31,
);

void main() {
  Future<void> mount(WidgetTester tester, _Repository repository) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      mapTestApp(
        RoadikMapScreen(
          mapRepository: repository,
          locationRepository: FakeLocationRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'apply issues a new server request and displays returned category descendants',
    (tester) async {
      final repository = _Repository();
      await mount(tester, repository);
      expect(find.byKey(const ValueKey('map-branch-initial')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('open-map-filters')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('map-category-maintenance-repair-86')),
      );
      await tester.tap(
        find.byKey(const ValueKey('map-category-maintenance-repair-86')),
      );
      repository.response = (_) async => [_branch('filtered')];
      await tester.tap(find.byType(ElevatedButton).last);
      await tester.pumpAndSettle();
      expect(repository.queries.last.category, 'maintenance-repair');
      expect(find.byKey(const ValueKey('map-branch-initial')), findsNothing);
      expect(find.byKey(const ValueKey('map-branch-filtered')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets(
    'search is debounced and a late response cannot replace the newest markers',
    (tester) async {
      final repository = _Repository();
      final old = Completer<List<MapBranch>>();
      final current = Completer<List<MapBranch>>();
      await mount(tester, repository);
      repository.response = (q) =>
          q.search == 'old' ? old.future : current.future;
      await tester.enterText(find.byType(TextField).first, 'old');
      await tester.pump(const Duration(milliseconds: 360));
      await tester.enterText(find.byType(TextField).first, 'current');
      await tester.pump(const Duration(milliseconds: 360));
      expect(repository.queries.map((q) => q.search), ['', 'old', 'current']);
      current.complete([_branch('current')]);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('map-branch-current')), findsOneWidget);
      old.complete([_branch('old')]);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('map-branch-current')), findsOneWidget);
      expect(find.byKey(const ValueKey('map-branch-old')), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );
}
