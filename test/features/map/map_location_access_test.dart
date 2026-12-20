import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/core/location/domain/device_location.dart';
import 'package:roadik/features/map/domain/entities/map_branch.dart';
import 'package:roadik/features/map/domain/entities/map_branch_filters.dart';
import 'package:roadik/features/map/domain/repositories/map_branches_repository.dart';
import 'package:roadik/features/map/presentation/pages/roadik_map_screen.dart';
import '../../core/location/location_test_fakes.dart';
import 'map_filter_test_app.dart';

class _Branches implements MapBranchesRepository {
  final queries = <MapBranchFilters>[];
  @override
  Future<List<MapBranch>> getBranches({
    required String locale,
    MapBranchFilters filters = const MapBranchFilters(),
  }) async {
    queries.add(filters);
    return [];
  }
}

void main() {
  late _Branches branches;
  late FakeLocationRepository location;
  Future<void> mount(WidgetTester tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      mapTestApp(
        RoadikMapScreen(mapRepository: branches, locationRepository: location),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    branches = _Branches();
    location = FakeLocationRepository();
  });

  testWidgets(
    'opening map reuses Home location without asking or restricting radius',
    (tester) async {
      location.result = LocationAccess.available(locationFix());
      await mount(tester);
      expect(location.requests, [LocationRequest.passive]);
      expect(branches.queries.single.latitude, 30.0444);
      expect(branches.queries.single.longitude, 31.2357);
      expect(branches.queries.single.onlyNear, isFalse);
      expect(find.byType(AlertDialog), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets(
    'denial still loads general map and explicit locate alone offers settings',
    (tester) async {
      location.result = const LocationAccess(
        LocationAccessStatus.settingsRequired,
      );
      await mount(tester);
      expect(branches.queries.single.latitude, isNull);
      expect(branches.queries.single.onlyNear, isFalse);
      expect(find.byType(AlertDialog), findsNothing);
      await tester.tap(find.byKey(const Key('map-my-location')));
      // The map location spinner remains active while the optional dialog is open.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(location.appSettings, 0);
      await tester.tap(find.byKey(const Key('location-settings-cancel')));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(location.appSettings, 0);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets(
    'nearby waits for settings return then enables the filter',
    (tester) async {
      location.result = const LocationAccess(
        LocationAccessStatus.settingsRequired,
      );
      await mount(tester);
      await tester.tap(find.byKey(const Key('open-map-filters')));
      await tester.pumpAndSettle();
      final near = find.byKey(const Key('map-nearby-toggle'));
      await tester.ensureVisible(near);
      await tester.pumpAndSettle();
      await tester.tap(near);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const Key('location-settings-open')));
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      location.result = LocationAccess.available(locationFix());
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('map-nearby-radius')), findsOneWidget);
      await tester.tap(find.byType(ElevatedButton).last);
      await tester.pumpAndSettle();
      expect(branches.queries.last.onlyNear, isTrue);
      expect(branches.queries.last.latitude, 30.0444);
      expect(location.appSettings, 1);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );
}
