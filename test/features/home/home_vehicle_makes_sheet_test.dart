import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/localization/home_vehicle_make_strings.dart';
import 'package:roadik/core/widgets/custom_dropdown_sheet.dart';
import 'package:roadik/features/home/domain/entities/home_vehicle_make.dart';
import 'package:roadik/features/home/presentation/utils/home_vehicle_make_navigation.dart';
import 'package:roadik/features/home/presentation/widgets/home_vehicle_makes_sheet.dart';
import 'package:roadik/features/home/presentation/widgets/explore_car_brands_section.dart';
import 'home_vehicle_makes_test_helpers.dart';

void main() {
  testWidgets(
    'fallback Home See All also opens the same picker before navigation',
    (tester) async {
      final repository = TestHomeMakesRepository();
      final routes = <RouteSettings>[];
      await tester.pumpWidget(
        homeMakesTestApp(
          Scaffold(body: ExploreCarBrandsSection(makesRepository: repository)),
          onGenerateRoute: (settings) {
            routes.add(settings);
            return MaterialPageRoute(builder: (_) => const Scaffold());
          },
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('See All'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeVehicleMakesSheet), findsOneWidget);
      expect(repository.calls, 1);
      expect(routes, isEmpty);
      await tester.enterText(find.byType(TextField), 'Toyota');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('home-make-Toyota')));
      await tester.pumpAndSettle();
      expect((routes.single.arguments as Map)['make'], 'Toyota');
      expect(tester.takeException(), isNull);
    },
  );

  Future<void> mount(
    WidgetTester tester,
    TestHomeMakesRepository repository, {
    Locale locale = const Locale('en'),
    RouteFactory? onGenerateRoute,
  }) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(
      homeMakesTestApp(
        Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                key: const Key('all-makes'),
                onPressed: () =>
                    showHomeVehicleMakes(context, repository: repository),
                child: const Text('Home brands'),
              ),
            ),
          ),
        ),
        locale: locale,
        onGenerateRoute: onGenerateRoute,
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final locale in ['ar', 'en']) {
    testWidgets(
      '$locale opens above Home and selection alone navigates with make',
      (tester) async {
        final repository = TestHomeMakesRepository();
        final routes = <RouteSettings>[];
        await mount(
          tester,
          repository,
          locale: Locale(locale),
          onGenerateRoute: (settings) {
            routes.add(settings);
            return MaterialPageRoute(
              builder: (_) => const Scaffold(body: Text('Explore')),
            );
          },
        );
        await tester.tap(find.byKey(const Key('all-makes')));
        await tester.pumpAndSettle();
        expect(
          find.byType(RoadikDropdownSheet<HomeVehicleMake>),
          findsOneWidget,
        );
        expect(find.text('Home brands'), findsOneWidget);
        expect(routes, isEmpty);
        final grid = tester.widget<GridView>(
          find.byKey(const Key('home-all-makes-grid')),
        );
        expect(grid.childrenDelegate.estimatedChildCount, 70);
        await tester.enterText(find.byType(TextField), 'Toyota');
        await tester.pumpAndSettle();
        expect(repository.calls, 1);
        await tester.tap(find.byKey(const Key('home-make-Toyota')));
        await tester.pumpAndSettle();
        expect(find.byType(HomeVehicleMakesSheet), findsNothing);
        expect(routes.single.name, AppRoutes.categoryScreen);
        final arguments = routes.single.arguments as Map;
        expect(arguments['make'], 'Toyota');
        expect(arguments['intent'], 'vehicle');
        expect(arguments['initialExploreFocus'], 'reels');
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'cancel stays on Home; reopening and searching does not request more pages',
    (tester) async {
      final repository = TestHomeMakesRepository();
      await mount(tester, repository);
      await tester.tap(find.byKey(const Key('all-makes')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'missing make');
      await tester.pumpAndSettle();
      expect(
        find.text(HomeVehicleMakeStrings.en[HomeVehicleMakeStrings.empty]!),
        findsOneWidget,
      );
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(HomeVehicleMakesSheet), findsNothing);
      expect(find.text('Home brands'), findsOneWidget);
      expect(repository.calls, 1);
    },
  );

  testWidgets(
    'pending response retains search and retry recovers from failure',
    (tester) async {
      final pending = Completer<List<HomeVehicleMake>>();
      final repository = TestHomeMakesRepository()
        ..respond = () => pending.future;
      await mount(tester, repository);
      await tester.tap(find.byKey(const Key('all-makes')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'BMW');
      await tester.pump();
      pending.completeError(StateError('offline'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home-makes-retry')), findsOneWidget);
      repository.respond = null;
      await tester.tap(find.byKey(const Key('home-makes-retry')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home-make-bmw')), findsOneWidget);
      expect(find.byKey(const Key('home-make-Toyota')), findsNothing);
      expect(repository.calls, 2);
      expect(tester.takeException(), isNull);
    },
  );
}
