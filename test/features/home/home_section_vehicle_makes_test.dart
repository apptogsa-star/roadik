import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roadik/config/routes/app_routes.dart';
import 'package:roadik/core/app_config/models/home_contract.dart';
import 'package:roadik/core/localization/app_localizations.dart';
import 'package:roadik/features/home/presentation/widgets/home_dynamic_section.dart';
import 'package:roadik/features/home/presentation/widgets/home_vehicle_makes_sheet.dart';

HomePayload _buildPayload(String displayMode) {
  return HomePayload.fromJson({
    'status': true,
    'data': {
      'schema_version': 3,
      'sections': [
        {
          'id': 'ccb3abf9-04f1-4d68-9de1-2a3575c35dab',
          'type': 'vehicle_makes',
          'title': 'Explore your car',
          'subtitle':
              'Select your vehicle type and discover the services and products suitable for it.',
          'view_all_label': 'Show more',
          'display_mode': displayMode,
          'data': {
            'items': [
              {
                'id': 32,
                'slug': 'alfa-romeo',
                'name': 'Alfa Romeo',
                'image_url': 'https://www.goroadik.com/images/placeholder.png',
                'deep_link': {
                  'type': 'screen',
                  'screen': 'explore',
                  'params': {
                    'make': 'alfa-romeo',
                    'intent': 'vehicle',
                    'focus': 'reels',
                  },
                },
              },
              {
                'id': 19,
                'slug': 'Audi',
                'name': 'Audi',
                'image_url': 'https://www.goroadik.com/images/placeholder.png',
                'deep_link': {
                  'type': 'screen',
                  'screen': 'explore',
                  'params': {
                    'make': 'Audi',
                    'intent': 'vehicle',
                    'focus': 'reels',
                  },
                },
              },
              {
                'id': 17,
                'slug': 'bmw',
                'name': 'BMW',
                'image_url': 'https://www.goroadik.com/images/placeholder.png',
                'deep_link': {
                  'type': 'screen',
                  'screen': 'explore',
                  'params': {
                    'make': 'bmw',
                    'intent': 'vehicle',
                    'focus': 'reels',
                  },
                },
              },
            ],
            'view_all': {
              'type': 'screen',
              'screen': 'explore',
              'params': {'intent': 'vehicle', 'focus': 'reels'},
            },
          },
        },
      ],
      'mobile_layout_contract': {
        'schema_version': 3,
        'max_sections': 20,
        'section_types': ['vehicle_makes'],
        'display_modes': {
          'vehicle_makes': ['carousel', 'chips', 'grid'],
        },
      },
    },
  });
}

Widget _wrapSection(
  Widget child, {
  RouteFactory? onGenerateRoute,
  ThemeData? theme,
}) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (_, _) => MaterialApp(
      theme: (theme ?? ThemeData.dark()).copyWith(
        splashFactory: NoSplash.splashFactory,
      ),
      locale: const Locale('en'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      onGenerateRoute: onGenerateRoute,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  for (final mode in ['carousel', 'grid', 'chips']) {
    testWidgets('vehicle_makes renders cleanly in $mode display mode', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.88;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final payload = _buildPayload(mode);
      expect(
        payload.sections.single.effectiveDisplayMode(payload.contract),
        mode,
      );

      await tester.pumpWidget(
        _wrapSection(
          HomeDynamicSection(
            section: payload.sections.single,
            contract: payload.contract,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Explore your car'), findsOneWidget);
      expect(find.text('See All'), findsOneWidget);
      expect(find.text('Alfa Romeo'), findsOneWidget);
      expect(find.text('Audi'), findsOneWidget);
      expect(find.text('BMW'), findsOneWidget);

      if (mode == 'grid') {
        expect(find.byType(GridView), findsOneWidget);
      }
    });
  }

  testWidgets('vehicle_makes renders cleanly in list fallback mode', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.88;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final section = _buildPayload('list').sections.single;
    const contract = HomeLayoutContract(
      sectionTypes: ['vehicle_makes'],
      displayModes: {
        'vehicle_makes': ['carousel', 'chips', 'grid', 'list'],
      },
    );
    await tester.pumpWidget(
      _wrapSection(
        HomeDynamicSection(section: section, contract: contract),
        theme: ThemeData.light(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Alfa Romeo'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right_rounded), findsNWidgets(4));
  });

  testWidgets(
    'tapping a make navigates, while See All waits for a picker selection',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.88;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final routes = <String?>[];
      final args = <Map<String, dynamic>?>[];
      final payload = _buildPayload('carousel');

      await tester.pumpWidget(
        _wrapSection(
          HomeDynamicSection(
            section: payload.sections.single,
            contract: payload.contract,
          ),
          onGenerateRoute: (settings) {
            routes.add(settings.name);
            args.add(settings.arguments as Map<String, dynamic>?);
            return MaterialPageRoute(builder: (_) => const Scaffold());
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Alfa Romeo'));
      await tester.pumpAndSettle();
      expect(routes.last, AppRoutes.categoryScreen);
      expect(args.last?['make'], 'alfa-romeo');
      expect(args.last?['intent'], 'vehicle');
      expect(args.last?['initialExploreFocus'], 'reels');

      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.text('See All'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeVehicleMakesSheet), findsOneWidget);
      expect(routes, hasLength(1)); // Opening the sheet does not navigate.
      await tester.enterText(find.byType(TextField), 'BMW');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('home-make-bmw')));
      await tester.pumpAndSettle();
      expect(routes.last, AppRoutes.categoryScreen);
      expect(args.last?['make'], 'bmw');
      expect(args.last?['intent'], 'vehicle');
      expect(args.last?['initialExploreFocus'], 'reels');
    },
  );
}
